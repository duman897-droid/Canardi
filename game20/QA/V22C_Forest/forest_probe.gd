extends SceneTree
var w
var view:SubViewport
var candidate=false
var checks=0
var failures=0
var film=""
func _initialize():call_deferred("run")
func check(name,ok):
 checks+=1
 if not ok:failures+=1
 print("PASS " if ok else "FAIL ",name)
func cap(name):
 w.display()
 check("actual frame "+name,w.frame.save_png(film+"/"+name+".png")==OK)
func fixture(p):
 w.position_test(p)
 w.camera.position=p-Vector2(0,18)
 w.t=4.0;w.clock=303.0;w.light_time();w.menu=""
 w.wild.clear();w.foes.clear();w.swing=0;w.dash=0;w.inv=999.;w.target=Vector2.ZERO;w.held=-1
func touch(id,p,down):
 var e=InputEventScreenTouch.new();e.index=id;e.position=p;e.pressed=down;w._input(e)
func drag(id,p):
 var e=InputEventScreenDrag.new();e.index=id;e.position=p;w._input(e)
func tick(v,dt):
 w.t+=dt
 w.routines()
 w.game(dt,v,false)
func ordinary_move(target:Vector2,capture_steps=false,prefix=""):
 var joy=w.joy_screen()
 touch(7,joy,true)
 var step=0
 var legal=true
 var initial=w.player
 while w.player.distance_to(target)>2.1 and step<420:
  var direction=w.player.direction_to(target)
  drag(7,joy+direction*62)
  var dt=minf(1.0/60.0,w.player.distance_to(target)/188.0)
  tick(w.stick_pos,dt)
  if not w.valid(w.player):legal=false
  step+=1
  if capture_steps and step%6==0:cap(prefix+"_%03d"%step)
 touch(7,joy,false)
 check("ordinary movement to "+str(target),legal and w.player.distance_to(target)<2.2)
 print("MOVE ",initial," -> ",w.player," ticks=",step," valid=",legal)
 return step
func record_map():
 var records={}
 for y in range(0,4):
  for x in range(4,10):
   var c=Vector2i(x,y)
   var rec=w.sector(c)
   records[str(c)]={"items":JSON.stringify(rec[0]),"walls":JSON.stringify(rec[1]),"floor":JSON.stringify(rec[2]),"drops":JSON.stringify(rec[3])}
 var f=FileAccess.open(film+"/sectors.json",FileAccess.WRITE);f.store_string(JSON.stringify(records));f.close()
func run():
 film=OS.get_environment("FILM")
 view=SubViewport.new();view.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);view.world_2d=World2D.new();root.add_child(view)
 w=load("res://World.tscn").instantiate();view.add_child(w);w.set_process(false);w.offline=true
 candidate=w.has_method("forest_exemplar_area")
 w.menu="";w.s.intro_done=true;w.s.q=5;w.s.rescued=true;w.s.tips=false;w.s.cleared=Array(range(21));w.s.marks=Array(range(6));w.s.vaults=Array(range(7));w.s.xp=w.threshold(5);w.hp=w.cap();w.role=0;w.s.role=0;w.s.discipline=0;w.s.deep=[0,0,0];w.s.paths=[0];w.s.loadout=[0,0,0];w.s.trained=[0,1,2];w.s.training_stage=3;w.s.mastery=[0,0,0,0,0,0,0,0,0];w.s.equipped=[null,null,null];w.sprint=false
 for p in [Vector2(3820,1100),Vector2(4250,1050)]:
  fixture(p);check("valid view center",w.valid(p))
  w.inv=0;cap("day_"+str(int(p.x)))
  w.clock=630.0;w.light_time();cap("night_"+str(int(p.x)))
  w.clock=303.0;w.light_time()
  var foe=p+Vector2(48,18)
  if w.valid(foe):
   w.spawn(8,foe.x,foe.y,100);w.foes.back().stun=60.
   cap("combat_"+str(int(p.x)))
 # Scope and collision snapshot includes external neighbouring sectors.
 record_map()
 fixture(Vector2(3820,1100))
 var plant=Vector2.ZERO
 var kind=""
 if OS.get_environment("PLANT")!="":
  var parts=OS.get_environment("PLANT").split(",");plant=Vector2(float(parts[0]),float(parts[1]));kind=parts[2]
 elif candidate:
  for a in w.props:
   if not a.k.begins_with("forest") or a.k=="forestFungi" or a.p.distance_to(w.player)>240 or a.p.distance_to(w.player)<40:continue
   var clear=true
   for dx in range(-48,31,2):
    if not w.valid(a.p+Vector2(dx,0)):clear=false;break
   if not clear:continue
   plant=a.p;kind=a.k;break
  print("PLANT ",plant.x,",",plant.y,",",kind)
 if plant!=Vector2.ZERO:
  fixture(plant-Vector2(48,0));w.inv=0
  cap("plant_far")
  if candidate:
   var phases={}
   for i in 20:
    w.t=4.0+i*0.1
    phases[w.forest_plant_pose(kind,plant)]=true
   check("wind actually changes native frame",phases.size()>=2 and phases.has(1))
  w.t=4.;w.inv=999
  ordinary_move(plant-Vector2(12,0),true,"approach")
  if candidate:check("near player bends away",w.forest_plant_pose(kind,plant)==4)
  w.inv=0;cap("plant_near");w.inv=999
  ordinary_move(plant+Vector2(26,0),true,"crossing")
  if candidate:check("crossing switches bend side",w.forest_plant_pose(kind,plant)==3)
  w.inv=0;cap("plant_cross");w.inv=999
  ordinary_move(plant+Vector2(48,0))
  if candidate:check("depart restores ambient sway",w.forest_plant_pose(kind,plant)<3)
  w.inv=0;cap("plant_exit")
 # Existing road traversal with actual touch-stick directions (no map/route editing).
 var route=[Vector2(3500,904),Vector2(3620,920),Vector2(3720,936),Vector2(3820,968),Vector2(3920,1000),Vector2(4020,1032),Vector2(4120,1080),Vector2(4220,1144),Vector2(4320,1176),Vector2(4420,1176),Vector2(4520,1176)]
 fixture(route[0]);w.inv=999
 var steps=0
 var begin=Time.get_ticks_usec()
 for i in range(1,route.size()):steps+=ordinary_move(route[i])
 print("ROUTE_STEPS ",steps," runtime_us=",Time.get_ticks_usec()-begin," pos=",w.player)
 w.inv=0;cap("road_end")
 if candidate:
  var local=w.props.filter(func(a):return a.k.begins_with("forest"))
  check("forest foreground local only",local.all(func(a):return w.forest_exemplar_area(a.p) and w.lanes(a.p)>13))
  var ground=w.ground_things.filter(func(a):return a[1].begins_with("forest"))
  check("forest ground local only",ground.all(func(a):return w.forest_exemplar_area(a[0]) and w.lanes(a[0])>13))
 print("FOREST_RESULT candidate=",candidate," tests=",checks," failures=",failures)
 w.queue_free();await process_frame;quit(int(failures>0))
