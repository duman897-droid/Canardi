extends SceneTree
var w
var vp:SubViewport
var dir:String
var checks=0
var failures=0
func _initialize():call_deferred("run")
func check(v,label):
 checks+=1
 if not v:failures+=1
 print(("PASS " if v else "FAIL ")+label)
func setup():
 w=load("res://World.tscn").instantiate()
 vp.add_child(w);w.set_process(false);w.offline=true
 w.menu="";w.s.intro_done=true;w.s.q=5;w.s.rescued=true;w.s.tips=false;w.s.cleared=Array(range(21));w.s.marks=Array(range(6));w.s.vaults=Array(range(7));w.s.xp=w.threshold(5);w.hp=w.cap();w.role=0;w.s.role=0;w.s.discipline=0;w.s.deep=[0,0,0];w.s.paths=[0];w.s.loadout=[0,0,0];w.s.trained=[0,1,2];w.s.training_stage=3;w.s.mastery=[0,0,0,0,0,0,0,0,0];w.s.equipped=[null,null,null];w.sprint=false
 w.roll.seed=851
func reset_fixture(p:Vector2):
 w.position_test(p)
 w.camera.position=p-Vector2(0,18)
 w.menu="";w.t=4.;w.clock=303.;w.light_time()
 w.foes.clear();w.wild.clear();w.shots.clear();w.bolts.clear();w.delayed.clear();w.effects.clear()
 w.inv=0.;w.swing=0.;w.pose=0.;w.dash=0.;w.combat_time=0.;w.held=-1;w.target=Vector2.ZERO;w.hp=w.cap();w.life=0
 w.routines()
func capture(name):
 var begin=Time.get_ticks_usec()
 w.display()
 var cost=Time.get_ticks_usec()-begin
 check(w.frame.save_png(dir+"/"+name+".png")==OK,"capture "+name)
 print("CAP ",name," p=",w.player," camera=",w.camera.position," hour=",w.hour," grid=",w.grid_draws," draw_us=",cost)
func run():
 dir=OS.get_environment("OUT")
 vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 vp.world_2d=World2D.new();root.add_child(vp)
 setup()
 for row in [["square",Vector2(1104,920)],["inn",Vector2(800,1216)],["bridge",Vector2(1780,900)],["forest",Vector2(3820,1100)],["forest2",Vector2(4250,1050)]]:
  reset_fixture(row[1]);check(w.valid(w.player),"valid "+row[0]);capture(row[0]+"_day")
  if row[0] in ["square","forest","bridge"]:
   w.clock=630.;w.light_time();capture(row[0]+"_night")
  if row[0]=="forest":
   w.clock=303.;w.light_time()
   var foe=w.player+Vector2(48,18)
   if w.valid(foe):
    w.spawn(8,foe.x,foe.y,100);w.foes.back().stun=60.
   w.combat_time=3.;w.hp=w.cap()-15
   capture("forest_combat")
 # Six city environments OUTSIDE pilot: exact same deterministic fixture.
 for i in 7:
  reset_fixture(w.CITIES[i])
  capture("scope_city_"+str(i))
 # Actual rendered three-room fixtures: data same in OFF+ON, not a playthrough.
 # Completed fixtures must temporarily omit this vault for normal enter_room to accept it.
 w.s.vaults.erase(1)
 for stage in 3:
  if w.vault>=0:w.leave_room()
  reset_fixture(w.LANDMARKS[1][0])
  w.enter_room(1)
  check(w.vault==1,"Kök Labirenti actual entry "+str(stage))
  if w.vault!=1:break
  w.room_stage=stage;w.room_wave=stage;w.room_delay=0;w.t=3.5;w.inv=0;w.facing=Vector2.UP
  w.room_step(2);w.life=0;w.note_left=0;w.rank_notice_left=0
  capture("root_room_"+str(stage))
 if w.vault>=0:w.leave_room()
 print("CAPTURE_RESULT checks=",checks," failures=",failures)
 w.game_audio.shutdown()
 await process_frame;await process_frame
 vp.queue_free();await process_frame;await process_frame;quit(int(failures>0))
