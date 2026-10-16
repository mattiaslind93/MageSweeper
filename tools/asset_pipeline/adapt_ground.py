import bpy,json
from pathlib import Path
B=Path('/Users/mattiaslind/Insync/mattiaslind93@gmail.com/Google Drive/Pipeline/017_MageSweeper/incoming/ai_assets_v002');F=B/'ground_refined'
bpy.ops.import_scene.gltf(filepath=str(F/'model.glb'))
o=next(o for o in bpy.context.selected_objects if o.type=='MESH');bpy.context.view_layer.objects.active=o
height=max(v.co.z for v in o.data.vertices)
for v in o.data.vertices:v.co.z*=.018/max(height,.0001)
uv=o.data.uv_layers.active or o.data.uv_layers.new()
for poly in o.data.polygons:
 for li in poly.loop_indices:
  v=o.data.vertices[o.data.loops[li].vertex_index];uv.data[li].uv=(v.co.x*2+.5,v.co.y*2+.5)
m=bpy.data.materials.new('ForestSoil_Painted');m.use_nodes=True;bs=m.node_tree.nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.92
im=bpy.data.images.load(str(B/'references/ground_soil_texture.png'));im.name='ground_soil_basecolor'
if max(im.size)>2048:im.scale(2048,2048)
im.filepath_raw=str(F/'textures/ground_soil_basecolor.png');im.file_format='PNG';im.save();im.pack()
n=m.node_tree.nodes.new('ShaderNodeTexImage');n.image=im;m.node_tree.links.new(n.outputs['Color'],bs.inputs['Base Color']);o.data.materials.clear();o.data.materials.append(m)
bpy.ops.export_scene.gltf(filepath=str(F/'model.glb'),export_format='GLB',use_selection=True)
d=json.loads((F/'prepared.json').read_text());d['adaptation']='Flattened to a thin walkable terrain patch; planar UV; extra generated painted soil basecolor replaces unsuitable Rodin material.';d['images']=[{'name':im.name,'size':list(im.size)}];d['dimensions']=list(o.dimensions);(F/'prepared.json').write_text(json.dumps(d,indent=2))
