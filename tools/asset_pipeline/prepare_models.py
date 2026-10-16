import bpy,sys,json,math
from pathlib import Path
from mathutils import Vector,Matrix
BASE=Path('/Users/mattiaslind/Insync/mattiaslind93@gmail.com/Google Drive/Pipeline/017_MageSweeper/incoming/ai_assets_v002')
TARGET={'rock_a':3000,'rock_b':3000,'rock_c':22000,'hero_tree':18000,'background_tree':6000,'ground':8000,'root':4500,'leaf':320,'bush':5500,'fungus':1400,'herbs':2500,'branch':2500,'berries':1800}
TARGET.update({'hero_tree_refined':18000,'ground_refined':8000})
args=[a for a in sys.argv[sys.argv.index('--')+1:] if a!='--force'] if '--' in sys.argv else list(TARGET)
for name in args:
 folder=BASE/name
 raw=folder/'raw.glb'
 if not raw.exists():raw=Path('/Users/mattiaslind/Documents/GItHub/MageSweeper/build/fal/source_downloads_v002')/(name+'_raw.glb')
 if not raw.exists():continue
 if (folder/'model.glb').exists() and '--force' not in sys.argv:print(name,'already prepared');continue
 bpy.ops.wm.read_factory_settings(use_empty=True)
 bpy.ops.import_scene.gltf(filepath=str(raw))
 meshes=[o for o in bpy.context.scene.objects if o.type=='MESH']
 bpy.ops.object.select_all(action='DESELECT')
 for o in meshes:o.select_set(True)
 bpy.context.view_layer.objects.active=meshes[0]
 bpy.ops.object.join();o=bpy.context.object
 bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
 o.name=name;o.data.name=name+'_mesh'
 if name in ('leaf','ground','ground_refined','rock_c','root'):
  dims=list(o.dimensions);axis=dims.index(min(dims))
  rot=Matrix.Rotation(math.pi/2,4,'Y' if axis==0 else 'X') if axis!=2 else Matrix.Identity(4)
  o.data.transform(rot)
 points=[v.co for v in o.data.vertices];lo=Vector([min(v[i] for v in points) for i in range(3)]);hi=Vector([max(v[i] for v in points) for i in range(3)])
 size=max(hi-lo);center=Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
 for v in o.data.vertices:v.co=(v.co-center)/size
 o.data.update()
 bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.remove_doubles(threshold=.00001);bpy.ops.object.mode_set(mode='OBJECT')
 before=len(o.data.polygons)
 if before>TARGET[name]:
  mod=o.modifiers.new('Game mesh simplification','DECIMATE');mod.ratio=TARGET[name]/before
  bpy.ops.object.modifier_apply(modifier=mod.name)
 cap=2048 if name in ('hero_tree','ground','hero_tree_refined','ground_refined') else 1024
 texdir=folder/'textures';texdir.mkdir(exist_ok=True)
 images=[]
 for idx,im in enumerate(list(bpy.data.images)):
  if not im.size[0]:continue
  old=list(im.size)
  if max(im.size)>cap:
   ratio=cap/max(im.size);im.scale(max(1,round(im.size[0]*ratio)),max(1,round(im.size[1]*ratio)))
  im.name=name+'_'+im.name
  im.filepath_raw=str(texdir/(im.name+'.png'));im.file_format='PNG';im.save();im.pack()
  images.append({'name':im.name,'source_size':old,'size':list(im.size)})
 for i,m in enumerate(o.data.materials):
  m.name=name+'_material_'+str(i)
  if m.use_nodes:
   for n in m.node_tree.nodes:
    if n.type=='BSDF_PRINCIPLED':n.inputs['Metallic'].default_value=0
 bpy.ops.export_scene.gltf(filepath=str(folder/'model.glb'),export_format='GLB',use_selection=True,export_image_format='AUTO')
 report={'asset':name,'polygons_before':before,'polygons':len(o.data.polygons),'dimensions':list(o.dimensions),'texture_limit':cap,'images':images}
 (folder/'prepared.json').write_text(json.dumps(report,indent=2))
 s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=16;s.cycles.use_denoising=True
 s.render.resolution_x=400;s.render.resolution_y=400;s.render.resolution_percentage=100
 s.world=bpy.data.worlds.new('Studio');s.world.use_nodes=True;s.world.node_tree.nodes['Background'].inputs[0].default_value=(.35,.35,.35,1);s.world.node_tree.nodes['Background'].inputs[1].default_value=.5
 bpy.ops.object.camera_add();c=bpy.context.object;target=Vector((0,0,o.dimensions.z*.45));c.location=target+Vector((1.5,-2,1.6));c.rotation_euler=(target-c.location).to_track_quat('-Z','Y').to_euler();c.data.type='ORTHO';c.data.ortho_scale=1.55;s.camera=c
 bpy.ops.object.light_add(type='AREA',location=(0,-2,3));l=bpy.context.object;l.data.energy=180;l.data.shape='DISK';l.data.size=4
 s.render.filepath=str(folder/'preview.png');bpy.ops.render.render(write_still=True)
 print('PREPARED',name,flush=True)
