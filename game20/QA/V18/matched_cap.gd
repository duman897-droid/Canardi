extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.offline=true
 w.menu=""
 w.s.intro_done=true
 w.s.tips=false
 w.s.q=5
 w.s.rescued=true
 w.s.role=0
 w.s.discipline=0
 w.s.deep=[0,0,0]
 w.s.paths=[0]
 w.s.loadout=[0,0,0]
 w.s.trained=[0,1,2]
 w.s.mastery=[0,0,0,0,0,0,0,0,0]
 w.s.blade=2
 w.s.pot=5
 w.s.xp=w.threshold(14)
 w.s.equipped=[{"slot":0,"school":0,"lv":14,"power":16,"grade":1},{"slot":1,"school":0,"lv":14,"power":12,"grade":1},{"slot":2,"school":0,"lv":14,"power":64,"grade":1}]
 w.hp=w.cap()
 w.roll.seed=851
 w.position_test(w.LANDMARKS[3][0])
 w.wild.clear()
 w.enter_room(3)
 w.t=3.5
 w.room_step(2)
 w.life=0
 w.display()
 var path=OS.get_environment("FILM")
 assert(w.frame.save_png(path)==OK)
 print("MATCHED_FRAME ",w.vault," ",w.wild.size()," ",w.player," hp ",w.hp)
 quit()
