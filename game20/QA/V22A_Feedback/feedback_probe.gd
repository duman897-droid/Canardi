extends SceneTree
var w
var out=""
var candidate=false
var bad=0
var count=0
var records={}
func _initialize():call_deferred("run")
func check(message,ok):
 count+=1
 if not ok:bad+=1
 print("PASS " if ok else "FAIL ",message)
func capture(name):
 w.display()
 if out!="":check(name+" actual frame",w.frame.save_png(out+"/"+name+".png")==OK)
func tick(n=1):
 for i in n:
  if w.menu=="":w.t+=1.0/60;w.routines()
  w.game(1.0/60,Vector2.ZERO,false)
func touch(down):
 var e=InputEventScreenTouch.new()
 e.index=3;e.position=w.button_screen(0);e.pressed=down
 w._input(e)
func hit(expected=1):
 var old=w.strikes
 touch(true);tick();touch(false)
 var n=1
 while w.strikes<old+expected and n<65:tick();n+=1
 check("normal touch reaches expected contacts",w.strikes==old+expected)
 return w.hitstop
func fixture(role):
 w.menu="";w.s.intro_done=true;w.s.tips=false;w.s.q=5;w.s.rescued=true;w.s.xp=w.threshold(5)
 w.s.role=role;w.role=role;w.s.discipline=role;w.s.deep=[0,0,0]
 w.s.paths=[role*7];w.s.loadout=[role,role,role];w.s.trained=[role*3,role*3+1,role*3+2];w.s.training_stage=3
 w.s.mastery=[0,0,0,0,0,0,0,0,0];w.s.blade=0;w.s.equipped=[null,null,null];w.s.oaths=[0,0,0];w.s.trials=[-1,-1,-1]
 w.s.practice=[0,0,0];w.s.coin=0;w.s.marks=[];w.s.vaults=[];w.s.pot=3;w.s.hunt_done=[];w.s.field_notes={}
 w.hp=w.cap();w.hitstop=0;w.swing=0;w.chain=0;w.combo=0;w.held=-1;w.cooldown=0;w.dash=0;w.evade=0;w.pose=0;w.inv=0;w.combat_time=0
 w.particles.clear();w.effects.clear();w.bolts.clear();w.shots.clear();w.delayed.clear();w.wild.clear();w.foes.clear()
 if candidate:w._combat.clear_visual()
 w.facing=Vector2.RIGHT;w.t=4.0;w.clock=303.;w.life=0;w.note_left=0;w.rank_notice_left=0;w.reduced_fx=false
 var chosen=Vector2.ZERO
 for y in range(850,1100,30):
  for x in range(2060,2600,30):
   var p=Vector2(x,y)
   w.position_test(p)
   if not w.valid(p):continue
   var clear=true
   for offset in [Vector2(36,0),Vector2(160,0),Vector2(36,18),Vector2(36,-18),Vector2(180,60)]:
    if not w.valid(p+offset) or w.projectile_barrier(p,p+offset)<=1:clear=false
   if clear:chosen=p;break
  if chosen!=Vector2.ZERO:break
 check("legal field combat spot",chosen!=Vector2.ZERO)
 w.position_test(chosen);w.camera.position=chosen-Vector2(0,18);w.light_time();w.wild.clear();w.foes.clear()
func enemy(id,offset,hp):
 var p=w.player+offset
 w.spawn(id,p.x,p.y,hp)
 var e=w.foes.back()
 e.stun=60.;e.lv=5
 return e
func cleared():
 for i in 60:tick()
func assert_label_layout():
 if not candidate:return
 var labels=w._combat.combat_labels
 check("number visible",labels.size()>0)
 for i in labels.size():
  for j in range(i+1,labels.size()):check("number rectangles separated",not labels[i][3].intersects(labels[j][3]))
