extends SceneTree
var w
var vp:SubViewport
var out:String
func _initialize():call_deferred("run")
func save_frame(name):
 if w.frame:w.frame.fill(Color(0,0,0,0))
 w.display()
 assert(w.frame.save_png(out+"/"+name+".png")==OK)
func setup(p):
 w.menu=""
 w.s.intro_done=true
 w.s.q=5
 w.s.rescued=true
 w.s.tips=false
 w.s.role=0
 w.s.discipline=0
 w.s.deep=[0,0,0]
 w.s.paths=[0]
 w.s.loadout=[0,0,0]
 w.s.trained=[0,1,2]
 w.s.training_stage=3
 w.s.mastery=[1,1,1,0,0,0,0,0,0]
 w.s.blade=2
 w.s.pot=3
 w.s.xp=w.threshold(9)
 w.s.equipped=[null,null,null]
 w.s.pack=[]
 w.role=0
 w.inv=0
 w.hp=w.cap()
 w.position_test(p)
 w.camera.position=p-Vector2(0,18)
 w.t=4.0
 w.hour=12.0
 w.night=0.0
 w.life=0
 w.note_left=0
 w.rank_notice_left=0
 w.gear_flash=0
 w.wild.clear()
 w.foes.clear()
 w.facing=Vector2.RIGHT
 w.swing=0
 w.moving=false
func run():
 out=OS.get_environment("FILM")
 vp=SubViewport.new()
 vp.world_2d=World2D.new()
 vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 root.add_child(vp)
 w=load("res://World.tscn").instantiate()
 vp.add_child(w)
 w.set_process(false)
 w.offline=true
 setup(Vector2(1100,948))
 save_frame("village")
 setup(Vector2(2400,1000))
 w.foes.append({"p":w.player+Vector2(92,20),"k":"enemy","id":8,"h":34,"hp":35,"max":35,"wait":0.65,"warn":0.0,"hit":0.0,"turn":0,"fire":false,"aim":Vector2.ZERO,"lv":4})
 w.foes.append({"p":w.player+Vector2(-85,25),"k":"enemy","id":10,"h":31,"hp":35,"max":35,"wait":0.65,"warn":0.0,"hit":0.0,"turn":0,"fire":false,"aim":Vector2.ZERO,"lv":4})
 save_frame("forest")
 # Contrast against local night illumination at same fixed camera and poses.
 w.hour=22.0
 w.night=0.78
 save_frame("forest_night")
 w.hour=12.0
 w.night=0.0
 for school in 3:
  w.role=school
  w.s.role=school
  w.facing=Vector2.RIGHT
  w.moving=false
  w.swing=0
  w.cooldown=0
  w.hitstop=0
  save_frame("class"+str(school))
  var start=w.player
  var joy=w.ui_screen(w.JOY,"left")
  w.press_test(1,joy,true)
  var drag=InputEventScreenDrag.new()
  drag.position=joy+Vector2(70,0)
  drag.index=1
  w._input(drag)
  w._process(1.0/60)
  w.press_test(1,joy,false)
  print("MOVE ",school," ",w.player.distance_to(start))
  assert(w.player.distance_to(start)>0)
  w.press_test(2,w.button_screen(0),true)
  print("ATTACK ",school," swing ",w.swing)
  assert(w.swing>0)
  save_frame("attack"+str(school))
  w.press_test(2,w.button_screen(0),false)
  w.swing=0
  w.held=-1
 # In-scope vault ordinary protectors; capture, without modifying boss state.
 setup(Vector2(2400,1000))
 w.role=0
 w.s.role=0
 w.position_test(w.LANDMARKS[1][0])
 w.enter_room(1)
 w.room_stage=0
 w.room_wave=0
 w.room_delay=0
 w.room_step(2)
 w.t=4
 w.life=0
 w.note_left=0
 save_frame("vault1")
 assert(w.wild.size()>0)
 w.leave_room()
 setup(Vector2(6300,500))
 save_frame("outside")
 print("CAPTURE ",vp.size," PASS")
 w.queue_free()
 await process_frame
 quit()
