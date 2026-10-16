"""Read the authored v002 master; export optimized copies into the Godot project.

Run: Blender --background <master.blend> --python tools/asset_pipeline/export_game_assets.py
Never saves the Blender master or writes to Pipeline. All transforms are retained
in a separate manifest, with Blender Z-up converted once to Godot Y-up.
"""
import bpy
import hashlib
import json
import random
import shutil
from pathlib import Path
from mathutils import Matrix, Vector

PROJECT = Path(__file__).resolve().parents[2]
OUT = PROJECT / 'assets/models/autumn'
TEXTURES = PROJECT / 'assets/textures/autumn'
OUT.mkdir(parents=True, exist_ok=True)
TEXTURES.mkdir(parents=True, exist_ok=True)
SOURCE = Path(bpy.data.filepath)
LIBRARY = SOURCE.parents[3] / 'incoming/ai_assets_v002'
CAPS = {'hero_tree_refined': 14000, 'background_tree': 1600,
        'rock_a': 1400, 'rock_b': 1400, 'rock_c': 600, 'root': 2200,
        'leaf': 120, 'bush': 1400, 'herbs': 650, 'branch': 850,
        'fungus': 700, 'berries': 700}
C = Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1)))

def transform(matrix):
    value = C @ matrix @ C.inverted()
    return [[round(value[r][c], 7) for r in range(3)] for c in range(4)]

placements = []
for obj in bpy.data.collections['ENV_AI_v002'].objects:
    asset = obj.get('asset_id', '')
    if obj.type != 'MESH' or obj.name.startswith(('PileLeaf_', 'Berries_')):
        continue
    if asset == 'ground':
        continue  # Continuous engine terrain has a level, pickable play surface.
    if asset == 'hero_tree':
        asset = 'hero_tree_refined'
    if asset in CAPS:
        placements.append({'name': obj.name, 'asset': asset, 'transform': transform(obj.matrix_world)})
for name, asset in [('NurbsPath', 'authored_roots'), ('Plane.001', 'authored_root_arch')]:
    obj = bpy.data.objects[name]
    placements.append({'name': name, 'asset': asset, 'transform': transform(obj.matrix_world)})

# Seat sparse leaves on the actual authored root surfaces, rather than hovering
# near their guessed bounds. These are scenery; playable cover stays in Godot.
rng = random.Random(418)
roots = [bpy.data.objects[n] for n in ('NurbsPath', 'Plane.001', 'HeroTree')]
for i in range(420):
    origin = Vector((rng.uniform(-5.5, 6), rng.uniform(3.9, 9.2), 20))
    best = None
    for root in roots:
        inverse = root.matrix_world.inverted()
        hit, point, normal, _ = root.ray_cast(inverse @ origin, (inverse.to_3x3() @ Vector((0, 0, -1))).normalized())
        if hit:
            point = root.matrix_world @ point
            normal = (inverse.transposed().to_3x3() @ normal).normalized()
            if normal.z > 0.48 and 0.22 < point.z < 3.8 and (best is None or point.z > best[0].z):
                best = (point, normal)
    if best is None:
        continue
    point, normal = best
    rotation = Vector((0, 0, 1)).rotation_difference(normal).to_matrix().to_4x4()
    pose = Matrix.Translation(point + normal * 0.025) @ rotation @ Matrix.Rotation(rng.uniform(0, 6.283), 4, 'Z') @ Matrix.Scale(rng.uniform(0.16, 0.32), 4)
    placements.append({'name': 'RootSurfaceLeaf_%03d' % i, 'asset': 'leaf', 'transform': transform(pose)})

report = {'source': str(SOURCE), 'source_sha256': hashlib.sha256(SOURCE.read_bytes()).hexdigest(), 'assets': []}
temp = bpy.data.collections.new('GAME_EXPORT_TEMP')
bpy.context.scene.collection.children.link(temp)

def export_mesh(asset, source, cap, plain=False):
    # Operate on mesh copies, including for decimation. The source file is never saved.
    obj = bpy.data.objects.new(asset, source.data.copy())
    temp.objects.link(obj)
    if plain:
        obj.data.materials.clear()
    else:
        # Use the clean prepared GLB materials, avoiding the master Hue/Saturation
        # nodes which glTF cannot export faithfully.
        for i, mat in enumerate(obj.data.materials):
            mat = mat.copy()
            obj.data.materials[i] = mat
            if not mat.use_nodes:
                continue
            nodes, links = mat.node_tree.nodes, mat.node_tree.links
            bs = next((n for n in nodes if n.type == 'BSDF_PRINCIPLED'), None)
            diffuse = next((n for n in nodes if n.type == 'TEX_IMAGE' and n.image and 'diffuse' in n.image.name), None)
            if bs:
                bs.inputs['Metallic'].default_value = 0
                if diffuse:
                    links.new(diffuse.outputs['Color'], bs.inputs['Base Color'])
                # Runtime uses a painted diffuse finish. Do not ship unused PBR
                # maps, or high-frequency normal detail that aliases on a phone.
                for socket in ('Normal', 'Metallic', 'Roughness'):
                    for link in list(bs.inputs[socket].links):
                        links.remove(link)
                bs.inputs['Roughness'].default_value = 0.94
                if diffuse:
                    cap_texture = 2048 if asset == 'hero_tree_refined' else (512 if asset in ('leaf', 'berries', 'herbs', 'fungus') else 1024)
                    original = diffuse.image
                    image = original.copy()
                    if max(image.size) > cap_texture:
                        ratio = cap_texture / max(image.size)
                        image.scale(round(image.size[0]*ratio), round(image.size[1]*ratio))
                    image.pack()
                    diffuse.image = image
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    before = sum(len(p.vertices)-2 for p in obj.data.polygons)
    if before > cap:
        modifier = obj.modifiers.new('Game copy decimation', 'DECIMATE')
        modifier.ratio = cap / before
        modifier.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    after = sum(len(p.vertices)-2 for p in obj.data.polygons)
    bpy.ops.export_scene.gltf(filepath=str(OUT / (asset + '.glb')), export_format='GLB',
                              use_selection=True, export_cameras=False, export_lights=False,
                              export_extras=False, export_image_format='AUTO')
    report['assets'].append({'asset': asset, 'triangles_before': before, 'triangles_after': after,
                             'bytes': (OUT / (asset + '.glb')).stat().st_size})
    obj.select_set(False)
    print('GAME_ASSET', asset, before, '->', after, flush=True)

for asset, cap in CAPS.items():
    export_mesh(asset, bpy.data.objects['SOURCE_' + asset], cap)
for name, asset, cap in [('NurbsPath', 'authored_roots', 5000), ('Plane.001', 'authored_root_arch', 2200)]:
    export_mesh(asset, bpy.data.objects[name], cap, plain=True)
for source, dest in [('ground_refined/textures/ground_soil_basecolor.png', 'soil.png'),
                     ('root/textures/root_diffuse.png', 'bark.png')]:
    shutil.copyfile(LIBRARY / source, TEXTURES / dest)
(OUT / 'layout.json').write_text(json.dumps({'coordinate_system': 'Godot Y-up', 'placements': placements}, indent=2))
report['source_unchanged'] = hashlib.sha256(SOURCE.read_bytes()).hexdigest() == report['source_sha256']
(OUT / 'optimization.json').write_text(json.dumps(report, indent=2))
print('GAME_EXPORT_DONE', len(placements), 'placements', flush=True)
