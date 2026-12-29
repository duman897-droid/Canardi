extends SceneTree
var w
var vp
var out:String
var expect:bool
var failures=0
var checks=0
var steps=0
var observed=[]
func _initialize():call_deferred("run")
func check(ok,name):
 checks+=1
 if not ok:failures+=1
 print(("PASS " if ok else "FAIL ")+name)
func setup(p):
 w.position_test(p)
 w.foes.clear();w.wild.clear();w.loot.clear();w.shots.clear()
 w.hp=w.cap();w.t=4.0;w.clock=303.0;w.light_time();w.life=0
 w.note_left=0;w.rank_notice_left=0;w.inv=0;w.pose=0;w.swing=0;w.dash=0
 w.facing=Vector2.RIGHT;w.moving=false;w.camera.position=w.player-Vector2(0,18)
func capture(name):
 w.drawn_height=0;w.drawn_pose="";w.frame.fill(Color(0,0,0,0))
 w.display()
 var h=w.c_hero_height()
 var rendered=w.drawn_height
 check(w.frame.save_png(out+"/"+name+".png")==OK,"capture "+name)
 check(rendered==h and w.drawn_pivot.distance_to(w.player)<0.01,"draw actual height "+name+" "+str(rendered))
 if expect:check(h==52,"52 body across "+name)
 observed.append(h)
 print("DRAW ",name," p=",w.player," key=",w.drawn_pose," body=",h," grid=",w.grid_draws)
func choose(start,dir,distance):
 for y in [0,-24,24,-48,48,-72,72,-96,96,-120,120]:
  for x in [0,-24,24,-48,48,-72,72,-96,96,-120,120]:
   var p=start+Vector2(x,y)
   w.position_test(p)
   var ok=true
   for step in range(0,distance+1,4):
    if not w.valid(p+dir*step):ok=false;break
   if ok:return p
 return Vector2.INF
func move_check(name,start,dir,dist):
 setup(start)
 var heights=[]
 var start_pos=w.player
 var good=true
 var travelled=0.0
 for i in 300:
  var old=w.player
  w.game(1.0/60.0,dir,false)
  travelled+=old.distance_to(w.player)
  steps+=1
  heights.append(w.c_hero_height())
  if not w.valid(w.player):good=false
  if (w.player-start_pos).dot(dir)>=dist-3:break
 check(good and (w.player-start_pos).dot(dir)>=dist-3,"normal movement "+name+" distance="+str(travelled))
 if expect:check(heights.all(func(v):return v==52),"no body pop "+name)
 print("MOVE ",name," start=",start_pos," end=",w.player," min=",heights.min()," max=",heights.max()," ticks=",heights.size())
func run():
 out=OS.get_environment("OUT")
 expect=OS.get_environment("EXPECT_FIX")=="yes"
 vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();w.set_script(load("res://QA/V22A_Scale/fixture.gd"));vp.add_child(w)
 w.set_process(false);w.offline=true;w.menu="";w.s.intro_done=true;w.s.q=5;w.s.rescued=true;w.s.tips=false;w.s.citadel=true;w.s.cleared=Array(range(21));w.s.marks=Array(range(6))
 w.role=0;w.s.role=0;w.s.equipped=[null,null,null];w.s.xp=w.threshold(9);w.hp=w.cap();w.sprint=false
 # Explicit old boundary crossings, plus village bridge baseline and seven city routes.
 for rec in [["south",Vector2(1110,1270),Vector2.DOWN,90],["north",Vector2(1040,480),Vector2.UP,90],["forest_east",Vector2(4920,900),Vector2.RIGHT,90],["bridge",Vector2(1620,900),Vector2.RIGHT,540]]:
  var p=choose(rec[1],rec[2],rec[3])
  check(p!=Vector2.INF,"clear route "+rec[0])
  if p==Vector2.INF:continue
  setup(p);capture(rec[0]);move_check(rec[0],p,rec[2],rec[3])
 for i in 7:
  var city=w.CITIES[i]
  var p=choose(city+Vector2(0,104),Vector2.RIGHT,72)
  check(p!=Vector2.INF,"city center route "+str(i))
  if p==Vector2.INF:continue
  setup(p);capture("city"+str(i));move_check("city"+str(i),p,Vector2.RIGHT,72)
 for i in 7:
  w.vault=-1;w.position_test(w.LANDMARKS[i][0]+Vector2(0,88))
  w.enter_room(i);w.foes.clear();w.wild.clear()
  w.camera.position=w.room_center;w.t=4.0;w.facing=Vector2.RIGHT;w.moving=false;w.swing=0;w.pose=0;w.dash=0
  capture("vault"+str(i))
  var p=w.player
  var h=[]
  for tick in 24:
   w.game(1.0/60,Vector2.UP,false);steps+=1;h.append(w.c_hero_height())
  check(w.player.distance_to(p)>10 and w.valid(w.player),"vault normal movement "+str(i))
  if expect:check(h.all(func(v):return v==52),"vault continuous body "+str(i))
  w.vault=-1
 check(observed.has(52),"approved height observed")
 if expect:check(observed.all(func(v):return v==52),"all regions share height") 
 else:check(observed.has(36),"legacy far region scale verified")
 if expect:
  check(w.c_actor_height({"k":"npc","p":Vector2.ZERO,"h":37})==48,"NPC 48")
  check(w.c_actor_height({"k":"citizen","p":Vector2.ZERO,"h":40})==52,"adult max 52")
  check(w.c_actor_height({"k":"child","p":Vector2.ZERO,"h":28})==34,"child deliberate 34")
  check(w.c_actor_height({"k":"enemy","p":Vector2.ZERO,"h":100,"id":12})==100,"boss original 100")
  check(w.c_actor_height({"k":"enemy","p":Vector2.ZERO,"h":29,"id":32})==36,"small enemy 36")
 print("V22A_SCALE_RESULT ",checks-failures,"/",checks," steps=",steps," heights=",observed," failures=",failures)
 if w.game_audio!=null:w.game_audio.shutdown()
 vp.free();await process_frame;quit(1 if failures else 0)
