extends SceneTree
func _initialize():call_deferred("run")
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 var w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false);w.offline=true
 w.menu="";w.s.intro_done=true;w.s.q=5;w.s.rescued=true;w.s.tips=false;w.s.cleared=Array(range(21));w.s.marks=Array(range(6));w.s.vaults=Array(range(7));w.s.xp=w.threshold(5);w.hp=w.cap();w.role=0;w.s.role=0;w.s.discipline=0;w.s.deep=[0,0,0];w.s.paths=[0];w.s.loadout=[0,0,0];w.s.trained=[0,1,2];w.s.training_stage=3;w.s.mastery=[0,0,0,0,0,0,0,0,0];w.s.equipped=[null,null,null];w.sprint=false
 var route=[Vector2(3500,904),Vector2(3620,920),Vector2(3720,936),Vector2(3820,968),Vector2(3920,1000),Vector2(4020,1032),Vector2(4120,1080),Vector2(4220,1144),Vector2(4320,1176),Vector2(4420,1176),Vector2(4520,1176)]
 w.position_test(route[0]);w.camera.position=w.player-Vector2(0,18);w.t=4.;w.clock=303.;w.light_time();w.menu="";w.inv=999.
 var joy=w.joy_screen()
 var touch=InputEventScreenTouch.new();touch.index=7;touch.position=joy;touch.pressed=true;w._input(touch)
 var index=1
 var direction=1
 var reached=0
 var illegal=0
 var actual_distance=0.0
 var samples=[]
 var rendered=0
 var film=OS.get_environment("FILM")
 for i in 3600:
  var target=route[index]
  var step=w.player.direction_to(target)
  var drag=InputEventScreenDrag.new();drag.index=7;drag.position=joy+step*62
  w._input(drag)
  var before=w.player
  var start=Time.get_ticks_usec()
  w.t+=1.0/60.0;w.routines();w.game(1.0/60.0,w.stick_pos,false)
  samples.append(Time.get_ticks_usec()-start)
  actual_distance+=w.player.distance_to(before)
  if not w.valid(w.player):illegal+=1
  if w.player.distance_to(target)<3.4:
   reached+=1
   if index==route.size()-1:direction=-1
   elif index==0:direction=1
   index+=direction
  if i<480 and i%6==0 and film!="":
   # HUD/actors are the actual software-rendered game target every sampled tick.
   w.display()
   w.frame.save_png(film+"/frame_%04d.png"%rendered)
   rendered+=1
 samples.sort()
 print("TIMELINE seconds=60 ticks=3600 actual_distance=",actual_distance," checkpoints=",reached," invalid=",illegal," sim_p50_usec=",samples[1800]," sim_p95_usec=",samples[3420]," sim_max_usec=",samples[-1]," captures=",rendered," final=",w.player)
 touch.pressed=false;w._input(touch)
 w.queue_free();await process_frame;quit(int(illegal>0 or reached<20))
