from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import os,subprocess,time,sys
root=Path(__file__).resolve().parent; game=root/'game20'; proof=root/'proof'/'merged'; proof.mkdir(parents=True,exist_ok=True)
core=['test','storytest','progressiontest','pathtest','roadtest','realmtest','survey','travel','uitest','origin-test','oath-test']
focus=[
 ('v21_world16','V20C_World/world_capture.gd',{'WIDE':'no'}),
 ('v21_world20','V20C_World/world_capture.gd',{'WIDE':'yes'}),
 ('v21_character16','V21_Characters/probe_v21.gd',{'WIDE':'no'}),
 ('v21_character20','V21_Characters/probe_v21.gd',{'WIDE':'yes'}),
 ('v21_contrast16','V21_Characters/contrast_contract_v21.gd',{'WIDE':'no'}),
 ('v21_contrast20','V21_Characters/contrast_contract_v21.gd',{'WIDE':'yes'}),
 ('v21_vault16','V20C_Vault/vault_c_fixed_probe.gd',{'WIDE':'0'}),
 ('v21_vault20','V20C_Vault/vault_c_fixed_probe.gd',{'WIDE':'1'}),
 ('v21_keeper16','V21_Vault/keeper_focus.gd',{'WIDE':'0'}),
 ('v21_keeper20','V21_Vault/keeper_focus.gd',{'WIDE':'1'}),
 ('v21_controls16','V21_Controls/probe.gd',{'WIDE':'no'}),
 ('v21_controls20','V21_Controls/probe.gd',{'WIDE':'yes'}),
 ('v21_world_contract','V21_World/contract.gd',{}),
 ('v21_vault_collision','V20C_Vault/vault_c_collision.gd',{}),
 ('v21_vault_traverse','V18/vault_traverse.gd',{}),
 ('a_aspect20','V20_Aspect/aspect_probe.gd',{'WIDE':'yes'}),
 ('a_collision','V20_Collision/collision_probe.gd',{'EXPECT_FIX':'yes'}),
 ('b_weapon20','V20_B_Combat/weapon_probe.gd',{'WIDE':'yes'}),
 ('b_audio20','V20B_Audio/audio_probe.gd',{'WIDE':'yes'}),
 ('b_economy20','V20B_Economy/economy_probe.gd',{'WIDE':'yes'}),
]
def run(c):
 name,script,extra=c;d=proof/name
 for x in ['data','config','cache','frames']:(d/x).mkdir(parents=True,exist_ok=True)
 env=dict(os.environ,XDG_DATA_HOME=str(d/'data'),XDG_CONFIG_HOME=str(d/'config'),XDG_CACHE_HOME=str(d/'cache'),FILM=str(d/'frames'),OUT=str(d/'frames'),**extra)
 args=['godot','--headless','--path',str(game)]
 if script:args+=['--script',str(game/'QA'/script),'--','--grid-check']
 else:args+=['--','--'+name,'--grid-check']
 t=time.monotonic()
 with (d/'test.log').open('w') as f:
  try:p=subprocess.run(args,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=240)
  except subprocess.TimeoutExpired:return name,'TIMEOUT',-1,-1,round(time.monotonic()-t,1)
 out=(d/'test.log').read_text(errors='replace')
 return name,p.returncode,out.count('SCRIPT ERROR'),out.count('ERROR:'),round(time.monotonic()-t,1)
cases=[(x,None,{}) for x in core] if sys.argv[1]=='core' else focus
with ThreadPoolExecutor(max_workers=2) as e:
 result=list(e.map(run,cases))
for r in result: print(*r,flush=True)
raise SystemExit(1 if any(r[1]!=0 or r[2]!=0 or r[3]!=0 for r in result) else 0)
