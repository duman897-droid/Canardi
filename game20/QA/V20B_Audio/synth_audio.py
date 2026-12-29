"""Original Çanardı game audio. No samples, third-party melodies or assets.
Requires numpy and ffmpeg only for regenerating; runtime uses included files.
All envelopes/music notes in this file are original authored for this project.
"""
from pathlib import Path
import numpy as np
import wave, subprocess, tempfile, json, hashlib
SR=22050
root=Path(__file__).resolve().parents[2]/"audio"
root.mkdir(exist_ok=True)
rng=np.random.default_rng(38553)
manifest={}
def norm(x,peak):
    return (x*peak/max(np.max(np.abs(x)),1e-8)).astype(np.float32)
def write(name,x,peak,stream=False):
    x=norm(x,peak)
    if x.ndim==1: x=x[:,None]
    pcm=np.rint(x*32767).astype("<i2")
    target=root/(name+(".ogg" if stream else ".wav"))
    def wav(path):
        with wave.open(str(path),"wb") as w:
            w.setnchannels(x.shape[1]);w.setsampwidth(2);w.setframerate(SR);w.writeframes(pcm.tobytes())
    if stream:
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/"temp.wav";wav(p)
            subprocess.run(["ffmpeg","-hide_banner","-loglevel","error","-y","-i",str(p),"-c:a","libvorbis","-q:a","4",str(target)],check=True)
    else:wav(target)
    manifest[target.name]={"seconds":round(len(x)/SR,3),"channels":x.shape[1],"source_peak":round(float(np.max(np.abs(x))),4),"bytes":target.stat().st_size,"sha256":hashlib.sha256(target.read_bytes()).hexdigest()}
def tspan(sec):return np.arange(int(sec*SR))/SR
def env(t,attack=0.014,decay=8.0):
    # Sub-2 ms starts can click on tiny mobile speaker, use non-zero ramp.
    return np.minimum(t/max(attack,0.001),1)*np.exp(-decay*t)*np.clip((t[-1]-t)/0.025,0,1)
def noise(sec,lo=90,hi=3500):
    n=int(sec*SR);f=np.fft.rfftfreq(n,1/SR)
    a=np.fft.rfft(rng.normal(0,1,n))
    gain=(1-np.exp(-(f/lo)**4))*np.exp(-(f/hi)**4)
    return norm(np.fft.irfft(a*gain,n),1)
def swept(t,fa,fb):
    return np.sin(2*np.pi*(fa*t+(fb-fa)*t*t/(2*max(t[-1],1e-5))))
def tone(t,h):return np.sin(2*np.pi*h*t)
def cue(name,dur,mix,peak=.47):
    t=tspan(dur);write(name,mix(t),peak)
def midi(n):return 440*2**((n-69)/12)
def stereo(x,pan=0):
    return x[:,None]*np.array([1-pan,1+pan])[None,:]*0.8
def add(x,sec,y,pan=0):
    if y.ndim==1:y=stereo(y,pan)
    idx=(np.arange(len(y))+int(sec*SR))%len(x)
    np.add.at(x,idx,y)
def pluck(note,dur,kind="lute"):
    t=tspan(dur);f=midi(note)
    if kind=="bell":
        wave_=tone(t,f)+.46*tone(t,2.01*f)+.13*tone(t,3.02*f)
        return wave_*env(t,.008,2.9)
    if kind=="bow":
        vib=.006*np.sin(2*np.pi*4.8*t)
        osc=np.sin(2*np.pi*f*t+vib)+.23*np.sin(4*np.pi*f*t+vib)+.1*np.sin(6*np.pi*f*t)
        return osc*np.sin(np.pi*np.clip(t/max(t[-1],.001),0,1))**1.5
    return (tone(t,f)+.42*tone(t,2*f)+.17*tone(t,3*f)+.09*tone(t,4*f))*env(t,.014,2.6)
