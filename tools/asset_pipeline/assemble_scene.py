import bpy,math,random,json,sys
from pathlib import Path
from mathutils import Vector,Matrix
BASE=Path('/Users/mattiaslind/Insync/mattiaslind93@gmail.com/Google Drive/Pipeline/017_MageSweeper')
AS=BASE/'incoming/ai_assets_v002';OUT=BASE/'model/master/v002/MageSweeper_Master_6x8_v002.blend'
rng=random.Random(1729)
s=bpy.context.scene
original=list(s.objects)
col=bpy.data.collections.new('ENV_AI_v002');s.collection.children.link(col)
lib=bpy.data.collections.new('AI_ASSET_LIBRARY');s.collection.children.link(lib);lib.hide_render=True;lib.hide_viewport=True
sources={}
for folder in sorted(AS.iterdir()):
 if not (folder/'model.glb').exists():continue
 before=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=str(folder/'model.glb'))
 imported=set(bpy.data.objects)-before
 meshes=[o for o in imported if o.type=='MESH']
 for o in imported:
  for c in list(o.users_collection):c.objects.unlink(o)
  lib.objects.link(o)
 if len(meshes)!=1:raise RuntimeError('Expected one prepared mesh')
 o=meshes[0];o.name='SOURCE_'+folder.name;o['source_asset']=folder.name;sources[folder.name]=o
 # Slab and root should lie along ground, not stand upright after AI orientation.
 if folder.name in ('rock_c','root'):
  axis=list(o.dimensions).index(min(o.dimensions))
  if axis!=2:o.data.transform(Matrix.Rotation(math.pi/2,4,'Y' if axis==0 else 'X'))
  pts=[v.co for v in o.data.vertices];lo=Vector([min(v[i] for v in pts) for i in range(3)]);hi=Vector([max(v[i] for v in pts) for i in range(3)])
  center=Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
  for v in o.data.vertices:v.co-=center
  o.data.update()
for base in ['hero_tree','ground']:
 if base+'_refined' in sources:sources[base]=sources[base+'_refined']
bpy.context.view_layer.update()

def hide(o):o.hide_render=True;o.hide_set(True)
def inst(asset,name,loc,scale=1,rot=(0,0,0),dims=None):
 src=sources[asset];o=bpy.data.objects.new(name,src.data);col.objects.link(o);o.location=loc;o.rotation_euler=rot
 o.scale=(scale,scale,scale) if isinstance(scale,(float,int)) else scale
 if dims:
  o.scale=tuple(dims[i]/max(src.dimensions[i],.0001) for i in range(3))
 o['asset_id']=asset;o['source_model']=str(AS/src.get('source_asset',asset)/'model.glb');return o

def box_material(name,src,repeat=(3,3,3)):
 m=src.data.materials[0].copy();m.name=name;n=m.node_tree.nodes;l=m.node_tree.links
 coord=n.new('ShaderNodeTexCoord');mapping=n.new('ShaderNodeVectorMath');mapping.operation='MULTIPLY';mapping.inputs[1].default_value=repeat;l.new(coord.outputs['Generated'],mapping.inputs[0])
 for tex in n:
  if tex.type=='TEX_IMAGE':tex.projection='BOX';tex.projection_blend=.3;l.new(mapping.outputs[0],tex.inputs['Vector'])
 if name=='Bark_on_original_roots':
  bs=next(x for x in n if x.type=='BSDF_PRINCIPLED');sock=bs.inputs['Base Color']
  if sock.links:
   prev=sock.links[0].from_socket;adjust=n.new('ShaderNodeHueSaturation');adjust.inputs['Saturation'].default_value=.7;adjust.inputs['Value'].default_value=.62;l.new(prev,adjust.inputs['Color']);l.new(adjust.outputs['Color'],sock)
 return m
# Retain every original object; hide only replaced geometry in this new version.
for o in original:
 if o.type=='MESH' and (o.name.startswith(('Leaf_','Surface','BorderStone','Cylinder','Cube.')) or o.name in ('Cube','Ground','Ground_Base')):hide(o)
# Existing root network and terrain retain exact art-directed shapes, textured from generated asset families.
bark=box_material('Bark_on_original_roots',sources['root'],(5,8,3))
for n in ['NurbsPath','Plane.001']:
 o=bpy.data.objects[n];o.data.materials.clear();o.data.materials.append(bark);o['asset_material_source']='root'
