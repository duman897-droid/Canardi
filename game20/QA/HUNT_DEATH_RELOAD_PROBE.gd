extends SceneTree

func _initialize():
 call_deferred("run")

func walk(w,destinations):
 for destination in destinations:
  for j in 700:
   if w.player.distance_to(destination)<9:break
   w.game(1.0/60,w.player.direction_to(destination),false)
  assert(w.player.distance_to(destination)<12,"Blocked route "+str(destination)+" player "+str(w.player))

func first_kill(w):
 var before=w.s.xp
 var tick=0
 for j in 3000:
  tick=j+1
  if w.s.xp>before:break
  var e=w.closest()
  if e==null:break
  var d=w.player.distance_to(e.p)
  w.t+=1.0/60
  w.routines()
  w.game(1.0/60,w.player.direction_to(e.p) if d>57 else Vector2.ZERO,true)
 return tick

func report(w,label):
 print(label," q=",w.s.q," foes=",w.foes.size()," slots=",w.foes.map(func(e):return e.get("hunt_slot",-1))," hunt_done=",w.s.hunt_done," xp=",w.s.xp," coin=",w.s.coin," ore=",w.s.ore," practice=",w.s.practice," pot=",w.s.pot," hp=",w.hp," x=",w.player.x)

func load_world():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 return w

func run():
 var w=load_world()
 assert(w.menu=="intro")
 w.press_test(0,Vector2(1034,34),true)
 w.press_test(0,Vector2(1034,34),false)
 assert(w.menu=="")
 walk(w,[Vector2(940,948),Vector2(940,830)])
 w.tap(w.BUTTONS[4],0)
 assert(w.menu=="mina")
 w.tap(Vector2(424,556),0)
 assert(w.s.q==1)
 w.tap(Vector2(59,55),0)
 w.buy_path(0)
 assert(w.s.paths==[0] and w.skill_ready(0))
 w.tap(Vector2(1064,62),0)
 walk(w,[Vector2(960,900),Vector2(2025,900),Vector2(2150,900)])
 report(w,"QUEST_ENTER")
 var ticks=first_kill(w)
 report(w,"FIRST_KILL_T"+str(ticks))
 assert(w.s.q==1 and w.foes.size()==3 and w.s.xp==25 and w.s.coin==8 and w.s.ore==1 and w.s.hunt_done==[0])
 var practice_after=w.s.practice.duplicate()
 assert(FileAccess.file_exists(w.SAVE))
 w.queue_free()
 await process_frame
 w=load_world()
 report(w,"RELAUNCH_BEFORE_DEATH")
 assert(w.s.q==1 and w.foes.size()==3 and w.s.xp==25 and w.s.coin==8 and w.s.ore==1 and w.s.hunt_done==[0] and w.s.practice==practice_after)
 assert(w.foes.all(func(e):return e.hunt_slot!=0))
 var died=false
 for i in 3600:
  w.t+=1.0/60
  w.routines()
  w.game(1.0/60,Vector2.ZERO,false)
  if w.player.x<1500:
   report(w,"DEATH_REAL_T"+str(i))
   died=true
   break
 assert(died,"Remaining quest enemies failed to kill idle player")
 assert(w.s.q==1 and w.foes.size()==3 and w.s.xp==25 and w.s.coin==8 and w.s.ore==1 and w.s.hunt_done==[0] and w.s.practice==practice_after)
 w.queue_free()
 await process_frame
 w=load_world()
 report(w,"RELAUNCH_AFTER_DEATH")
 assert(w.s.q==1 and w.foes.size()==3 and w.s.xp==25 and w.s.coin==8 and w.s.ore==1 and w.s.hunt_done==[0] and w.s.practice==practice_after)
 assert(w.foes.all(func(e):return e.hunt_slot!=0))
 walk(w,[Vector2(940,948),Vector2(960,900),Vector2(2025,900),Vector2(2150,900)])
 for j in 6500:
  if w.s.q==2:break
  if w.hp<55 and w.s.pot>0:w.action(3)
  var enemy=w.closest()
  if enemy==null:break
  var dir=w.player.direction_to(enemy.p) if w.player.distance_to(enemy.p)>57 else Vector2.ZERO
  w.t+=1.0/60
  w.routines()
  w.game(1.0/60,dir,true)
 report(w,"COMPLETE_AFTER_RELAUNCH")
 assert(w.s.q==2 and w.foes.is_empty() and w.s.xp==100 and w.s.coin==32 and w.s.ore==2 and w.s.hunt_done.size()==4)
 assert(w.s.hunt_done.has(0) and w.s.hunt_done.has(1) and w.s.hunt_done.has(2) and w.s.hunt_done.has(3))
 w.queue_free()
 await process_frame
 w=load_world()
 assert(w.s.q==2 and w.foes.is_empty() and w.s.xp==100 and w.s.coin==32 and w.s.ore==2)
 print("NATURAL_HUNT_ONCE_DEATH_AND_REAL_SAVE_RELAUNCH_OK")
 w.queue_free()
 await process_frame
 quit()
