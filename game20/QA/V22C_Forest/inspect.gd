extends SceneTree
var w
func _initialize():call_deferred("run")
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false);w.offline=true
 w.menu="";w.s.intro_done=true;w.s.q=5;w.s.rescued=true;w.s.tips=false;w.s.cleared=Array(range(21));w.s.marks=Array(range(6));w.s.vaults=Array(range(7));w.s.xp=w.threshold(5);w.hp=w.cap();w.role=0;w.s.role=0;w.s.discipline=0;w.s.deep=[0,0,0];w.s.paths=[0];w.s.loadout=[0,0,0];w.s.trained=[0,1,2];w.s.training_stage=3;w.s.mastery=[0,0,0,0,0,0,0,0,0];w.s.equipped=[null,null,null]
 for p in [Vector2(2500,900),Vector2(2950,900),Vector2(3250,1000),Vector2(3820,1100),Vector2(4250,1050)]:
  w.position_test(p)
  w.menu="";w.wild.clear();w.foes.clear();w.camera.position=p-Vector2(0,18);w.clock=303.;w.t=4.;w.light_time();w.display()
  var root_path=OS.get_environment("FILM")
  w.frame.save_png(root_path+"/preview_"+str(int(p.x))+".png")
  print("VIEW ",p," valid=",w.valid(p)," lane=",w.lanes(p)," biome=",w.biome(p)," props=",w.props.filter(func(a):return a.p.distance_to(p)<500).size()," ground=",w.ground_things.filter(func(a):return a[0].distance_to(p)<500).size())
 var inventory=[]
 for a in w.props:
  if Rect2(3060,460,1820,1190).has_point(a.p):inventory.append({"p":[a.p.x,a.p.y],"h":a.h,"k":a.k})
 var file=FileAccess.open(OS.get_environment("FILM")+"/forest_props.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(inventory));file.close()
 w.queue_free();await process_frame;quit(0)