terrain=bpy.data.objects['Plane'];terrain.data.materials.clear();terrain.data.materials.append(box_material('Forest_floor_surround',sources['ground'],(4,4,1)))
# AI terrain is constrained to a shallow surface so the game board stays walkable.
g=inst('ground','ForestFloor_PlayArea',(0,0,-.16),dims=(12.8,15.3,.18))
# Preserve baseline main-tree location and overall scale while blending root base below terrain.
hero=inst('hero_tree','HeroTree',(1.2,7.5,-1.2),dims=(15.8,12.0,16.8),rot=(0,0,0))
# Reuse the three rocks at all user-authored block locations.
for i,o in enumerate(sorted([o for o in original if o.name.startswith('Cube.')],key=lambda x:x.name)):
 idx=int(o.name.split('.')[1]);asset=['rock_a','rock_b','rock_c'][i%3]
 target=max(o.dimensions.x,o.dimensions.y)
 # Foreground blocks are compositional boulders. Keep their authored location and width.
 width=target;src=sources[asset]
 z=-.7 if idx<=3 else -.15
 rock=inst(asset,'Boulder_%02d'%idx,(o.location.x,o.location.y,z),width,rot=(0,0,o.rotation_euler.z))
 if asset=='rock_b':rock.scale.z*=.70
for i,o in enumerate([o for o in original if o.name.startswith('BorderStone')]):
 inst(['rock_a','rock_b','rock_c'][i%3],'Pebble_%02d'%i,(o.location.x,o.location.y,-.06),max(o.dimensions.x,.24),rot=(0,0,rng.uniform(0,math.tau)))
# Background trees follow original cylinder axes; source branches add depth around those axes.
for i,o in enumerate([o for o in original if o.name.startswith('Cylinder')]):
 axis=o.matrix_world.to_quaternion()@Vector((0,0,1));length=o.dimensions.z
 base=o.matrix_world.translation-axis*length*.5
 t=inst('background_tree','BackgroundTree_%02d'%i,base,rot=o.rotation_euler,dims=(o.dimensions.x*3.0,o.dimensions.y*3.0,length*1.25))
# Additional instanced forest depth, outside the playable area.
for i in range(20):
 x=rng.uniform(-24,25);y=rng.uniform(18,48)
 inst('background_tree','ForestDepth_%02d'%i,(x,y,-35),(10,10,rng.uniform(55,70)),rot=(rng.uniform(-.15,.15),rng.uniform(-.15,.15),rng.uniform(0,math.tau)))
# Low organic leaf piles: separate leaves, stable tile parents, no 48 baked bushes.
leafm=sources['leaf'].data.materials[0]
leaf_variants=[]
for j,amount in enumerate((.92,1.0,1.08)):
 m=leafm.copy();m.name='AutumnLeaf_Tone_'+str(j);nodes=m.node_tree.nodes;links=m.node_tree.links
 bs=next(n for n in nodes if n.type=='BSDF_PRINCIPLED');sock=bs.inputs['Base Color']
 if sock.links:
  old=sock.links[0].from_socket;mix=nodes.new('ShaderNodeHueSaturation');mix.inputs['Hue'].default_value=.5+(j-1)*.025;mix.inputs['Saturation'].default_value=1.08;mix.inputs['Value'].default_value=amount;links.new(old,mix.inputs['Color']);links.new(mix.outputs['Color'],sock)
 leaf_variants.append(m)
leaf_meshes=[]
for j,m in enumerate(leaf_variants):
 me=sources['leaf'].data.copy();me.materials.clear();me.materials.append(m);leaf_meshes.append(me)
for ti,tile in enumerate(sorted([o for o in original if o.name.startswith('Tile_')],key=lambda o:o.name)):
 anchor=bpy.data.objects.new('LeafPile_'+tile.name,None);col.objects.link(anchor);anchor.location=tile.matrix_world.translation
 anchor['tile_anchor']=tile.name
 for j in range(15):
  ang=j*2.39996+ti;rad=.29*math.sqrt((j+1)/15)
  z=.035+.20*(1-rad/.31)
  o=inst('leaf','PileLeaf_%02d_%02d'%(ti,j),(rad*math.cos(ang),rad*math.sin(ang),z),rng.uniform(.34,.46),rot=(rng.uniform(-.25,.25),rng.uniform(-.2,.2),ang+rng.random()))
  o.data=leaf_meshes[(ti+j)%3];o.parent=anchor
# Background/edge foliage stays outside six by eight play grid.
for i in range(55):
 side=-1 if i%2 else 1;x=side*rng.uniform(3.65,7.4);y=rng.uniform(-7,9)
 z=-.12 if -4.7<y<5 else -.35
 inst('bush','EdgeBush_%03d'%i,(x,y,z),rng.uniform(.65,1.55),rot=(0,0,rng.uniform(0,math.tau)))
 if 'herbs' in sources:inst('herbs','DryHerbs_%03d'%i,(x+rng.uniform(-.4,.4),y+.3,z),rng.uniform(.45,1.15),rot=(0,0,rng.uniform(0,math.tau)))
