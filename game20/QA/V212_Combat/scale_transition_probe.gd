extends SceneTree
var w
var vp:SubViewport
var out:String
func _initialize():call_deferred("run")
func run():
 out=OS.get_environment("FILM")
 vp=SubViewport.new()
 vp.size=Vector2i(1440,648)
 root.add_child(vp)
 w=load("res://World.tscn").instantiate()
 vp.add_child(w)
 w.set_process(false)
 w.offline=true
 w.menu=""
 w.s.intro_done=true
 w.s.q=5
 w.s.rescued=true
 w.s.tips=false
 w.s.role=2
 w.s.discipline=0
 w.s.deep=[0,0,0]
 w.s.paths=[14]
 w.s.loadout=[2,2,2]
 w.s.trained=[6]
 w.s.training_stage=3
 w.s.mastery=[0,0,0,0,0,0,0,0,0]
 w.s.xp=w.threshold(7)
 w.s.equipped=[null,null,null]
 w.role=2
 w.hp=w.cap()
 w.sprint=false
 # Search valid clear straight movement across existing pilot boundary; do not edit collision geometry.
 var chosen=Vector2.ZERO
 var dest=Vector2.ZERO
 for y in range(500,1850,15):
  var a=Vector2(4920,y)
  var b=Vector2(5010,y)
  w.position_test(a)
  if w.c_hero_height()!=52 or w.c_character_pilot(b):continue
  var legal=true
  for i in 30:
   if not w.valid(a.lerp(b,i/29.0)):legal=false
  if not legal:continue
  chosen=a;dest=b;break
 if chosen==Vector2.ZERO:
  for x in range(2250,4850,15):
   var a=Vector2(x,1870)
   var b=Vector2(x,1960)
   w.position_test(a)
   if w.c_hero_height()!=52 or w.c_character_pilot(b):continue
   var legal=true
   for i in 30:
    if not w.valid(a.lerp(b,i/29.0)):legal=false
   if legal:
    chosen=a;dest=b;break
 assert(chosen!=Vector2.ZERO)
 w.position_test(chosen)
 w.foes.clear()
 w.wild.clear()
 w.swing=0
 w.pose=0
 w.dash=0
 w.target=Vector2.ZERO
 w.facing=chosen.direction_to(dest)
 w.moving=true
 w.gait_phase=0.0
 var start=w.player
 var heights=[]
 var prior=0
 for tick in 35:
  w.game(1.0/60.0,chosen.direction_to(dest),false)
  var h=w.c_hero_height()
  if h!=prior:
   heights.append(h)
   print("SCALE_TRANSITION tick=",tick," pos=",w.player," height=",h," biome=",w.biome(w.player))
   if out!="":
    w.camera.position=w.player-Vector2(0,18)
    if w.frame:w.frame.fill(Color(0,0,0,0))
    w.display()
    assert(w.frame.save_png(out+"/scale_"+str(h)+".png")==OK)
   prior=h
 print("SCALE_RESULT start=",start," end=",w.player," heights=",heights)
 assert(heights==[52,36])
 vp.queue_free()
 await process_frame
 quit()
