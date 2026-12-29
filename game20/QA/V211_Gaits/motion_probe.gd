extends SceneTree
var w
var vp:SubViewport
var out:String
var candidate:bool
func _initialize():call_deferred("run")
func setup(p,school):
 w.menu=""
 w.s.intro_done=true
 w.s.q=5
 w.s.rescued=true
 w.s.tips=false
 w.s.role=school
 w.s.discipline=0
 w.s.deep=[0,0,0]
 w.s.paths=[]
 w.s.loadout=[0,0,0]
 w.s.trained=[0,1,2]
 w.s.training_stage=3
 w.s.mastery=[0,0,0,0,0,0,0,0,0]
 w.s.blade=2
 w.s.pot=3
 w.s.xp=w.threshold(9)
 w.s.equipped=[null,null,null]
 w.s.pack=[]
 w.role=school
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
 w.swing=0
 w.pose=0
 w.dash=0
 w.inv=0
 w.moving=false
 w.hitstop=0
 w.cooldown=0
 w.target=Vector2.ZERO
 w.step_time=0.0
 if candidate:w.gait_phase=0.0
 w.aim_id=-1
func save_frame(name):
 w.camera.position=w.player-Vector2(0,18)
 if w.frame:w.frame.fill(Color(0,0,0,0))
 w.display()
 assert(w.frame.save_png(out+"/"+name+".png")==OK)
func speed_check(role):
 var start=w.bridges[3]-Vector2(226,0)
 setup(start,role)
 for running in [false,true]:
  w.position_test(start)
  w.sprint=running
  for _i in 60:w.game(1.0/60.0,Vector2.RIGHT,false)
  var dist=w.player.distance_to(start)
  print("SPEED ",role," ",running," ",dist)
  assert(absf(dist-(292.0 if running else 188.0))<1.0)
func run():
 out=OS.get_environment("FILM")
 vp=SubViewport.new()
 vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 root.add_child(vp)
 w=load("res://World.tscn").instantiate()
 vp.add_child(w)
 w.set_process(false)
 w.offline=true
 candidate=w.has_method("v211_gait_key")
 print("MOTION_SOURCE ",candidate," VIEW ",vp.size)
 var directions={"s":Vector2.RIGHT,"f":Vector2.DOWN,"b":Vector2.UP}
 for school in 3:
  speed_check(school)
  for mode in ["Run","Walk"]:
   for direction in ["s","f","b"]:
    setup(Vector2(2400,1000),school)
    w.sprint=mode=="Run"
    var start=w.player
    var sampled=0
    var period=96.0 if w.sprint else 78.0
    var selected={}
    for tick in 70:
     w.game(1.0/60.0,directions[direction],false)
     var travelled=w.player.distance_to(start)
     if sampled<8 and travelled>=float(sampled)*period/8.0:
      if candidate:
       var key=w.v211_gait_key()
       assert(key=="hero"+mode+str(school)+"_"+direction+str(sampled))
       selected[key]=true
      # motion is based on actual game displacement; capture all side run frames and
      # three direction/walk examples per role so proof retains original camera.
      if mode=="Run" and direction=="s" or sampled in [0,4] and (mode=="Run" or direction=="s"):
       save_frame("%s%d_%s%d"%[mode,school,direction,sampled])
      print("GAIT ",school," ",mode," ",direction," phase=",sampled," tick=",tick," distance=",travelled)
      sampled+=1
     if sampled==8:break
    assert(sampled==8)
    if candidate:assert(selected.size()==8)
  setup(Vector2(2400,1000),school)
  w.sprint=true
  w.facing=Vector2.RIGHT
  w.game(1.0/60.0,Vector2.RIGHT,false)
  var joy=w.ui_screen(w.JOY,"left")
  w.press_test(1,joy,true)
  var drag=InputEventScreenDrag.new()
  drag.position=joy+Vector2(70,0)
  drag.index=1
  w._input(drag)
  w.game(1.0/60.0,w.stick_pos,false)
  w.press_test(1,joy,false)
  w.press_test(2,w.button_screen(0),true)
  assert(w.swing>0)
  print("ATTACK ",school," swing=",w.swing)
  save_frame("attack"+str(school))
  w.press_test(2,w.button_screen(0),false)
  w.swing=0
  w.held=-1
 print("MOTION_PASS ",vp.size," 18 gait cycles 3 classes 3 directions 2 modes")
 vp.queue_free()
 await process_frame
 quit()
