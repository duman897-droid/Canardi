extends SceneTree
func _initialize():
 call_deferred("run")
func walk(w,points):
 for dest in points:
  for j in 700:
   if w.player.distance_to(dest)<9:break
   w.game(1.0/60,w.player.direction_to(dest),false)
  assert(w.player.distance_to(dest)<12,"Blocked "+str(dest)+" at "+str(w.player))
func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 assert(w.s.q==2 and w.s.hunt_done.size()==4 and w.s.round==1 and w.s.xp==100)
 w.tap(Vector2(59,55),0)
 w.tap(w.PATH_POS[0],0)
 w.tap(Vector2(907,410),0)
 assert(w.skill_ready(1))
 w.tap(Vector2(1064,62),0)
 walk(w,[Vector2(2350,900),Vector2(2025,900),Vector2(1321,900),Vector2(1321,845)])
 w.tap(w.BUTTONS[4],0)
 assert(w.menu=="smith")
 w.tap(Vector2(728,556),0)
 assert(w.s.q==3 and w.s.blade==2)
 walk(w,[Vector2(1321,900),Vector2(2025,900),Vector2(2350,900)])
 for j in 9500:
  if w.s.q==4:break
  if w.hp<55 and w.s.pot>0:w.action(3)
  var e=w.closest()
  if e==null:break
  var dir=w.player.direction_to(e.p) if w.player.distance_to(e.p)>60 else Vector2.ZERO
  if w.player.distance_to(e.p)<120 and w.vortex<=0:w.action(2)
  if e.warn>0 and e.aim.distance_to(w.player)<e.radius:w.action(1)
  w.game(1.0/60,dir,true)
 assert(w.s.q==4 and w.s.xp==220)
 w.tap(Vector2(424,556),0)
 walk(w,[Vector2(940,948),Vector2(940,830)])
 w.tap(w.BUTTONS[4],0)
 assert(w.menu=="mina")
 w.tap(Vector2(424,556),0)
 assert(w.s.q==5 and w.s.coin==162 and w.s.hunt_done.size()==4)
 w.tap(w.BUTTONS[4],0)
 assert(w.menu=="mina")
 w.tap(Vector2(424,556),0)
 assert(w.s.round==2 and w.s.q==1 and w.s.hunt_done.is_empty() and w.foes.size()==4 and w.s.xp==220 and w.s.coin==162)
 print("ACTUAL_NEW_ROUND_RESETS_HUNT_IDS_ONCE_OK")
 w.queue_free()
 await process_frame
 quit()
