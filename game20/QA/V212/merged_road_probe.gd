extends SceneTree
var w
var bad=0
var checks=0
func _initialize():call_deferred("run")
func check(ok,name):
 checks+=1
 if not ok:bad+=1
 print("PASS " if ok else "FAIL ",name)
func touch(p,id,pressed):
 var e=InputEventScreenTouch.new();e.index=id;e.position=p;e.pressed=pressed;w._input(e)
func drag(p,id):
 var e=InputEventScreenDrag.new();e.index=id;e.position=p;w._input(e)
func run():
 var out=OS.get_environment("OUT")
 var vp=SubViewport.new()
 vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 vp.world_2d=World2D.new()
 root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false)
 w.offline=true
 w.choose_origin();w.finish_intro();w.menu="";w.s.q=5;w.s.rescued=true;w.s.tips=false
 w.s.citadel=true;w.s.cleared=Array(range(21));w.s.marks=Array(range(6))
 w.s.xp=w.threshold(9);w.hp=w.cap()
 var rows=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("ROUTES")))
 for r in rows:
  var points=r.path
  var start=Vector2(points[0][0],points[0][1])
  w.position_test(start)
  w.clear_controls()
  w.menu="";w.foes.clear();w.wild.clear();w.inv=999;w.swing=0;w.dash=0;w.hitstop=0;w.sprint=false
  w.t=4;w.clock=303;w.light_time()
  w.display()
  var joy=w.joy_screen()
  touch(joy,1,true)
  var n=0
  var invalid=0
  var core=0
  var misses=0
  for j in range(1,points.size()):
   var dest=Vector2(points[j][0],points[j][1])
   for k in 80:
    var gap=w.player.distance_to(dest)
    if gap<0.3:break
    drag(joy+w.player.direction_to(dest)*70*w.ui_scale,1)
    w.game(minf(gap,2.0)/188.0,w.stick_pos,false)
    n+=1
    if not w.valid(w.player):invalid+=1
    if w.lanes(w.player)<=0:core+=1
   if w.player.distance_to(dest)>0.8:
    misses+=1
    break
  touch(joy,1,false)
  var finish=Vector2(points[-1][0],points[-1][1])
  check(invalid==0 and misses==0 and w.player.distance_to(finish)<1.0,r.name+" real joystick route")
  check(core>=n*0.85,r.name+" paint core remains traversable")
  print("ROUTE ",r.name," valid=",n-invalid,"/",n," core=",core,"/",n," residual=",w.player.distance_to(finish))
  if r.name.begins_with("fish"):
   var near=w.near()
   check(near!=null and near.k=="fish",r.name+" actual fish within interaction range")
  if r.name in ["cut1","cut9","fish1","fish2"]:
   w.camera.position=w.player-Vector2(0,18)
   w.inv=0
   w.display()
   check(w.frame.save_png(out+"/"+r.name+".png")==OK,"actual "+r.name+" frame")
 print("SUMMARY ",checks-bad,"/",checks," failures=",bad)
 if w.game_audio!=null:w.game_audio.shutdown()
 vp.free()
 quit(1 if bad else 0)
