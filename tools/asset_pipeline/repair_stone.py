import bpy,bmesh,json
from pathlib import Path
A=Path('/Users/mattiaslind/Insync/mattiaslind93@gmail.com/Google Drive/Pipeline/017_MageSweeper/incoming/ai_assets_v002')
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(A/'rock_c/model.glb'));o=bpy.context.selected_objects[0];bpy.context.view_layer.objects.active=o
bm=bmesh.new();bm.from_mesh(o.data);result=bmesh.ops.convex_hull(bm,input=list(bm.verts),use_existing_faces=False)
bmesh.ops.delete(bm,geom=result['geom_interior'],context='VERTS');bm.to_mesh(o.data);bm.free()
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(island_margin=.025);bpy.ops.object.mode_set(mode='OBJECT')
m=bpy.data.materials.new('rock_c_repaired');m.use_nodes=True;o.data.materials.clear();o.data.materials.append(m);n=m.node_tree.nodes;l=m.node_tree.links;bs=n.get('Principled BSDF');tex=n.new('ShaderNodeTexImage')
f=next((A/'rock_a/textures').glob('*diffuse*'));tex.image=bpy.data.images.load(str(f));tex.projection='BOX';tex.projection_blend=.25;co=n.new('ShaderNodeTexCoord');l.new(co.outputs['Generated'],tex.inputs['Vector']);l.new(tex.outputs['Color'],bs.inputs['Base Color']);bs.inputs['Roughness'].default_value=.9
im=bpy.data.images.new('rock_c_repaired_color',1024,1024);dest=n.new('ShaderNodeTexImage');dest.image=im;n.active=dest
s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=8;s.render.bake.use_pass_direct=False;s.render.bake.use_pass_indirect=False;s.render.bake.use_pass_color=True
bpy.ops.object.bake(type='DIFFUSE');l.new(dest.outputs['Color'],bs.inputs['Base Color']);n.remove(tex);n.remove(co);im.filepath_raw=str(A/'rock_c/textures/rock_c_repaired_color.png');im.file_format='PNG';im.save();im.pack()
bpy.ops.export_scene.gltf(filepath=str(A/'rock_c/model.glb'),export_format='GLB',use_selection=True)
d=json.loads((A/'rock_c/prepared.json').read_text());d['polygons']=len(o.data.polygons);d['adaptation']='Rebuilt closed convex outer shell from failed Rodin stone, re-UVed and baked 1K stone material from rock_a.';(A/'rock_c/prepared.json').write_text(json.dumps(d,indent=2))
from mathutils import Vector
s.render.resolution_x=400;s.render.resolution_y=400;s.render.resolution_percentage=100;s.cycles.samples=16;s.cycles.use_denoising=True
s.world=bpy.data.worlds.new('Studio');s.world.use_nodes=True;s.world.node_tree.nodes['Background'].inputs[0].default_value=(.35,.35,.35,1)
bpy.ops.object.camera_add(location=(1.5,-2,1.6));c=bpy.context.object;c.rotation_euler=(Vector((0,0,.15))-c.location).to_track_quat('-Z','Y').to_euler();c.data.type='ORTHO';c.data.ortho_scale=1.55;s.camera=c
bpy.ops.object.light_add(type='AREA',location=(0,-2,3));bpy.context.object.data.energy=180;bpy.context.object.data.size=4
s.render.filepath=str(A/'rock_c/preview.png');bpy.ops.render.render(write_still=True)
