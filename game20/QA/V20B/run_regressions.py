from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import os,subprocess,time
root=Path(__file__).resolve().parent
game=root/'game20'
qa=game/'QA/V20B/regression'
qa.mkdir(parents=True,exist_ok=True)
cases=['test','storytest','progressiontest','pathtest','roadtest','realmtest','survey','travel','uitest','origin-test','oath-test']
def run(case):
    d=root/'regression'/case
    for k in ['config','data','cache']:(d/k).mkdir(parents=True,exist_ok=True)
    env=dict(os.environ,XDG_CONFIG_HOME=str(d/'config'),XDG_DATA_HOME=str(d/'data'),XDG_CACHE_HOME=str(d/'cache'))
    (d/'film').mkdir(exist_ok=True)
    env['FILM']=str(d/'film')
    t=time.monotonic()
    with (qa/(case+'.log')).open('w') as f:
        try: p=subprocess.run(['godot','--headless','--path',str(game),'--','--'+case,'--grid-check'],env=env,stdout=f,stderr=subprocess.STDOUT,timeout=300)
        except subprocess.TimeoutExpired:return (case,'TIMEOUT',0,round(time.monotonic()-t,1))
    content=(qa/(case+'.log')).read_text(errors='replace')
    return case,p.returncode,content.count('SCRIPT ERROR'),round(time.monotonic()-t,1)
with ThreadPoolExecutor(max_workers=2) as e:
    out=list(e.map(run,cases))
    for row in out:print(*row)
    (qa/'SUMMARY.txt').write_text('\n'.join(' '.join(map(str,r)) for r in out)+'\n')
    if any(r[1]!=0 or r[2]!=0 for r in out):raise SystemExit(1)
