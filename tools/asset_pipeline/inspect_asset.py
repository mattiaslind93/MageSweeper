import bpy,json,sys
from pathlib import Path
p=Path(sys.argv[sys.argv.index('--')+1])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(p))
print('ASSET',json.dumps({'objects':[{'name':o.name,'type':o.type,'dims':list(o.dimensions),'verts':len(o.data.vertices) if o.type=='MESH' else 0} for o in bpy.data.objects],'images':[{'name':i.name,'size':list(i.size)} for i in bpy.data.images]}))
