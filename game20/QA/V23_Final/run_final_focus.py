from pathlib import Path
from concurrent.futures import ThreadPoolExecutor,as_completed
import os,subprocess,time
game=Path(__file__).resolve().parents[2]; root=game.parent; out=root/'proof'/'final_focus'
cases=[]
for tag,wide in [('16','no'),('20','yes')]:
 for name,script,extra in [('bridge','V211_Bridge/crossing.gd',{'EXPECT_FIX':'yes'}),('inn','V22C_Inn/probe.gd',{}),('forest','V22C_Forest/forest_probe.gd',{}),('root_warning','V22D_RootLab/warning_probe.gd',{'WIDE':'0' if wide=='no' else '1'}),('vault_collision','V20C_Vault/vault_c_collision.gd',{'WIDE':'0' if wide=='no' else '1'})]:
  cases.append((name+tag,script,dict(WIDE=wide,**{k:v for k,v in extra.items() if k!='WIDE'})|({'WIDE':extra['WIDE']} if 'WIDE' in extra else {})))
cases += [('vault_route','V18/vault_traverse.gd',{}),('collision','V20_Collision/collision_probe.gd',{'EXPECT_FIX':'yes'}),('road16','V212/merged_road_probe.gd',{'WIDE':'no','ROUTES':str(game/'QA/V212_Roads/routes.json')})]
def run(row):
 n,s,extra=row; d=out/n
 for name in ['data','config','cache','frames']:(d/name).mkdir(parents=True,exist_ok=True)
 env=dict(os.environ,XDG_DATA_HOME=str(d/'data'),XDG_CONFIG_HOME=str(d/'config'),XDG_CACHE_HOME=str(d/'cache'),OUT=str(d/'frames'),FILM=str(d/'frames'),CAPTURES=str(d/'frames'),**extra)
 st=time.monotonic()
 with (d/'test.log').open('w') as f:
  try:p=subprocess.run(['godot','--headless','--path',str(game),'--script',str(game/'QA'/s),'--','--grid-check'],env=env,stdout=f,stderr=subprocess.STDOUT,timeout=270)
  except subprocess.TimeoutExpired:return n,'TIMEOUT',-1,-1,round(time.monotonic()-st,1)
 log=(d/'test.log').read_text(errors='replace')
 return n,p.returncode,log.count('SCRIPT ERROR'),log.count('ERROR:'),round(time.monotonic()-st,1)
with ThreadPoolExecutor(max_workers=2) as e:
 for f in as_completed([e.submit(run,row) for row in cases]):print(*f.result(),flush=True)
