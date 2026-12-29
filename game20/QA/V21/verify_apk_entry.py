from pathlib import Path
from zipfile import ZipFile
import subprocess,os,shutil
root=Path(__file__).resolve().parent
apk=root/'Canardi_V21_Android.apk'; exact=root/'apk_exact';exact.mkdir(exist_ok=True)
with ZipFile(apk) as z:
 for n in z.namelist():
  if not n.startswith('assets/') or n.endswith('/'):continue
  rel=Path(n).relative_to('assets')
  if '..' in rel.parts:raise ValueError(n)
  out=exact/rel;out.parent.mkdir(parents=True,exist_ok=True);out.write_bytes(z.read(n))
# Only text config required for Linux CLI startup. Actual compiled .gdc/.ctex and scene from archive.
shutil.copyfile(root/'game20/project.godot',exact/'project.godot')
d=root/'proof'/'exact_apk_entry'
for x in ['data','cache','config']:(d/x).mkdir(parents=True,exist_ok=True)
user=d/'data/godot/app_userdata/Çanardı - Kayıp Tını';user.mkdir(parents=True,exist_ok=True)
for n in ['canardi_20.save','canardi_20.save.bak','canardi_20.manual.bak','canardi_19.save','canardi_18.save']:
 (user/n).write_bytes(('bad-record-'+n+'\n').encode())
env=dict(os.environ,XDG_DATA_HOME=str(d/'data'),XDG_CACHE_HOME=str(d/'cache'),XDG_CONFIG_HOME=str(d/'config'))
for mode in ['reset','restart']:
 log=d/(mode+'.log')
 with log.open('w') as f:
  r=subprocess.run(['godot','--headless','--path',str(exact),'--script',str(root/'game20/QA/V21/apk_entry_probe.gd')],env=dict(env,MODE=mode),stdout=f,stderr=subprocess.STDOUT,timeout=100)
 out=log.read_text(errors='replace')
 print(mode,r.returncode,'script errors',out.count('SCRIPT ERROR'),'errors',out.count('ERROR:'))
 print('\n'.join(out.splitlines()[-5:]))
 if r.returncode or 'SCRIPT ERROR' in out or 'FAIL ' in out:raise SystemExit(1)
 archives=[p for p in user.iterdir() if p.is_dir() and p.name.startswith('canardi_recovery_')]
 assert len(archives)==1
 for n in ['canardi_20.save','canardi_20.save.bak','canardi_20.manual.bak','canardi_19.save','canardi_18.save']:
  assert (archives[0]/n).read_bytes()==('bad-record-'+n+'\n').encode()
 print('EXACT ARCHIVES 5/5 byte-identical')
