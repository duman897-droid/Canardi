extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://World.tscn").instantiate();root.add_child(w);w.set_process(false);w.offline=true
 w.menu="";w.s.q=5;w.s.tips=false;w.s.intro_done=true
 var count=0;var bad=0;var id_list=[];var home={}
 for y in range(-15,16):
  for x in range(-19,27):
   var c=Vector2i(x,y);var data=w.sector(c)
   for d in data[3]:
    if d.k!="den":continue
    count+=1;id_list.append([d.uid,d.id]);home[d.uid]=[d.p.x,d.p.y]
    for box in data[1]:
     if box.has_point(d.p):bad+=1;print("DEN_BAD ",d.uid,d.p)
 print("DEN_REGRESSION generated=",count," invalid=",bad," id hash=",str(id_list).sha256_text())
 var out=OS.get_environment("DENS")
 if out!="":FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(home))
 # Exact prior invalid UID, now through actual ordinary explore.
 var c=Vector2i(-19,2);w.player=Vector2(-11033,1754);w.update_cells()
 w.explore(1.0/60.0)
 var found=false
 for e in w.wild:
  if e.get("roam","")=="pack(-19, 2).0.1":
   found=true
   if not w.valid(e.p):bad+=1
   print("DEN_ACTUAL ",e.roam," ",e.p," valid=",w.valid(e.p))
 print("DEN_RESULT invalid=",bad," actual_found=",found)
 w.free();quit(1 if bad or not found else 0)
