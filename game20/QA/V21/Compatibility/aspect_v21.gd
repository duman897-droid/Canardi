extends SceneTree
var w
var out=""
var render_view:SubViewport
var failures=0
func _initialize():call_deferred("run")
func tap(p):
 w.press_test(0,p,true)
 w.press_test(0,p,false)
func frame(name):
 if w.frame: w.frame.fill(Color(0,0,0,0))
 w.display()
 if out!="" and name!="":assert(w.frame.save_png(out+"/"+name+".png")==OK)
 return hash(w.frame.get_data())
func fixture():
 w=load("res://World.tscn").instantiate()
 w.set_script(load("res://QA/V20_Aspect/safe_fixture.gd"))
 render_view.add_child(w)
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
 w.s.training_stage=3
 w.s.mastery=[1,1,1,0,0,0,0,0,0]
 w.s.blade=2
 w.s.pot=3
 w.s.xp=w.threshold(9)
 w.s.equipped=[{"slot":0,"school":0,"lv":9,"power":12,"grade":1},{"slot":1,"school":0,"lv":9,"power":8,"grade":1},{"slot":2,"school":0,"lv":9,"power":46,"grade":1}]
 w.s.pack=[]
 for i in 12:w.s.pack.append({"slot":i%3,"school":0,"lv":4+i%6,"power":10+i*2,"grade":i%4})
 w.hp=w.cap()
 w.t=4.0
 w.position_test(Vector2(1100,948))
 w.camera.position=w.player-Vector2(0,18)
 w.wild.clear()
 w.foes.clear()
 w.life=0
 w.note_left=0
 w.rank_notice_left=0
 w.gear_flash=0
func open_by_touch(name):
 w.menu=""
 if name=="bag":tap(w.BUTTONS[5])
 elif name=="book":tap(w.BOOK)
 elif name=="class":tap(Vector2(59,55))
 elif name=="map":tap(Vector2(1050,78))
 elif name in ["journal","oath","ledger"]:
  tap(Vector2(363,38))
  if name=="oath":tap(Vector2(843,94))
  elif name=="ledger":tap(Vector2(245,94))
 elif name=="mina":
  w.position_test(w.town[0].p)
  w.interact({"k":"npc","p":w.town[0].p,"i":0})
 assert(w.menu==name)
func touch(pos, id=1, down=true):
 var event=InputEventScreenTouch.new()
 event.index=id
 event.position=pos
 event.pressed=down
 w._input(event)
func click(pos,id=1):
 touch(pos,id,true)
 touch(pos,id,false)
func drag(pos,id=1):
 var event=InputEventScreenDrag.new()
 event.index=id
 event.position=pos
 w._input(event)
func centered(pos):return w.ui_screen(pos)
func anchored(pos, kind):return w.ui_screen(pos,kind)
func check(name,condition):
 if not condition:
  printerr("FAILED ",name)
  failures+=1
 else:print("PASS ",name)
func solid_frame():
 var data=w.frame.get_data()
 var missing=0
 for n in range(3,data.size(),4):
  if data[n]!=255:missing+=1
 check("opaque_frame",missing==0)