def music(name,chords,melody,beat,kind,boss=False):
    bars=len(chords);length=bars*4*beat;N=round(length*SR); x=np.zeros((N,2),np.float64)
    for i,(chord,notes) in enumerate(zip(chords,melody)):
        start=i*4*beat
        # Airy bowed roots and thirds. Every envelope ends cleanly, loops seamless.
        for j,n in enumerate([chord[0]-12,chord[1],chord[2]]):
            add(x,start-.6*beat,pluck(n,5.4*beat,"bow")*(.26 if j==0 else .125),(-.25 if j==1 else .18))
        seq=[chord[0],chord[2],chord[1],chord[2]+12] if not boss else [chord[0]-12,chord[0],chord[1],chord[0]]
        for j,n in enumerate(seq):
            add(x,start+j*beat,pluck(n,(2.5 if not boss else 1.1)*beat,kind)*(.21 if not boss else .26),-.18+.12*j)
        for j,entry in enumerate(notes):
            if entry is not None:
                note,d=entry
                add(x,start+j*beat,pluck(note,d*beat,"bell" if kind=="lute" else kind)*(.36 if not boss else .32),.24)
        if boss:
            for j in (0,2,3):
                t=tspan(.34);d=(swept(t,64,30)+.28*noise(.34,30,440))*env(t,.008,13)
                add(x,start+j*beat,d*.36,0)
    # Soft tail taps form a small coherent chamber reverb without clipping.
    x+=.12*np.roll(x,int(.19*SR),axis=0)+.06*np.roll(x,int(.37*SR),axis=0)
    write(name,x,.235,True)
music("music_town",[(50,53,57),(46,50,53),(48,52,55),(45,48,55),(50,53,57),(53,57,60),(48,52,55),(45,48,55),(50,53,57),(46,50,53),(48,53,55),(50,55,57)],
      [[(69,1.5),None,(65,1.4),(64,1)],[(62,2),None,(65,1.5),None],[(67,1.5),None,(64,1.5),(60,1)],[(64,2),None,(62,2),None],[(65,1),(69,1),None,(72,1.2)],[(74,2),None,(72,1.4),(69,1)],[(67,1),(65,2),None,(64,1)],[(62,3),None,None,None],[(69,2),None,(65,1),(64,1)],[(62,2),None,(65,2),None],[(67,1),(65,1),(64,1),(60,1)],[(62,3.5),None,None,None]],.84,"lute")
music("music_wild",[(45,48,52),(43,47,50),(41,45,48),(40,43,47),(45,48,52),(48,52,55),(41,45,48),(45,50,52)],
      [[(64,3),None,None,(60,1.5)],[(59,2),None,(62,1.5),None],[(60,2),None,None,(57,1)],[(55,3),None,None,None],[(57,1.5),None,(64,2),None],[(67,3),None,None,(64,1.5)],[(60,3),None,None,(57,1.5)],[(57,4),None,None,None]],1.15,"bow")
music("music_boss",[(38,41,45),(39,42,46),(36,39,43),(38,41,45),(41,44,48),(39,42,46),(37,40,44),(38,43,45)],
      [[(62,1),(65,1),(61,1),(57,1)],[(58,2),None,(65,1),(64,1)],[(60,1.5),(63,1),None,(55,1)],[(57,2),None,(62,1),(60,1)],[(68,1),(65,1),(61,1),(57,1)],[(65,2),None,(58,1),(60,1)],[(61,1),(64,1),(60,1),(56,1)],[(62,3),None,None,None]],.54,"lute",True)
