extends SceneTree
func _initialize():call_deferred("run")
func run():
 var wide=OS.get_environment("WIDE")=="1"
 var viewport=SubViewport.new()
 viewport.size=Vector2i(1440,648) if wide else Vector2i(1152,648)
 root.add_child(viewport)
 var w=load("res://World.tscn").instantiate()
 viewport.add_child(w)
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
 w.s.equipped=[null,null,null]
 w.hp=w.cap()
 w.roll.seed=851
 var dest=OS.get_environment("FILM")
 for region in [1]:
  for stage in range(3):
   if w.vault>=0:w.leave_room()
   w.position_test(w.LANDMARKS[region][0])
   w.foes.clear()
   w.wild.clear()
   w.enter_room(region)
   w.room_stage=stage
   w.room_wave=stage
   w.room_delay=0
   w.t=3.5
   w.inv=0
   w.facing=Vector2.UP
   w.room_step(2)
   w.life=0
   w.note_left=0
   w.rank_notice_left=0
   w.display()
   assert(w.frame.save_png(dest+"/r%d_s%d_%s.png"%[region,stage,"wide" if wide else "16x9"])==OK)
   print("FRAME ",region," ",stage," ",w.frame.get_size()," enemy ",w.wild.size())
 viewport.queue_free()
 await process_frame
 quit()
