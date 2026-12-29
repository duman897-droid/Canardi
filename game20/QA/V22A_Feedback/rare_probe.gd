extends SceneTree
var w
var failures=0
var checks=0
func _initialize():call_deferred("run")
func check(name,result):
 checks+=1
 if not result:failures+=1
 print("PASS " if result else "FAIL ",name)
func cap(name):
 w.display()
 var path=OS.get_environment("FILM")
 if path!="":check("capture "+name,w.frame.save_png(path+"/"+name+".png")==OK)
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false);w.offline=true
 var candidate=w._combat.has_method("active_falls")
 w.menu="";w.s.intro_done=true;w.s.tips=false;w.s.q=5;w.s.rescued=true;w.s.xp=w.threshold(5)
 w.s.role=1;w.role=1;w.s.discipline=1;w.s.deep=[0,0,0];w.s.paths=[7];w.s.loadout=[1,1,1];w.s.trained=[3,4,5];w.s.training_stage=3
 w.s.mastery=[0,0,0,0,0,0,0,0,0];w.s.blade=0;w.s.equipped=[null,null,null];w.s.oaths=[0,0,0];w.s.trials=[-1,-1,-1]
 w.s.coin=0;w.s.marks=[];w.s.pot=3;w.foes.clear();w.wild.clear();w.hp=w.cap()
 w.position_test(w.PLACES[0]);w.camera.position=w.player-Vector2(0,18);w.t=4.;w.clock=303.;w.light_time()
 w.explore(0.0)
 var wardens=w.wild.filter(func(e):return e.get("warden",-1)==0)
 check("actual world warden spawn",wardens.size()==1)
 if wardens.is_empty():quit(1);return
 var e=wardens[0];e.hp=1;e.stun=10.0
 var xp=w.s.xp;var coin=w.s.coin;var pot=w.s.pot;var inventory=w.s.pack.size()
 w.damage(e,80,1,0,true,Vector2.RIGHT)
 check("warden immediately removed",e not in w.wild)
 check("warden reward exactly once",w.s.xp-xp==65 and w.s.coin-coin==35 and w.s.pot-pot==1 and w.s.pack.size()==inventory+1 and 0 in w.s.marks)
 cap("rare_contact")
 var state=[w.s.xp-xp,w.s.coin-coin,w.s.pot-pot,w.s.pack.size()-inventory,w.hitstop]
 if candidate:
  check("rare visible fall",w._combat.fallen.size()==1 and w._combat.fallen[0].boss)
  var life=w._combat.fallen[0].life;w.menu="pause";w.game(0.4,Vector2.ZERO,false)
  check("pause freezes visual timer",w._combat.fallen[0].life==life)
  w.menu=""
 w.hitstop=0.0
 for i in 13:w._combat.game(1.0/60.0,Vector2.ZERO,false)
 cap("rare_collapse")
 for i in 14:w._combat.game(1.0/60.0,Vector2.ZERO,false)
 cap("rare_dissolve")
 w.explore(0.0)
 check("warden does not respawn",w.wild.filter(func(a):return a.get("warden",-1)==0).is_empty())
 check("no repeated reward",w.s.xp-xp==65 and w.s.coin-coin==35 and w.s.pot-pot==1)
 if candidate:
  for i in 35:
   w._combat.remember_fall(e)
   w._combat.record_number(e.p,str(i),0.55,60,Vector2.RIGHT,"hit")
   w._combat.impact_feedback(e,1,false,false,Vector2.RIGHT)
  check("fall pool bounded",w._combat.fallen.size()==12)
  check("floating numbers bounded",w.effects.size()==24)
  check("contact effects capped",w.particles.filter(func(a):return a.size()>5).size()<=20)
  w.home();check("home clears fall pool",w._combat.fallen.is_empty())
 print("RARE_CONTRACT ",JSON.stringify(state))
 print("RARE_RESULT candidate=",candidate," checks=",checks," failures=",failures)
 w.queue_free();await process_frame;quit(int(failures>0))
