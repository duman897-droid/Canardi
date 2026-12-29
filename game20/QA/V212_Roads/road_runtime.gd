extends SceneTree
var w
var vp:SubViewport
var bad=0
func _initialize():call_deferred("run")
func check(label,ok):
 if not ok:bad+=1
 print("PASS " if ok else "FAIL ",label)
func run():
 vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false);w.offline=true
 w.menu="";w.s.intro_done=true;w.s.q=5;w.s.rescued=true;w.s.tips=false;w.s.citadel=true;w.s.cleared=Array(range(21));w.s.marks=Array(range(6))
 w.role=0;w.s.role=0;w.s.discipline=0;w.s.paths=[];w.s.deep=[0,0,0];w.s.loadout=[0,0,0];w.s.trained=[0,1,2];w.s.training_stage=3;w.s.mastery=[0,0,0,0,0,0,0,0,0];w.s.equipped=[null,null,null];w.s.xp=w.threshold(9);w.hp=w.cap();w.sprint=false
 var records=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("PATH_INPUT")))
 for r in records:
  var path=r.path
  var start=Vector2(path[0][0],path[0][1])
  w.position_test(start)
  w.menu="";w.swing=0;w.pose=0;w.dash=0;w.inv=999;w.hitstop=0;w.sprint=false
  w.target=Vector2.ZERO;w.aim_id=-1;w.t=4;w.clock=303.0;w.light_time()
  var steps=0;var failed=false
  var core=0;var total=0
  for i in range(1,path.size()):
   var dest=Vector2(path[i][0],path[i][1])
   for j in 80:
    var gap=w.player.distance_to(dest)
    if gap<0.3:break
    var v=w.player.direction_to(dest)
    w.game(minf(gap,2.0)/188.0,v,false)
    steps+=1;total+=1
    if w.lanes(w.player)<=0:core+=1
    if not w.valid(w.player):failed=true
   if w.player.distance_to(dest)>0.8:
    failed=true
    break
  var finish=Vector2(path[-1][0],path[-1][1])
  var success=not failed and w.player.distance_to(finish)<1.0
  check("normal movement "+r.name,success)
  print("ROAD_TRAVEL ",r.name," core steps=",core,"/",total," final=",w.player," expected=",finish)
  if OS.get_environment("CANDIDATE")=="yes":
   check("painted road alignment "+r.name,core>=total*0.85)
  if r.name.begins_with("fish"):
   var d=w.player.distance_to(Vector2(r.hydro[0],r.hydro[1]))
   var near=w.near()
   check("fish actual interaction range "+r.name,d<98 and near!=null and near.k=="fish")
   print("FISH_RANGE ",d," near=",near)
  var cam=Vector2(r.p[0],r.p[1]) if r.has("p") else finish
  w.camera.position=cam-Vector2(0,18);w.t=4;w.clock=303.0;w.light_time();w.life=0;w.note_left=0;w.rank_notice_left=0;w.inv=0;w.pose=0;w.swing=0;w.moving=false
  w.display()
  var out=OS.get_environment("FILM")
  if out!="":check("actual frame "+r.name,w.frame.save_png(out+"/"+r.name+".png")==OK)
 print("ROAD_RUNTIME_RESULT failures=",bad)
 if w.game_audio!=null:w.game_audio.shutdown()
 vp.free();quit(1 if bad else 0)
