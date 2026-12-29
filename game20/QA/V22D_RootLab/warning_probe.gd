extends SceneTree
var w
var checks=0
var failures=0
var candidate=false
var records=[]
func _initialize():call_deferred("run")
func check(name,ok):
 checks+=1
 if not ok:failures+=1
 print("PASS " if ok else "FAIL ",name)
func capture(name):
 w.display()
 var film=OS.get_environment("FILM")
 if film!="":check("actual frame "+name,w.frame.save_png(film+"/"+name+".png")==OK)
func fan_fixture(e,rage):
 var c=w.room_center
 e.p=c+Vector2(200,26);e.warn=0.;e.wait=0.;e.turn=1;e.fire=false;e.stun=0.
 e.hp=roundi(e.max*0.4) if rage else e.max
 w.player=c+Vector2(250,26);w.camera.position=c
 w.hp=w.cap();w.inv=999.;w.hitstop=0.;w.shots.clear();w.menu=""
 check("valid source & target near pillar",w.valid(e.p) and w.valid(w.player))
 w.fight(1.0/60)
 check("actual natural fan windup",e.fire and is_equal_approx(e.warn,0.84) and e.root_shot_count==(8 if rage else 5))
 var heading=e.p.direction_to(e.aim);var source=e.p
 var clipped=[]
 var angles=[]
 var count=int(e.root_shot_count)
 for i in count:
  var v=heading.rotated(w.root_fan_angle(i,count))
  var expected=576.0*minf(w.projectile_barrier(source,source+v*576.0),1.0)
  clipped.append(expected)
  if candidate:
   var actual=w.root_warning_range(e,v)
   check("warning range matches actual collision "+str(i),is_equal_approx(expected,actual))
   check("warning stops before cover or expiry "+str(i),actual<=576)
 check("at least one lane physically clipped by pillar",clipped.min()<150)
 w.inv=0.
 capture("rage_warning" if rage else "normal_warning")
 w.reduced_fx=true;capture("rage_reduced" if rage else "normal_reduced");w.reduced_fx=false
 w.inv=999.
 # Unlike a synthetic visual-only preview, release the actual existing attack.
 var remaining=e.warn
 # Direct fight takes release tick once, ensuring count and actual velocity observable
 # before adjacent wall/player have time to intercept all projectiles.
 e.warn=0.001
 w.fight(0.002)
 check("actual emitted projectile count",w.shots.size()==count)
 for i in w.shots.size():
  var shot=w.shots[i]
  check("actual shot speed/angle retained "+str(i),absf(shot[1].length()-240)<0.001 and absf(heading.angle_to(shot[1])-w.root_fan_angle(i,count))<0.0001)
  angles.append(heading.angle_to(shot[1]))
 capture("rage_release" if rage else "normal_release")
 records.append([count,remaining,clipped,angles])
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="1" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false);w.offline=true
 candidate=w.has_method("root_warning_range")
 w.menu="";w.s.intro_done=true;w.s.tips=false;w.s.q=5;w.s.rescued=true
 w.role=0;w.s.role=0;w.s.discipline=0;w.s.deep=[0,0,0];w.s.paths=[0];w.s.loadout=[0,0,0];w.s.trained=[0,1,2];w.s.training_stage=3;w.s.mastery=[0,0,0,0,0,0,0,0,0];w.s.blade=2;w.s.pot=5;w.s.xp=w.threshold(14);w.s.equipped=[null,null,null];w.s.difficulty=0;w.s.shrines=[];w.s.vaults=[];w.hp=w.cap();w.roll.seed=851
 w.position_test(w.LANDMARKS[1][0]);w.foes.clear();w.wild.clear();w.enter_room(1);w.room_stage=2;w.room_wave=2;w.room_delay=0;w.t=3.5;w.inv=0;w.facing=Vector2.UP;w.room_step(2)
 w.life=0;w.note_left=0;w.rank_notice_left=0;w.hp=w.cap()
 var e=w.wild[0]
 check("actual existing elite root keeper",w.root_keeper(e))
 fan_fixture(e,false);fan_fixture(e,true)
 print("ROOT_WARNING_CONTRACT ",JSON.stringify(records))
 print("ROOT_WARNING_RESULT candidate=",candidate," tests=",checks," failures=",failures)
 w.queue_free();await process_frame;quit(int(failures>0))