for i in range(440):
 x=rng.uniform(-7.5,7.5);y=rng.uniform(-8,9)
 if abs(x)<3 and abs(y)<4 and rng.random()<.7:continue
 z=.025 if abs(x)<5.5 and abs(y)<6 else -.15
 o=inst('leaf','LeafLitter_%03d'%i,(x,y,z),rng.uniform(.18,.4),rot=(rng.uniform(-.12,.12),rng.uniform(-.12,.12),rng.uniform(0,math.tau)));o.data=leaf_meshes[i%3]
# A few connecting roots, reusing one shape; main authored roots remain.
for i,(x,y,z,angle,scale) in enumerate([(-4.8,3.0,-.2,.1,2.4),(4.9,4.1,-.2,-.5,2.5),(-5.5,-2.7,-.25,1.2,1.8)]):
 inst('root','RootDetail_%02d'%i,(x,y,z),scale,rot=(0,0,angle))
# Shelf fungi mounted on camera-facing trunk area; final positions can be tuned by ray casting later.
for i,(x,y,z,k) in enumerate([(2.1,5.1,3.0,.85),(2.2,5.0,3.5,1.0),(1.8,5.0,4.0,.7)]):
 inst('fungus','ShelfFungus_%02d'%i,(x,y,z),k,rot=(0,0,.2))
if 'branch' in sources:
 for i,(x,y,z,k) in enumerate([(-5,4,3,2.0),(5,5,4,2.4),(-5,-5,2,1.8),(6,-4,2,2.1),(-7,12,6,3),(7,14,6,3)]):
  inst('branch','LeafyBranch_%02d'%i,(x,y,z),k,rot=(.1,.2,rng.uniform(0,math.tau)))
if 'berries' in sources:
 for i,loc in enumerate([(-3.6,-1.8,.08),(3.8,1.6,.08)]):inst('berries','Berries_%02d'%i,loc,.27)
# Seat mounted fungi against the generated trunk rather than guessed air positions.
bpy.context.view_layer.update()
for o in list(col.objects):
 if o.name.startswith('ShelfFungus'):
  inv=hero.matrix_world.inverted();origin=Vector((o.location.x,-20,o.location.z))
  hit,point,normal,index=hero.ray_cast(inv@origin,(inv.to_3x3()@Vector((0,1,0))).normalized())
  if hit:o.location.y=(hero.matrix_world@point).y-.2
# Sparse leafy boughs on distant forest trees and above the clearing.
if 'branch' in sources:
 for i in range(16):
  x=rng.choice([-1,1])*rng.uniform(5.5,15);y=rng.uniform(9,26);z=rng.uniform(4,9)
  inst('branch','CanopyBranch_%02d'%i,(x,y,z),rng.uniform(2,4),rot=(0,rng.uniform(-.5,.5),rng.uniform(0,math.tau)))
# Character stays untouched. Scene scale is artistic: 1 game unit represents about 25 cm.
s['art_scale_meters_per_unit']=.25;s['asset_pipeline_version']='v002';s['character_generated']=False
# Render lighting, preserving original light objects but disabling them in the new version.
for o in original:
 if o.type=='LIGHT':o.hide_render=True
world=bpy.data.worlds.new('AutumnWorld');world.use_nodes=True;world.node_tree.nodes['Background'].inputs[0].default_value=(.28,.25,.20,1);world.node_tree.nodes['Background'].inputs[1].default_value=.5;s.world=world
for name,loc,power,size,color in [('Warm canopy light',(-6,5,14),2200,8,(1,.72,.43)),('Soft camera fill',(0,-7,10),1300,10,(.68,.78,1))]:
 ld=bpy.data.lights.new(name,'AREA');ld.energy=power;ld.shape='DISK';ld.size=size;ld.color=color;o=bpy.data.objects.new(name,ld);col.objects.link(o);o.location=loc;o.rotation_euler=(Vector((0,1,0))-o.location).to_track_quat('-Z','Y').to_euler()
s.camera=bpy.data.objects['Camera_Start_35mm'];s.render.engine='CYCLES';s.cycles.samples=32;s.cycles.use_denoising=True;s.render.resolution_x=860;s.render.resolution_y=1720;s.render.resolution_percentage=75
s.view_settings.view_transform='AgX'
for a in bpy.data.screens:
 for area in a.areas:
  if area.type=='VIEW_3D':area.spaces.active.region_3d.view_perspective='CAMERA';area.spaces.active.shading.type='MATERIAL'
bpy.ops.object.select_all(action='DESELECT');hero.select_set(True);bpy.context.view_layer.objects.active=hero
bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(OUT))
s.render.filepath=str(AS/'scene_start.png');bpy.ops.render.render(write_still=True)
s.camera=bpy.data.objects['Camera_Overview_35mm'];s.render.filepath=str(AS/'scene_overview.png');bpy.ops.render.render(write_still=True)
print('ASSEMBLED',str(OUT))
