from pathlib import Path
import os,subprocess
from concurrent.futures import ThreadPoolExecutor
root=Path(__file__).resolve().parent;game=root/'game20';proof=root/'proof'
cases=[
 ('c_world16','V20C_World/world_capture.gd',{'WIDE':'no'}),
 ('c_world20','V20C_World/world_capture.gd',{'WIDE':'yes'}),
 ('c_char16','V20C_Characters/probe.gd',{'WIDE':'no'}),
 ('c_char20','V20C_Characters/probe.gd',{'WIDE':'yes'}),
 ('c_vault16','V20C_Vault/vault_c_fixed_probe.gd',{'WIDE':'0'}),
 ('c_vault20','V20C_Vault/vault_c_fixed_probe.gd',{'WIDE':'1'}),
 ('c_world_contract','V20C_World/world_contract.gd',{}),
 ('c_vault_collision','V20C_Vault/vault_c_collision.gd',{}),
 ('c_controls16','V20C_Controls/controls_probe.gd',{'WIDE':'no'}),
 ('c_controls20','V20C_Controls/controls_probe.gd',{'WIDE':'yes'}),
 ('c_vault_traverse','V18/vault_traverse.gd',{}),
 ('a_aspect20','V20_Aspect/aspect_probe.gd',{'WIDE':'yes'}),
 ('a_collision','V20_Collision/collision_probe.gd',{'EXPECT_FIX':'yes'}),
 ('b_weapon20','V20_B_Combat/weapon_probe.gd',{'WIDE':'yes'}),
 ('b_audio20','V20B_Audio/audio_probe.gd',{'WIDE':'yes'}),
]
def run(case):
 name,script,extra=case;d=proof/name
 for x in ['data','config','cache','frames']:(d/x).mkdir(parents=True,exist_ok=True)
 env=dict(os.environ,XDG_DATA_HOME=str(d/'data'),XDG_CONFIG_HOME=str(d/'config'),XDG_CACHE_HOME=str(d/'cache'),FILM=str(d/'frames'),OUT=str(d/'frames'),**extra)
 with (d/'test.log').open('w') as f:
  try:p=subprocess.run(['godot','--headless','--path',str(game),'--script',str(game/'QA'/script),'--','--grid-check'],env=env,stdout=f,stderr=subprocess.STDOUT,timeout=120)
  except subprocess.TimeoutExpired:return name,'TIMEOUT'
 out=(d/'test.log').read_text(errors='replace')
 return name,p.returncode,out.count('SCRIPT ERROR'),out.count('ERROR:')
with ThreadPoolExecutor(max_workers=2) as e:
 for result in e.map(run,cases):print(*result,flush=True)