func run():
 out=OS.get_environment("FILM")
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false);w.offline=true
 candidate=w._combat.has_method("active_falls")
 for role in 3:
  fixture(role)
  var target=enemy(8,Vector2(36 if role==0 else 160,0),900)
  capture("class%d_before"%role)
  var stop=hit()
  var d=900-target.hp;records["class%d"%role]=[d,stop]
  check("normal damage positive",d>0)
  check("45 ms stop unchanged",is_equal_approx(stop,0.045))
  capture("class%d_contact"%role);assert_label_layout()
  if candidate:
   check("visual directional away",w._combat.hit_offset(target).x>0)
   check("no fall on live hit",w._combat.fallen.is_empty())
  tick(8);capture("class%d_recovery"%role)
  fixture(role)
  var misses=w.strikes;touch(true);tick();touch(false);cleared()
  check("no confirmed hit when no foe",w.strikes==misses)
  check("miss has no damage number",w.effects.is_empty())
  if candidate:check("miss has no collapse",w._combat.fallen.is_empty())
 fixture(0)
 var guard=enemy(12,Vector2(36,0),900);guard.warn=0.82;guard.radius=80;guard.aim=w.player;guard.stun=0
 w.damage(guard,100,0,0,true,Vector2.RIGHT);records["guard"]=[900-guard.hp,w.hitstop]
 capture("guard_contact");assert_label_layout()
 if candidate:check("guard feedback flagged",w.effects.back()[3].style=="guard" and guard.hit_guard)
 fixture(0)
 for off in [Vector2(36,-18),Vector2(36,0),Vector2(36,18)]:
  var item=enemy(8,off,900);w.damage(item,33,0,0,false,Vector2.RIGHT)
 capture("multi_hit");assert_label_layout()
 if candidate:check("all three readable numbers",w._combat.combat_labels.size()==3)
 fixture(0)
 var victim=enemy(8,Vector2(36,0),1)
 var dummy=enemy(8,Vector2(180,60),900)
 var xp=w.s.xp;var coin=w.s.coin
 var finish=hit();records["lethal"]=[w.s.xp-xp,w.s.coin-coin,finish]
 check("60 ms stop unchanged",is_equal_approx(finish,0.060))
 check("enemy immediately removed",victim not in w.foes)
 capture("death_contact")
 if candidate:check("one visual fall",w._combat.fallen.size()==1)
 tick(12);capture("death_collapse")
 tick(12);capture("death_dissolve")
 tick(25);check("no repeated payout",w.s.xp-xp==records.lethal[0] and w.s.coin-coin==records.lethal[1])
 if candidate:check("fall timed out",w._combat.fallen.is_empty())
 fixture(0)
 w.reduced_fx=true
 victim=enemy(8,Vector2(36,0),1);dummy=enemy(8,Vector2(180,60),900)
 hit();tick(16);capture("death_reduced")
 if candidate:check("reduced FX retains simple death",w._combat.fallen.size()==1)
 fixture(2)
 # Actual Kök Labirenti last room state with original root keeper spawn path.
 w.enter_room(1);w.room_stage=2;w.room_wave=2;w.room_delay=0;w.room_step(1.0)
 check("actual keeper spawned",w.wild.size()==1 and w.root_keeper(w.wild[0]))
 var boss=w.wild[0];boss.stun=60.;boss.hp=1
 xp=w.s.xp;coin=w.s.coin
 w.damage(boss,100,2,0,false,Vector2.UP)
 records["keeper"]=[w.s.xp-xp,w.s.coin-coin,w.hitstop,w.s.vaults.size()]
 check("boss cleared and rewarded",w.room_wave==3 and 1 in w.s.vaults)
 capture("keeper_contact");tick(12);capture("keeper_collapse");tick(14);capture("keeper_dissolve")
 if candidate:check("boss fall distinct size",w._combat.fallen.size()==1 and w._combat.fallen[0].h==82)
 tick(40);check("boss reward once",w.s.xp-xp==records.keeper[0] and w.s.coin-coin==records.keeper[1])
 if candidate:
  check("boss fall timed out",w._combat.fallen.is_empty())
  check("bounded image cache",w._combat.reaction_cache.size()<=64)
 w.leave_room()
 if candidate:check("room transition clears visuals",w._combat.fallen.is_empty())
 print("CONTRACT_RECORD ",JSON.stringify(records))
 print("FEEDBACK_RESULT candidate=",candidate," tests=",count," failures=",bad)
 w.queue_free();await process_frame
 quit(int(bad>0))
