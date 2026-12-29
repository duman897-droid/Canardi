extends SceneTree
func _initialize():call_deferred("run")
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 var w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false);w.offline=true;w.menu="";w.s.intro_done=true;w.s.q=2;w.s.round=1;w.s.rescued=false;w.s.tips=false;w.s.onboarding=4;w.s.coin=37;w.s.ore=2;w.s.leaf=3;w.s.pot=2;w.s.xp=w.threshold(4);w.hp=w.cap()-31;w.role=0;w.s.role=0
 w.position_test(Vector2(800,1216));w.foes.clear();w.wild.clear();w.shots.clear();w.bolts.clear();w.delayed.clear();w.clock=333;w.light_time();w.t=4;w.life=0;w.inv=0;w.moving=false;w.camera.position=w._inn.DOOR-Vector2(0,18)
 assert(w.near()!=null and w.near().k=="inn")
 w.frame.fill(Color(0,0,0,0));w.display()
 assert(w.frame.save_png(OS.get_environment("OUT"))==OK)
 print("INN_LABEL_SAFE ",w._inn.DOOR+Vector2(50,-270)," heroHP=",w.player-Vector2(22,69))
 if w.game_audio!=null:w.game_audio.shutdown()
 vp.free();quit()
