extends SceneTree
func _initialize():call_deferred("run")
func check_cells(w):
 if w.cells.size()!=15:return false
 for key in w.cells:
  if var_to_bytes(w.cells[key])!=var_to_bytes(w.sector(key)):return false
 return w.pending_cells.is_empty() and w.pending_step.is_empty()
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 var w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false);w.offline=true
 w.menu="";w.s.q=5;w.s.intro_done=true;w.s.tips=false
 var checks=0;var bad=0;var dashed=0
 for loc in [Vector2(1080,900),Vector2(4080,900),Vector2(-3120,1500),Vector2(6480,3300)]:
  w.player=loc;w.update_cells()
  var core=var_to_bytes([w.cells,w.props,w.walls,w.ground_things,w.active])
  var rays=[];var valid=[]
  for i in 60:
   var p=loc+Vector2(i*17-500,i*13-400)
   valid.append(w.valid(p))
   rays.append(w.projectile_barrier(p,p+Vector2(60,17)))
  w.prewarm_boundary(Vector2.RIGHT)
  checks+=1
  if core!=var_to_bytes([w.cells,w.props,w.walls,w.ground_things,w.active]):bad+=1
  for i in 60:
   var p=loc+Vector2(i*17-500,i*13-400)
   checks+=2
   if valid[i]!=w.valid(p):bad+=1
   if rays[i]!=w.projectile_barrier(p,p+Vector2(60,17)):bad+=1
  # Reversal clears only speculative work; teleport invokes the sync fallback.
  w.prewarm_boundary(Vector2.LEFT)
  w.player+=Vector2(1270,-640);w.update_cells()
  checks+=1;if not check_cells(w):bad+=1
 # Actual dash movement from inside a cell corner, then activate both new borders.
 for y in range(-8,8):
  for x in range(-10,12):
   if dashed>=8:break
   var initial=Vector2(x*600-8,y*600-8)
   w.player=initial;w.update_cells()
   var clear=true
   for i in 7:
    if not w.valid(initial+Vector2(i*4,i*4)):clear=false
   if not clear:continue
   w.wild.clear();w.foes.clear();w.hitstop=0;w.menu="";w.dash=.18;w.facing=Vector2(1,1).normalized();w.swing=0;w.inv=999;w.target=Vector2.ZERO
   var center=w.center
   for i in range(6):
    w.game(1.0/60.0,Vector2(1,1),false)
    if w.center!=center:
     dashed+=1;checks+=1
     if not check_cells(w):bad+=1
     break
 # All named positions and stop points generate identical sectors, and known
 # route centers remain walkable. Some landmark exact centers intentionally blocked.
 var landmark_valid=[];var stop_valid=[]
 for group in w.LANDMARKS:
  for p in group:
   w.player=p;w.update_cells();landmark_valid.append(w.valid(p));checks+=1
   if not check_cells(w):bad+=1
 for i in 29:
  var p=w.stop_p(i);w.player=p;w.update_cells();stop_valid.append(w.valid(p));checks+=1
  if not check_cells(w) or not w.valid(p):bad+=1
 print("FALLBACK viewport=",vp.size," checks=",checks," dash=",dashed," bad=",bad," landmarks=",landmark_valid," stops=",stop_valid)
 vp.free();quit(1 if bad or dashed<8 else 0)
