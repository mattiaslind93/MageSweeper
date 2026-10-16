from pathlib import Path
import json,hashlib
BASE=Path('/Users/mattiaslind/Insync/mattiaslind93@gmail.com/Google Drive/Pipeline/017_MageSweeper');A=BASE/'incoming/ai_assets_v002'
briefs={
'rock_a':'Squat rounded asymmetrical blue-grey granite boulder, broad low dome, chipped corner, painted facets, sparse ochre lichen and muted moss in two crevices.',
'rock_b':'Upright irregular blue-grey granite boulder, taller than wide, tapering angular silhouette, broad weather-worn planes, sparse ochre lichen, one deep diagonal crack.',
'rock_c':'Long low flat irregular grey slate-granite slab, asymmetric triangular wedge, broad horizontal stepped strata, chipped edge and tiny ochre lichen patches.',
'hero_tree':'Ancient autumn woodland hero trunk, spreading buttress roots and five tapering main branches. Preserve supplied Blender silhouette. Deep grey-brown bark, sparse muted moss/ochre lichen. Full-size tree seen by a squirrel, not bonsai. No canopy.',
'background_tree':'Tall slender mature deciduous tree trunk with three sparse bare branches, broad vertical grey-brown bark grooves, small root flare. Full-size forest tree, no canopy.',
'root':'Exposed gnarled long horizontal root segment, shallow S curve, two tapering forks, deeply grooved grey-brown bark, sparse ochre lichen. Broad attachment end to three thinner tips.',
'ground':'Broad shallow irregular forest floor patch around three meters wide at squirrel scale. Nearly flat compacted warm umber earth, sparse small orange leaves and gravel at edges, clear fine dirt center. No grid or thick cutaway block.',
'leaf':'One orange maple leaf with five broad pointed lobes, curled tips, short brown petiole, readable midrib, broad painted burnt-orange/ochre shapes. Lying nearly horizontal.',
'bush':'Compact low autumn bramble bush, branching dark brown stems and rounded russet-orange lobed leaf clusters, squat wider-than-tall shape, visible twig base.',
'fungus':'One thick semicircular shelf fungus bracket, burnt-orange/ochre concentric painted cap, scalloped cream underside, horizontal, no trunk or stem.',
'herbs':'Small dry woodland grass tuft, seven sturdy curved stems, cream seed heads, readable ochre blades, compact base, simplified real-time geometry.',
'branch':'Short arching grey-brown twig, two offshoots and seven orange-russet maple leaves, airy asymmetric horizontal silhouette with spaces between leaves.',
'berries':'Small cluster of five plump dark reddish-purple berries on short brown forked stem, one muted ochre leaf, subtle painted highlight and bloom, squirrel-paw scale.'}
manifest={'date':'2026-09-23','image_generation':'built-in image_gen','image_direction':'One image per asset; isolated subject; neutral diffuse light; three-quarter view about 30 degrees above; flat neutral background or real alpha; no UI, text or characters. Painterly autumn woodland; player is a squirrel. Briefs below record prompt intent, not model output guarantees.','scale_meters_per_game_unit':.25,'assets':[]}
for n,brief in briefs.items():
 selected=n+'_refined' if (A/(n+'_refined')/'model.glb').exists() else n
 f=A/selected/'prepared.json'
 d=json.loads(f.read_text()) if f.exists() else {}
 d.update(id=n,selected_model=selected+'/model.glb',reference='references/'+n+'.png',image_prompt_brief=brief)
 manifest['assets'].append(d)
jobs=list(A.glob('*/job.json'));manifest['rodin_submissions']=len(jobs);manifest['estimated_generation_usd']=len(jobs)*.4
(A/'manifest.json').write_text(json.dumps(manifest,indent=2,ensure_ascii=False))
print('Documented',len(briefs),'assets;',len(jobs),'generation jobs')