# Cyclic environmental beds. Distinct low-frequency wind, leaf/water/ash hiss;
# authored chirps and distant ring/drops varied in time; no recording samples.
for b,name in enumerate(["valley","grove","snow","marsh","amber","sand","ash","vault"]):
    sec=18;tt=tspan(sec);N=len(tt); x=np.zeros((N,2)); modulation=.68+.19*np.sin(2*np.pi*3*tt/sec)+.13*np.sin(2*np.pi*7*tt/sec+.8*b)
    lo=[90,100,50,120,85,180,50,45][b];hi=[820,1350,600,1100,950,2600,1050,350][b]
    for pan in (-.26,.26):
        bed=noise(sec,lo,hi)*modulation
        shimmer=noise(sec,hi*.7,hi*2.15)*(.12+.13*np.sin(2*np.pi*5*tt/sec+b)**2)
        add(x,0,(bed*.62+shimmer*.22),pan)
    if b in (0,1,4):
        for k in range({0:9,1:12,4:6}[b]):
            d=.17+.11*rng.random(); t=tspan(d); andf=[1800,2360,2870][k%3]
            chir=swept(t,andf,andf*(1.28-.08*(k%3)))*env(t,.025,7)*(.26+.1*int(b==1))
            add(x,(k*sec/(9 if b==0 else 12)+.45)%sec,chir,(-.5 if k%2 else .5))
    elif b==3:
        for k in range(11):
            d=.38; t=tspan(d)
            add(x,(k*1.43+.4)%sec,(swept(t,1900,350)*.35+noise(d,200,1600)*.2)*env(t,.012,15),(-.3 if k%2 else .5))
    elif b==6:
        for k in range(19):
            d=.1; t=tspan(d);add(x,(k*1.14+.2)%sec,noise(d,300,3400)*env(t,.004,20)*.18,(-.3 if k%2 else .41))
    elif b==7:
        for k in range(5):
            d=.85; t=tspan(d);drop=(swept(t,1300,290)+.12*tone(t,143))*env(t,.008,5)
            add(x,(k*3.2+.3)%sec,drop*.24,(-.43 if k%2 else .41))
    write("amb_"+name,x,.12,True)
# Game cues: movement, attack, contact, damage, death, reward and interface.
cue("sword",.26,lambda t:(noise(.26,600,6000)*.74+swept(t,760,180)*.29)*env(t,.027,11))
cue("bow",.23,lambda t:(swept(t,870,215)*.66+noise(.23,450,3400)*.34)*env(t,.004,18))
cue("frost",.38,lambda t:(swept(t,380,1050)*.36+tone(t,1430)*.16+noise(.38,650,5600)*.34)*env(t,.024,8))
cue("skill",.46,lambda t:(swept(t,240,720)*.42+tone(t,96)*.24+noise(.46,250,4500)*.33)*env(t,.043,6))
cue("impact",.25,lambda t:(swept(t,145,45)*.65+noise(.25,90,1350)*.54+tone(t,1820)*.10)*env(t,.005,15))
cue("heavy",.46,lambda t:(swept(t,100,32)*.75+noise(.46,75,2100)*.38+tone(t,380)*.13)*env(t,.007,9))
cue("damage",.35,lambda t:(swept(t,190,74)*.53+noise(.35,140,2100)*.50)*env(t,.009,11))
cue("death",.82,lambda t:(swept(t,120,35)*.48+swept(t,460,80)*.18+noise(.82,45,1250)*.46)*env(t,.018,5))
cue("fallen",.38,lambda t:(swept(t,90,43)*.64+noise(.38,55,940)*.44)*env(t,.006,12))
cue("loot",.55,lambda t:(tone(t,880)+.7*tone(t,1319)+.4*tone(t,1760))*env(t,.008,5))
cue("heal",.54,lambda t:(swept(t,390,740)*.55+tone(t,980)*.17+noise(.54,1000,3400)*.29)*env(t,.026,5.5))
cue("dash",.23,lambda t:(noise(.23,200,2500)*.83+swept(t,180,53)*.3)*env(t,.017,15))
cue("ui",.12,lambda t:(tone(t,780)+.38*tone(t,1560))*env(t,.005,28),.28)
cue("confirm",.23,lambda t:(tone(t,523)+.6*tone(t,784)+.2*tone(t,1046))*env(t,.01,13),.31)
for name,lo,hi,thump in [("grass",240,1450,90),("snow",300,5500,120),("sand",550,2500,110),("stone",95,2200,150),("marsh",110,820,84)]:
    for v in range(2):
        sec=.15+.018*v
        cue("step_"+name+str(v),sec,lambda t,sec=sec,lo=lo,hi=hi,thump=thump,v=v:(noise(sec,lo,hi)*.67+swept(t,thump+15*v,45)*.29)*env(t,.005,19),.21)
(root/"PROVENANCE.json").write_text(json.dumps({"creator":"Çırak, Çanardı B; original synthesis only","sample_rate":SR,"reuse":"project-owned generated audio; no external samples","manifest":manifest},indent=2),encoding="utf-8")
print("AUDIO_GENERATED",len(manifest),"bytes",sum(x["bytes"] for x in manifest.values()))
