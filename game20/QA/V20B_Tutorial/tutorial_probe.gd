extends SceneTree
var w
var out=""
func _initialize():call_deferred("run")
func click(pos,id=2):
 for down in [true,false]:
  var ev=InputEventScreenTouch.new()
  ev.position=pos
  ev.index=id
  ev.pressed=down
  w._input(ev)
func capture(name):
 w.display()
 if out!="":assert(w.frame.save_png(out+"/"+name+".png")==OK)
func run():
 out=OS.get_environment("FILM")
 w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.offline=true
 assert(w.menu=="origin")
 click(Vector2(218,260))
 click(Vector2(918,557))
 assert(w.menu=="intro" and w.s.onboarding==0)
 click(Vector2(1034,34))
 assert(w.menu=="" and w.s.onboarding==0)
 w.s.tips=true
 w.life=0
 capture("01_move")
 # Normal movement through game update from a clear village center.
 w.position_test(Vector2(1100,948))
 for i in 90:
  w.game(1.0/60.0,Vector2.RIGHT,false)
  if w.s.onboarding==1:break
 assert(w.s.onboarding==1)
 capture("02_attack")
 click(w.button_screen(0))
 w.game(1.0/60.0,Vector2.ZERO,true)
 if w.s.onboarding!=2:w.action(0)
 assert(w.s.onboarding==2)
 capture("03_dash")
 click(w.button_screen(1))
 assert(w.s.onboarding==3)
 # A normal earned item enters the existing inventory (tutorial does not award anything).
 var earned=w.roll_item(1,1,0)
 w.reward_item(earned)
 w.life=0
 w.gear_flash=0
 capture("04_equip")
 click(w.button_screen(5))
 assert(w.menu=="bag")
 click(w.pack_grid_center(0))
 click(Vector2(609,481))
 assert(w.s.onboarding==4 and w.s.equipped[0]==earned)
 click(Vector2(1051,75))
 capture("05_done")
 print("ONBOARDING_MOVE_ATTACK_DASH_EQUIP_OK")
 quit()
