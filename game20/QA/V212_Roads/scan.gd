extends SceneTree
var w
func _initialize():call_deferred("run")
func run():
 var vp=SubViewport.new()
 vp.size=Vector2i(1440,648);vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w)
 w.set_process(false);w.offline=true;w.menu=""
 w.s.intro_done=true;w.s.q=5;w.s.tips=false;w.role=0;w.s.role=0
 w.s.citadel=true;w.s.cleared=Array(range(21));w.s.marks=Array(range(6))
 var input=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("ROAD_INPUT")))
 var file=FileAccess.open(OS.get_environment("ROAD_OUT"),FileAccess.WRITE)
 var count=0;var blocked=0;var road=0;var blocked_sk=0;var wet=0;var blocks={}
 for group in input:
  var cell=Vector2i(int(group[0]),int(group[1]))
  w.player=Vector2(cell)*600+Vector2(300,300);w.update_cells()
  for item in group[2]:
   var x=int(item[0]);var y=int(item[1]);var sk=int(item[2])
   var p=Vector2(x*16-12000+8,y*16-9600+8)
   count+=1;road+=sk
   var ok=w.valid(p)
   if not ok:
    blocked+=1;blocked_sk+=sk
    var water=w.water(p)
    if water:wet+=1
    file.store_line("%d,%d,%d,%d,%d"%[x,y,sk,int(water),w.biome(p)])
  if int(count)%15000<group[2].size():print("SCAN_PROGRESS ",count, " / 72776")
 file.close()
 print("ROAD_SCAN total=",count," invalid=",blocked," water=",wet," solid=",blocked-wet," centerline=",road," invalid_centerline=",blocked_sk)
 # Confirm key named points are directly reachable or near a walkable approach.
 for i in 7:
  for j in 3:
   var p=w.LANDMARKS[i][j]
   w.player=p;w.update_cells()
   print("LANDMARK ",i,"/",j," ",p," valid=",w.valid(p))
 for i in 29:
  var p=w.stop_p(i)
  w.player=p;w.update_cells()
  print("STOP ",i," ",p," valid=",w.valid(p))
 vp.free()
 quit(0)
