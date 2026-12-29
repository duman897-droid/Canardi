extends "res://QA/V23_pilot_capture.gd"
func same_alpha(a:Image,b:Image)->bool:
 if a==null or b==null or a.get_size()!=b.get_size():return false
 var x=a.duplicate();var y=b.duplicate()
 x.convert(Image.FORMAT_RGBA8);y.convert(Image.FORMAT_RGBA8)
 var d=x.get_data();var e=y.get_data()
 for i in range(3,d.size(),4):
  if d[i]!=e[i]:return false
 return true
func rgb_delta(a:Image,b:Image)->int:
 var d=a.get_data();var e=b.get_data();var count=0
 if d.size()!=e.size():return -1
 for j in range(0,d.size(),4):
  if d[j+3]>0 and (d[j]!=e[j] or d[j+1]!=e[j+1] or d[j+2]!=e[j+2]):count+=1
 return count
func run():
 dir=OS.get_environment("OUT")
 vp=SubViewport.new();vp.size=Vector2i(1152,648) if OS.get_environment("WIDE")!="yes" else Vector2i(1440,648);vp.world_2d=World2D.new();root.add_child(vp);setup()
 reset_fixture(Vector2(1104,920))
 var initial=bool(w.art_manual_v26)
 for item in [["house0",204,202],["house1",212,206],["housePilot0",180,178],["housePilot2",190,190],["house3",268,120],["tree6",66,32],["roadMarket0",150,98],["roadMarket0fade",150,98]]:
  var k=item[0];var x=item[1];var y=item[2];var id=k+"_"+str(x)+"x"+str(y)
  w.art_manual_v26=false
  var baseline=w.baked(k,w.tex(k),x,y,true,w.solid_art(k)).get_image()
  w.art_manual_v26=initial
  var candidate=w.baked(k,w.tex(k),x,y,true,w.solid_art(k))
  if initial and k.begins_with("roadMarket"):candidate=w.v26_native_texture(id,candidate)
  var next=candidate.get_image()
  check(same_alpha(baseline,next),"exact native alpha "+k)
  var dif=rgb_delta(baseline,next)
  check(dif>0 if initial else dif==0,"selected intended native candidate "+k+" changed="+str(dif))
 check(w.v26_big_fountain(Vector2(1100,859))==initial,"new larger fountain only in local V26")
 check(not w.v26_big_fountain(Vector2(-3100,-400)),"remote fountain unchanged")
 if initial:
  var fountain=w.tex("v26_manual/tree5_144x152").get_image()
  var fade=w.tex("v26_manual/tree5fade_144x152").get_image()
  check(fountain.get_size()==Vector2i(72,76) and fade.get_size()==Vector2i(72,76),"native 72x76; 144x152 screen")
  var n=fountain.get_data();var f=fade.get_data();var coherent=n.size()==f.size()
  if coherent:
   for j in range(3,n.size(),4):
    if (n[j]>0)!=(f[j]>0) or (n[j]>0 and f[j]!=81):coherent=false;break
  check(coherent,"large fountain fade exact occupancy")
  var bottom=0
  for yy in range(72,76):
   for xx in 72:
    if fountain.get_pixel(xx,yy).a>0 and (xx<12 or xx>59):bottom+=1
  check(bottom==0,"bottom pedestal fits existing footprint")
  var bridge=w.baked("house3",w.tex("house3"),268,120,true).get_image()
  var rail=w.tex("railV23").get_image();var mask=w.tex("house3Rail").get_image().duplicate()
  mask.convert(Image.FORMAT_RGBA8);mask.resize(134,60,Image.INTERPOLATE_NEAREST)
  var d=bridge.get_data();var e=rail.get_data();var a=mask.get_data()
  var exact=true
  for j in range(0,d.size(),4):
   if e[j+3]!=(d[j+3] if a[j+3]>=102 else 0):exact=false;break
   if e[j+3]>0 and (d[j]!=e[j] or d[j+1]!=e[j+1] or d[j+2]!=e[j+2]):exact=false;break
  check(exact,"front rail derived from exact deck & original mask")
 for k in ["crown2","crownPilot2"]:
  var before=w.tex(k).get_image().duplicate();before.convert(Image.FORMAT_RGBA8)
  var chosen=w.v25_crown_key(k,Vector2(3820,1100))
  check(chosen==(k+"_v26" if initial else k),"pine candidate key "+k)
  check(w.v25_crown_key(k,Vector2(-7500,-5480))==k,"remote pine unchanged "+k)
  if initial:
   var after=w.tex(chosen).get_image().duplicate();after.convert(Image.FORMAT_RGBA8)
   check(same_alpha(before,after) and same_alpha(w.pilot_canopy_mask(k,before),w.pilot_canopy_mask(chosen,after)),"pine & canopy alpha "+k)
   for f in range(-4,5):check(w.cache.has(chosen+"_"+str(f)) and w.cache.has(chosen+"cover"+str(f)),"pine wind phase "+k+" "+str(f))
 for k in ["forestSedge","forestFern","forestRush"]:
  for pose in 5:
   var key=k+str(pose)
   check(same_alpha(w.tex(key).get_image(),w.tex(key+"_v26").get_image()),"plant exact alpha "+key)
 for k in [202,203,227]:
  check(w.pilot_terrain_key(k)==("landv26"+str(k) if initial else ("landv23" if k==202 else "landv24")+str(k)),"terrain tile "+str(k))
 for heading in 4:
  for phase in ["idle","walk1","walk2","slam","fan"]:
   var suffix=str(heading)+"_"+phase
   var base=w.baked("rootKeeper"+suffix,w.tex("rootKeeper"+suffix),112,82,true,false).get_image()
   var alt=w.tex("v26Keeper"+suffix).get_image()
   check(same_alpha(base,alt),"keeper exact native alpha "+suffix)
 w.s.vaults.erase(1);reset_fixture(w.LANDMARKS[1][0]);w.enter_room(1);w.room_stage=2;w.room_wave=2;w.room_delay=0;w.room_step(2);w.t=4.
 check(w.vault==1 and w.wild.size()>0,"actual keeper room entry")
 if w.wild.size()>0:
  var e=w.wild[0]
  var center=w.room_center
  e.p=center+Vector2(200,26);e.warn=0.;e.wait=0.;e.turn=1;e.fire=false;e.stun=0.
  w.player=center+Vector2(250,26);w.camera.position=center;w.hp=w.cap();w.inv=999.;w.hitstop=0.;w.shots.clear();w.menu=""
  w.game_audio.prefs["control_opacity"]=0
  var loc=w.button_screen(0);var size=w.button_size(0)
  check(not w.v26_warning_plates(),"before windup plates normal")
  w.fight(1.0/60)
  check(e.warn>0 and e.fire,"natural existing warning")
  check(w.v26_warning_plates()==initial,"auto plate dim only in V26")
  check(w.button_screen(0)==loc and w.button_size(0)==size,"touch position and size identical")
  w.game_audio.prefs["control_opacity"]=90
  check(not w.v26_warning_plates(),"explicit user opacity not overridden")
  w.game_audio.prefs["control_opacity"]=0
  check(w.enemy_visual(e).key.begins_with("v26Keeper" if initial else "rootKeeper"),"actual enemy pose key")
  e.warn=0.001;w.fight(0.002)
  check(not w.v26_warning_plates(),"release clears dim")
 print("V26_ART_CONTRACT ",checks-failures,"/",checks," failures=",failures)
 w.game_audio.shutdown();await process_frame;await process_frame;vp.queue_free();await process_frame;quit(int(failures>0))
