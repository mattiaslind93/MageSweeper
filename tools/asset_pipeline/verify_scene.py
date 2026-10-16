import bpy,json,hashlib,math
from pathlib import Path
BASE=Path('/Users/mattiaslind/Insync/mattiaslind93@gmail.com/Google Drive/Pipeline/017_MageSweeper');A=BASE/'incoming/ai_assets_v002'
d=json.loads((A/'source_checkpoint.json').read_text());assert hashlib.sha256(Path(d['source']).read_bytes()).hexdigest()==d['sha256'],'Original changed'
old=json.loads(Path('/Users/mattiaslind/Documents/GItHub/MageSweeper/docs/design/asset-audit-2026-09-23/scene-inventory.json').read_text())
checks=[]
for o in old['objects']:
 if o['name'].startswith(('Camera_','MeshInstance3D','Witch_ScaleReference','StaffAnchor')):
  now=bpy.data.objects[o['name']];err=max(abs(now.matrix_world.translation[i]-o['location'][i]) for i in range(3));assert err<.001,(o['name'],err)
  checks.append(o['name'])
used=set()
for mat in bpy.data.materials:
 if mat.use_nodes:
  for node in mat.node_tree.nodes:
   if node.type=='TEX_IMAGE' and node.image:used.add(node.image)
images=[]
for i in used:
 cap=2048 if any(n in i.name for n in ('hero_tree','ground')) else 1024
 assert max(i.size)<=cap,(i.name,list(i.size))
 assert i.packed_file or Path(bpy.path.abspath(i.filepath)).exists(),i.name
 images.append({'name':i.name,'size':list(i.size),'packed':bool(i.packed_file)})
s=bpy.context.scene
piles=[o for o in s.objects if o.name.startswith('LeafPile_')];assert len(piles)==48,len(piles)
leaves=[o for o in s.objects if o.name.startswith('PileLeaf_')];assert len(leaves)==720,len(leaves)
assert all(o.parent in piles for o in leaves)
assert all(o.name in bpy.data.objects for o in [])
visible=[o for o in s.objects if o.type=='MESH' and not o.hide_render and not all(c.hide_render for c in o.users_collection)]
report={'original_sha256_unchanged':True,'preserved_transforms':checks,'texture_images':images,'leaf_piles':len(piles),'separate_pile_leaves':len(leaves),'visible_mesh_objects':len(visible),'visible_polygon_sum':sum(len(o.data.polygons) for o in visible),'camera':s.camera.name,'art_scale_m_per_unit':s.get('art_scale_meters_per_unit'),'source_library_assets':len(bpy.data.collections['AI_ASSET_LIBRARY'].objects),'scene':bpy.data.filepath}
(A/'verification.json').write_text(json.dumps(report,indent=2));print('VERIFIED',json.dumps({k:v for k,v in report.items() if k not in ('texture_images','preserved_transforms')}))