func run():
 out=OS.get_environment("FILM")
 var wide=OS.get_environment("WIDE")=="yes"
 render_view=SubViewport.new()
 render_view.size=Vector2i(1440,648) if wide else Vector2i(1152,648)
 render_view.world_2d=World2D.new()
 root.add_child(render_view)
 fixture()
 # Use actual viewport logical size, not a mock rendered composition.
 check("viewport expanded config",int(root.content_scale_aspect)==4)
 frame("world")
 print("VIEWPORT=",render_view.get_visible_rect()," SOFTWARE_FRAME=",w.frame.get_size())
 check("target actual frame",w.frame.get_size()==Vector2i(1440,648) if wide else w.frame.get_size()==Vector2i(1152,648))
 solid_frame()
 check("left anchor",w.ui_screen(w.JOY,"left")==w.JOY)
 check("right anchor V21 pilot exact",w.control_pilot() and w.button_screen(0)==Vector2(1067+(288 if wide else 0),556))
 check("center anchor",w.ui_screen(Vector2(576,324))==Vector2(720 if wide else 576,324))
 click(w.button_screen(5))
 check("bag button",w.menu=="bag")
 frame("bag")
 click(centered(w.pack_grid_center(5)))
 check("bag cell 5",w.chosen==5)
 click(centered(Vector2(1051,75)))
 check("bag close",w.menu=="")
 click(anchored(w.BOOK,"right"))
 check("book button",w.menu=="book")
 frame("book")
 click(centered(Vector2(1064,62)))
 check("book close",w.menu=="")
 click(anchored(Vector2(59,55),"left"))
 check("class portrait",w.menu=="class")
 frame("class")
 click(centered(Vector2(1064,62)))
 check("class close",w.menu=="")
 click(anchored(Vector2(363,38),"left"))
 check("journal button",w.menu=="journal")
 frame("journal")
 click(centered(Vector2(843,94)))
 check("oath journal link",w.menu=="oath")
 frame("oath")
 click(centered(Vector2(1000,75)))
 check("oath close",w.menu=="journal" or w.menu=="")
 w.menu="journal"
 click(centered(Vector2(245,94)))
 check("ledger journal link",w.menu=="ledger")
 frame("ledger")
 click(centered(Vector2(1056,69)))
 check("ledger close",w.menu=="")
 click(anchored(w.RADAR,"right"))
 check("map button",w.menu=="map")
 frame("map")
 click(centered(Vector2(968,30)))
 check("map close",w.menu=="")
 click(anchored(w.RADAR,"right"))
 click(centered(w.to_map(w.RING[6])))
 check("map marker touch",w.menu=="" and w.map_mark==w.RING[6])
 touch(anchored(w.JOY,"left"),4,true)
 drag(anchored(w.JOY+Vector2(40,0),"left"),4)
 check("joystick drag",w.stick==4 and abs(w.stick_pos.x-2.0/3)<0.01)
 touch(anchored(w.JOY+Vector2(40,0),"left"),4,false)
 check("joystick release",w.stick==-1 and w.stick_pos==Vector2.ZERO)
 touch(w.button_screen(0),3,true)
 check("attack hold",w.held==3)
 touch(w.button_screen(0),3,false)
 check("attack release",w.held==-1)
 var old=w.sprint
 click(w.button_screen(6))
 check("sprint side",w.sprint!=old)
 touch(w.button_screen(7),2,true)
 check("aimed upper button",w.aim_id==2)
 drag(anchored(w.CANCEL_SPOT,"right"),2)
 check("aim cancel zone",w.aim_cancel)
 touch(anchored(w.CANCEL_SPOT,"right"),2,false)
 check("aim cancelled release",w.aim_id==-1 and w.ultimate==0)
 var pt=Vector2((720 if wide else 576)+244,260)
 click(pt)
 check("world target from actual expanded coordinate",w.target==w.frame_origin+pt)
 w.position_test(w.town[0].p+Vector2(36,30))
 w.life=0
 frame("")
 click(w.town[0].p-Vector2(0,15)-w.frame_origin)
 check("world npc touch",w.menu=="mina")
 frame("dialogue")
 click(centered(Vector2(1072,62)))
 check("dialogue close",w.menu=="")
 # OS safe areas are unavailable headless; the subclass supplies an asymmetric display rect.
 w.fixture_safe=Rect2(66,12,w.view_size.x-108,w.view_size.y-35)
 frame("safe_world")
 solid_frame()
 for side in ["left","right","center"]:
  var sample=Vector2(1040,590) if side=="right" else Vector2(74,60)
  var physical=w.ui_screen(sample,side)
  check("safe roundtrip "+side,w.ui_local(physical,side).distance_to(sample)<0.01 and w.safe_rect.has_point(physical))
 click(w.button_screen(5))
 check("safe-area inventory touch",w.menu=="bag")
 frame("safe_bag")
 solid_frame()
 click(centered(w.pack_grid_center(5)))
 check("safe-area inventory cell",w.chosen==5)
 click(centered(Vector2(1051,75)))
 check("safe-area inventory close",w.menu=="")
 var old_target=w.target
 click(Vector2(1,420))
 check("notch outside safe area ignored",w.target==old_target and w.stick==-1)
 w.fixture_safe=Rect2()
 w.position_test(Vector2(6300,500))
 w.refresh_layout()
 check("outside pilot retains legacy right anchor",not w.control_pilot() and w.button_screen(0)==Vector2(1049+(288 if wide else 0),540))
 check("outside pilot retains original opacity and size",w.control_scale()==1.0 and w.control_fade()==1.0)
 # Screen edge and tile-boundary captures. More than 2 adjacent horizontal tiles may be visible.
 for location in [Vector2(176,950),Vector2(-11400,0),Vector2(16200,0),Vector2(4700,-6840)]:
  w.position_test(location)
  w.life=0
  frame("land_%d"%int(location.x))
  solid_frame()
 # Full cinematic/class selection backgrounds and dungeon backdrop.
 w.menu="origin"
 frame("origin")
 solid_frame()
 click(centered(Vector2(934,231)))
 check("origin third card",w.preview==2)
 w.s.erase("discipline")
 w.s.paths=[]
 w.s.intro_done=false
 click(centered(Vector2(918,557)))
 check("origin confirm",w.menu=="intro" and w.role==2)
 frame("intro")
 solid_frame()
 click(centered(Vector2(1040,581)))
 check("intro next scene",w.menu=="intro" and w.story_time>=5)
 if wide:
  click(Vector2(1439,35))
  check("wide blank margin not skip",w.menu=="intro")
 click(centered(Vector2(1034,34)))
 check("intro skip",w.menu=="" and w.s.intro_done)
 w.menu=""
 w.position_test(w.LANDMARKS[0][0])
 w.enter_room(0)
 frame("dungeon")
 solid_frame()
 print("ASPECT_REVIEW_FINISHED WIDE=",wide," failures=",failures)
 quit(failures)
