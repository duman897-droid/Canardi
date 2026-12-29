extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.offline=true
 w.menu=""
 w.s.intro_done=true
 w.s.tips=false
 w.position_test(Vector2(1100,948))
 w.camera.position=w.player-Vector2(0,18)
 w.hp=w.cap()
 w.inv=0
 w.s.pot=3
 var full=w.hp
 w.hurt(80)
 var after=w.hp
 assert(after<full)
 w.display()
 var p=(w.hero_health_anchor-Vector2(22,53)).snapped(Vector2(w.GRID,w.GRID))-w.origin
 var x=int(p.x);var y=int(p.y)
 var fill=clampi(roundi(20*float(after)/w.cap())*2,0,40)
 assert(fill<40)
 assert(w.frame.get_pixel(x+2+fill,y+2)==Color("3a2630"))
 w.action(3)
 assert(w.hp>after and w.s.pot==2)
 w.display()
 var healed=int(roundi(20*float(w.hp)/w.cap())*2)
 assert(healed>fill and w.frame.get_pixel(x+2+fill,y+2)!=Color("3a2630"))
 print("HEALTH_REAL_HURT_HEAL_OK ",full," ",after," ",w.hp)
 quit()
