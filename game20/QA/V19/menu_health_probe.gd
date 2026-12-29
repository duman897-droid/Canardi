extends SceneTree
var w
var out=""
func _initialize():call_deferred("run")
func tap(p):
 w.press_test(0,p,true)
 w.press_test(0,p,false)
func frame(name):
 w.display()
 if out!="" and name!="":assert(w.frame.save_png(out+"/"+name+".png")==OK)
 return hash(w.frame.get_data())
func fixture():
 w=load("res://World.tscn").instantiate()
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
func run():
 out=OS.get_environment("FILM")
 fixture()
 var candidate=w.has_method("menu_tick")
 frame("world_full")
 if not candidate:
  open_by_touch("bag")
  frame("bag_before")
  quit();return
 assert(w.hero_health_visible)
 var anchor=(w.hero_health_anchor-Vector2(22,53)).snapped(Vector2(w.GRID,w.GRID))-w.origin
 var x=int(anchor.x)
 var y=int(anchor.y)
 for sample in [[1.0,"a2edac",40],[0.5,"ffdf8a",20],[0.1,"ff9191",4],[0.0,"3a2630",0]]:
  w.hp=roundi(w.cap()*sample[0])
  frame("hp_"+str(int(sample[0]*100)))
  assert(w.frame.get_pixel(x,y)==Color("101522"))
  assert(w.frame.get_pixel(x+2,y+2)==Color(sample[1]))
  if sample[2]<40:assert(w.frame.get_pixel(x+2+sample[2],y+2)==Color("3a2630"))
  for iy in range(y,y+8,2):
   for ix in range(x,x+44,2):
    var c=w.frame.get_pixel(ix,iy)
    assert(c==w.frame.get_pixel(ix+1,iy) and c==w.frame.get_pixel(ix,iy+1) and c==w.frame.get_pixel(ix+1,iy+1))
 print("HP_FILL_PIXEL_GRID_OK full half low zero")
 w.hp=w.cap()
 for name in ["bag","book","class","journal","map","oath","ledger","mina"]:
  open_by_touch(name)
  if name=="bag":tap(w.pack_grid_center(5));assert(w.chosen==5)
  if name=="map":w.map_mark=Vector2(980,1020)
  var before=w.t
  var before_hp=w.hp
  var before_player=w.player
  var before_wallet=w.s.coin
  w.reduced_fx=false
  var initial=frame(name+"_00")
  for i in 12:w.menu_tick(0.05)
  var mid=frame(name+"_06")
  for i in 16:w.menu_tick(0.05)
  var late=frame(name+"_14")
  assert(initial!=mid and mid!=late)
  assert(w.t==before and w.hp==before_hp and w.player==before_player and w.s.coin==before_wallet)
  w._process(0.04)
  assert(w.t==before and w.hp==before_hp and w.player==before_player)
  w.reduced_fx=true
  var static_a=frame("")
  for i in 20:w.menu_tick(.05)
  var static_b=frame("")
  assert(static_a==static_b)
  w.reduced_fx=false
  print("MENU_MOTION_PAUSE_TOUCH_REDUCED_OK ",name)
  if OS.get_environment("VIDEO")=="yes" and name in ["bag","class","map","oath"]:
   w.ui_age=0.0
   for j in 16:
    for k in 2:w.menu_tick(0.05)
    frame("video_"+name+"_%02d"%j)
 print("ALL_MENU_HEALTH_OK")
 quit()
