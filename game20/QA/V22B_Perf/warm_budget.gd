extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://QA/V22B_Perf/budget_world.gd").new()
 var camera=Camera2D.new();camera.name="Camera2D";w.add_child(camera)
 root.add_child(w);w.set_process(false);w.offline=true
 w.menu="";w.s.q=5;w.s.intro_done=true;w.s.tips=false;w.s.onboarding=4
 w.s.towns=[0,1,2,3,4,5,6];w.s.visited=[0,1,2,3,4,5,6]
 var trials=0
 var complete=0
 for y in range(-8,8):
  for x in range(-8,16):
   if trials>=32:break
   var dir=Vector2.RIGHT if posmod(x+y,2)==0 else Vector2.DOWN
   var cross=Vector2(x*600,y*600)+(Vector2(0,330) if dir==Vector2.RIGHT else Vector2(330,0))
   var p=cross-dir*175.0
   w.player=p;w.update_cells()
   var clear=true
   for i in 43:
    if not w.valid(p+dir*i*5):clear=false;break
   if not clear:continue
   trials+=1
   w.wild.clear();w.foes.clear();w.shots.clear();w.bolts.clear();w.hitstop=0;w.dash=0;w.swing=0;w.inv=9999;w.menu="";w.target=Vector2.ZERO;w.sprint=true
   for i in 60:
    var prev=w.center
    w.t+=1.0/60.0
    w.game(1.0/60.0,dir,false)
    if w.center!=prev:complete+=1;break
 var times=w.warm_times
 times.sort()
 print("BUDGET trials=",trials," complete=",complete," samples=",times.size()," median=",times[times.size()/2]," p95=",times[int(times.size()*.95)]," p99=",times[int(times.size()*.99)]," max=",times.back()," over2ms=",times.filter(func(v):return v>2000).size())
 w.free();quit()
