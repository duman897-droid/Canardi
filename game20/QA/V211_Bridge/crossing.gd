extends SceneTree
var w
var view:SubViewport
var checks:int=0
var bad:int=0
var path=[]
func _initialize():call_deferred("run")
func check(message,ok):
 checks+=1
 if not ok:bad+=1
 print("PASS " if ok else "FAIL ",message)
func touch(id,point,down):
 var e=InputEventScreenTouch.new()
 e.index=id
 e.position=point
 e.pressed=down
 w._input(e)
func drag(id,point):
 var e=InputEventScreenDrag.new()
 e.index=id
 e.position=point
 w._input(e)
func save_frame(name):
 # Only disable the fixture invulnerability blink for the matched screenshot; restore it.
 var saved_inv=w.inv
 w.inv=0.0
 w.display()
 w.inv=saved_inv
 var dir=OS.get_environment("FILM")
 if dir!="":
  var error=w.frame.save_png(dir+"/"+name+".png")
  check("capture "+name,error==OK)
func crossing(i:int,dy:float,direction:int,capture:bool):
 var b:Vector2=w.bridges[i]
 var y=b.y+dy
 var center=w.river_x(y)
 var from=Vector2(center-130*direction,y)
 var to=Vector2(center+130*direction,y)
 w.position_test(from)
 w.menu=""
 w.s.q=5
 w.hp=w.cap()
 w.inv=20.0
 w.target=Vector2.ZERO
 w.stick=-1
 w.stick_pos=Vector2.ZERO
 w.swing=0
 w.evade=0
 w.dash=0
 w.hitstop=0
 w.sprint=false
 w.step_time=0.0
 w.t=4.0
 w.clock=310.0 # normal day phase; the regular cart is away from the bridge.
 w.light_time()
 w.facing=Vector2(direction,0)
 w.routines()
 w.display()
 check("approach "+str(i)+" "+str(dy),w.valid(from) and w.valid(to))
 var invalid=Vector2(w.river_x(b.y+40),b.y+40)
 check("outside bridge corridor blocks water "+str(i),not w.valid(invalid))
 var joy=w.joy_screen()
 touch(31,joy,true)
 drag(31,joy+Vector2(65*direction,0))
 check("touch joystick direction "+str(i),signf(w.stick_pos.x)==direction and absf(w.stick_pos.y)<0.001)
 var progress=0
 var inside=0
 var samples=[]
 var flags=[false,false,false]
 var cue=[-87.0,-27.0,39.0]
 var tick=0
 while (w.player.x-to.x)*direction <0 and tick<180:
  var old=w.player
  w.t+=1.0/60
  w.routines()
  w.game(1.0/60,w.stick_pos,false)
  tick+=1
  if old.distance_to(w.player)>0.001:progress+=1
  if w.water(w.player):inside+=1
  samples.append([w.player.x,w.player.y,w.valid(w.player),w.water(w.player)])
  if capture:
   for j in cue.size():
    if not flags[j] and (w.player.x-(b.x+cue[j]))*direction>=0:
     flags[j]=true
     save_frame("bridge_%d_%d"%[i,j])
 touch(31,joy,false)
 check("real input traverses water "+str(i)+" "+str(dy),progress>50 and inside>40 and (w.player.x-to.x)*direction>=0)
 check("feet follow bridge corridor "+str(i),absf(w.player.y-y)<0.001 and not w.water(w.player))
 var all_valid=true
 for row in samples:
  if not row[2]:all_valid=false
 check("every movement tick valid "+str(i),all_valid)
 if capture:check("three real capture points",not flags.has(false))
 path.append([i,dy,direction,samples])
 print("CROSS ",i," y=",dy," direction=",direction," ticks=",tick," river_ticks=",inside," end=",w.player)
func run():
 view=SubViewport.new()
 view.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 view.world_2d=World2D.new()
 root.add_child(view)
 w=load("res://World.tscn").instantiate()
 w.set_script(load("res://QA/V20_Aspect/safe_fixture.gd"))
 view.add_child(w)
 w.offline=true
 w.menu=""
 w.s.intro_done=true
 w.s.tips=false
 w.s.q=5
 w.s.rescued=true
 w.role=2
 w.s.role=2
 w.s.discipline=2
 w.s.deep=[0,0,0]
 w.s.paths=[14]
 w.s.loadout=[2,2,2]
 w.s.trained=[0,1,2]
 w.s.training_stage=3
 w.s.mastery=[0,0,0,0,0,0,1,1,1]
 w.s.xp=w.threshold(9)
 w.s.onboarding=4
 w.hp=w.cap()
 w.clock=303.0
 w.light_time()
 if OS.get_environment("CANDIDATE")=="yes":
  var rail=w.tex("rail").get_image()
  var deck=w.baked("house3",w.tex("house3"),268,120).get_image()
  check("foreground native-pixel dimensions match deck",rail.get_size()==Vector2i(134,60) and rail.get_size()==deck.get_size())
  var a=rail.get_data()
  var b=deck.get_data()
  var visible=0
  var pixel_reuse=true
  for i in range(0,a.size(),4):
   if a[i+3]>0:
    visible+=1
    if a.decode_u32(i)!=b.decode_u32(i):pixel_reuse=false
  check("foreground exact deck pixel subset",pixel_reuse and visible>300 and visible<2400)
  for x in [16,22,49,79,109,118]:
   check("no deck redraw at walkable gap "+str(x),deck.get_pixel(x,31).a>0.9 and rail.get_pixel(x,31).a<0.01)
  print("VISIBLE_FOREGROUND ",visible," / ",rail.get_width()*rail.get_height())
 else:
  print("LEGACY_RAIL ",w.tex("rail").get_size())
 for i in w.bridges.size():
  crossing(i,0,1,false)
  crossing(i,12,-1,false)
 # The central village bridge is CROSSINGS idx3. Actual player traverses at the
 # forward half of legal deck; three matched camera frames, not teleported poses.
 crossing(3,12,1,true)
 print("PHYSICAL_PATH_SHA ",str(path).sha256_text()," trace=",path.size())
 print("BRIDGE211_RESULT ",checks-bad,"/",checks)
 view.free()
 quit(1 if bad else 0)
