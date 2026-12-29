from pathlib import Path
import numpy as np, subprocess, json, math
root=Path(__file__).resolve().parents[2]/'audio'
manifest=json.loads((root/'PROVENANCE.json').read_text())['manifest']
result={}
for name,meta in sorted(manifest.items()):
 a=np.frombuffer(subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-i',str(root/name),'-f','f32le','-acodec','pcm_f32le','-'],check=True,stdout=subprocess.PIPE).stdout,np.float32).reshape(-1,meta['channels'])
 peak=float(np.max(np.abs(a))); rms=float(np.sqrt(np.mean(a*a)))
 # Ogg decoder can overshoot slightly; peak below .25/.14 loop limits.
 assert len(a)>0 and np.isfinite(a).all() and peak<.6
 if name.endswith('.ogg'):
  result[name]={'sec':round(len(a)/22050,3),'peak':round(peak,4),'rms_dbfs':round(20*math.log10(rms),2),'boundary_delta':round(float(np.max(np.abs(a[0]-a[-1]))),5)}
 else:result[name]={'sec':round(len(a)/22050,3),'peak':round(peak,4),'rms_dbfs':round(20*math.log10(rms),2)}
mx=[max(v['peak'] for k,v in result.items() if k.startswith(prefix)) for prefix in ['music_','amb_']]
sfx=max(v['peak'] for k,v in result.items() if k.endswith('.wav'))
bound=mx[0]+mx[1]+4*.24*sfx
assert bound<1, bound
print(json.dumps({'decoded':result,'max_music_peak':mx[0],'max_ambience_peak':mx[1],'max_sfx_peak':sfx,'worst_case_4_voices_plus_2_layers':round(bound,4),'margin_db':round(-20*math.log10(bound),2)},indent=2))
