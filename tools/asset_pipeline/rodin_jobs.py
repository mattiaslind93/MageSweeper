"""Explicit image-to-Rodin asset jobs. Never automatically resubmit a recorded job."""
import sys,json,base64,argparse,urllib.request,urllib.error,urllib.parse
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from fal_api import load_key,NoRedirect
BASE=Path('/Users/mattiaslind/Insync/mattiaslind93@gmail.com/Google Drive/Pipeline/017_MageSweeper/incoming/ai_assets_v002')
MODEL='fal-ai/hyper3d/rodin/v2.5'
def api(url,payload=None):
 if urllib.parse.urlparse(url).hostname!='queue.fal.run':raise ValueError('Unexpected API host')
 headers={'Authorization':'Key '+load_key(),'Content-Type':'application/json'}
 req=urllib.request.Request(url,data=json.dumps(payload).encode() if payload is not None else None,headers=headers)
 try:
  with urllib.request.build_opener(NoRedirect()).open(req,timeout=90) as r:return json.load(r)
 except urllib.error.HTTPError as e:
  print('API HTTP',e.code);raise RuntimeError('Request failed; inspect job record, never blindly retry') from None

def submit(name):
 folder=BASE/name;folder.mkdir(exist_ok=True);jp=folder/'job.json'
 if jp.exists(): print(name,'already recorded');return
 img=BASE/'references'/f'{name}.png'
 payload=dict(image_urls=['data:image/png;base64,'+base64.b64encode(img.read_bytes()).decode()],tier='Gen-2.5-High',geometry_file_format='glb',material='PBR',quality_mesh_option='20K Triangle',texture_mode='low',hd_texture=False,texture_delight=True,use_original_alpha=True,seed=1729,preview_render=True)
 if name.endswith('_refined'):
  payload['texture_mode']='high'
  payload['prompt']='Faithfully preserve the provided object. Detailed hand-painted grey brown bark and restrained lichen, neutral albedo without baked light.' if name.startswith('hero_tree') else 'A very thin flat forest ground patch. Mostly smooth compacted earth with sparse leaves at its edges. Nearly planar top, no mounds, no bushes, no raised blocks.'
 meta={k:v for k,v in payload.items() if k!='image_urls'};meta.update(asset=name,reference=str(img),state='submitting',estimated_usd=.4,model=MODEL)
 jp.write_text(json.dumps(meta,indent=2))
 result=api('https://queue.fal.run/'+MODEL,payload)
 meta.update(result);meta['state']='submitted';jp.write_text(json.dumps(meta,indent=2));print(name,'submitted',result.get('request_id'))

def poll(name):
 folder=BASE/name;j=json.loads((folder/'job.json').read_text())
 if (folder/'model.glb').exists():print(name,'prepared');return
 if (folder/'raw.glb').exists():print(name,'downloaded');return
 status=api(j['status_url']);print(name,status.get('status'))
 (folder/'status.json').write_text(json.dumps(status,indent=2))
 if status.get('status')!='COMPLETED':return
 result=api(j['response_url']);(folder/'result.json').write_text(json.dumps(result,indent=2))
 url=result['model_mesh']['url']
 if urllib.parse.urlparse(url).scheme!='https':raise ValueError('Non HTTPS asset')
 # Download without credentials; these are the returned model files, not media previews.
 with urllib.request.urlopen(url,timeout=90) as r:(folder/'raw.glb').write_bytes(r.read())
 print(name,'model saved')
if __name__=='__main__':
 a=argparse.ArgumentParser();a.add_argument('action',choices=['submit','poll']);a.add_argument('names',nargs='+');opts=a.parse_args()
 for name in opts.names:
  if not name.replace('_','').isalnum():raise ValueError('Bad asset name')
  (submit if opts.action=='submit' else poll)(name)
