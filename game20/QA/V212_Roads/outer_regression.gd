extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://World.tscn").instantiate();root.add_child(w);w.set_process(false);w.offline=true
 w.menu="";w.s.q=5;w.s.tips=false;w.s.intro_done=true
 var tested=0;var bad=0
 for x in range(4,11):
  for y in range(0,4):
   for side in [-1,1]:
    var p=Vector2((x+int(side==1))*600-side*8,y*600+300)
    w.player=p;w.update_cells()
    if not w.valid(p):continue
    for key in w.cells:
     if absi(key.x-w.center.x)!=2:continue
     for wall in w.cells[key][1]:
      if wall.get_center().distance_to(p)>700:continue
      var from=Vector2(wall.position.x-10,wall.get_center().y)
      if not w.valid(from):continue
      var e={"p":from,"id":20}
      w.move_field(e,Vector2(wall.size.x+20,0))
      tested+=1
      if w.valid(wall.get_center()) or e.p.x>wall.end.x:
       bad+=1
 print("OUTER_POSITIVE cases=",tested," fails=",bad)
 w.free();quit(1 if bad>0 or tested<60 else 0)
