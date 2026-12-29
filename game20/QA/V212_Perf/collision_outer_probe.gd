extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.set_process(false)
 w.menu=""
 w.s.q=5
 w.s.tips=false
 w.s.intro_done=true
 w.s.towns=[0,1,2,3,4,5,6]
 w.s.visited=[0,1,2,3,4,5,6]
 var candidates=[]
 for x in range(4,11):
  for y in range(0,4):
   for side in [-1,1]:
    var p=Vector2((x+int(side==1))*600-side*8,y*600+300)
    w.player=p
    w.update_cells()
    if not w.valid(p):continue
    for key in w.cells.keys():
     if absi(key.x-w.center.x)!=2:continue
     for wall in w.cells[key][1]:
      if wall.get_center().distance_to(p)>700:continue
      if not w.valid(wall.get_center()):continue
      var from=Vector2(wall.position.x-10,wall.get_center().y)
      if not w.valid(from):continue
      var e={"p":from,"id":20}
      w.move_field(e,Vector2(wall.size.x+20,0))
      var stop=w.projectile_barrier(from,e.p)
      if e.p.x>wall.end.x and stop<=1.0:
       candidates.append([p,key,wall,from,e.p,stop,wall.get_center().distance_to(p)])
 print("OUTER_ACTOR_COVER ",candidates.size()," deterministic real sector walls, no normal play claim")
 for i in mini(6,candidates.size()): print("OUTER_CASE ",candidates[i])
 if not candidates.is_empty():
  var a=candidates[0]
  w.player=a[0]
  w.update_cells()
  var real_den=0
  for d in w.active:
   if d.k=="den" and abs(Vector2i((d.p/600).floor()).x-w.center.x)==2 and d.p.distance_squared_to(w.player)<455000:real_den+=1
  print("FIRST_OUTER_ZONE spawnable_real_dens ",real_den)
 # Search active actual den in outer col and nearby ignored tree, not required for underlying function defect.
 var encounters=0
 for x in range(4,11):
  for y in range(0,4):
   var p=Vector2((x+1)*600-5,y*600+300)
   w.player=p
   w.update_cells()
   if not w.valid(p):continue
   for d in w.active:
    if d.k!="den" or d.p.distance_squared_to(p)>455000 or abs(Vector2i((d.p/600).floor()).x-w.center.x)!=2:continue
    for wall in w.cells[Vector2i((d.p/600).floor())][1]:
     if d.p.distance_to(wall.get_center())<120 and w.valid(wall.get_center()):
      encounters+=1
      if encounters<=3:print("REAL_DEN_IGNORED_WALL ",p," den ",d.p," wall ",wall)
 print("REPRO_NEAR_REAL_DEN ",encounters)
 w.queue_free()
 await process_frame
 quit()
