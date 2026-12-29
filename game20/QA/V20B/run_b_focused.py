from pathlib import Path
import os,subprocess
from concurrent.futures import ThreadPoolExecutor
root=Path(__file__).resolve().parent; game=root/'game20'; proof=root/'proof'
cases=[
 ('economy16','V20B_Economy/economy_probe.gd',{'WIDE':'no'}),
 ('economy20','V20B_Economy/economy_probe.gd',{'WIDE':'yes'}),
 ('weapon16','V20_B_Combat/weapon_probe.gd',{'WIDE':'no'}),
 ('weapon20','V20_B_Combat/weapon_probe.gd',{'WIDE':'yes'}),
 ('phase16','V20_B_Combat/phase_probe.gd',{'WIDE':'no'}),
 ('audio16','V20B_Audio/audio_probe.gd',{'WIDE':'no'}),
 ('audio20','V20B_Audio/audio_probe.gd',{'WIDE':'yes'}),
 ('tutorial_merged','V20B_Tutorial/tutorial_probe.gd',{}),
 ('a_collision','V20_Collision/collision_probe.gd',{'EXPECT_FIX':'yes'}),
 ('a_20','V20_Aspect/aspect_probe.gd',{'WIDE':'yes'}),
]
def run(case):
 name,script,extra=case;d=proof/name
 for x in ['data','config','cache','frames']:(d/x).mkdir(parents=True,exist_ok=True)
 env=dict(os.environ,XDG_DATA_HOME=str(d/'data'),XDG_CONFIG_HOME=str(d/'config'),XDG_CACHE_HOME=str(d/'cache'),FILM=str(d/'frames'),OUT=str(d/'frames'),**extra)
 with (d/'test.log').open('w') as f:
  try:
   p=subprocess.run(['godot','--headless','--path',str(game),'--script',str(game/'QA'/script),'--','--grid-check'],env=env,stdout=f,stderr=subprocess.STDOUT,timeout=100)
  except subprocess.TimeoutExpired:return (name,'TIMEOUT')
 out=(d/'test.log').read_text(errors='replace')
 return (name,p.returncode,out.count('SCRIPT ERROR'),out.count('ERROR:'))
with ThreadPoolExecutor(max_workers=2) as e:
 for result in e.map(run,cases):
  print(*result,flush=True)
