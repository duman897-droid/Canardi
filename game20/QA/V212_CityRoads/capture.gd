extends SceneTree
var w
func _initialize():call_deferred("run")
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")!="0" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w)
 w.set_process(false);w.offline=true;w.menu="";w.s.intro_done=true;w.s.q=5;w.s.rescued=true;w.s.tips=false;w.s.citadel=true;w.s.cleared=Array(range(21));w.s.marks=Array(range(6))
 w.role=0;w.s.role=0;w.s.equipped=[null,null,null];w.s.xp=w.threshold(9);w.hp=w.cap()
 var locations=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("CAP_INPUT")))
 for x in locations:
  var p=Vector2(float(x[1]),float(x[2]))
  w.position_test(p);w.camera.position=p-Vector2(0,18)
  w.t=4.0;w.clock=303.0;w.light_time();w.life=0;w.note_left=0;w.rank_notice_left=0;w.inv=0;w.pose=0;w.swing=0;w.moving=false
  w.display()
  assert(w.frame.save_png(OS.get_environment("FILM")+"/"+x[0]+".png")==OK)
  print("CAPTURE ",x[0]," ",p," valid=",w.valid(p)," biome=",w.biome(p))
 vp.free();quit(0)
