extends SceneTree
var w
var out=""
var render_view:Window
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
func run():
 out=OS.get_environment("FILM")
 root.gui_embed_subwindows=true
 render_view=Window.new()
 render_view.size=Vector2i(1440,648)
 render_view.content_scale_size=Vector2i(1152,648)
 render_view.content_scale_mode=root.content_scale_mode
 render_view.content_scale_aspect=root.content_scale_aspect
 root.add_child(render_view)
 await process_frame
 print("BEFORE_CONFIG ",int(render_view.content_scale_aspect)," window:",render_view.size," logical:",render_view.get_visible_rect().size)
 fixture()
 frame("v19_window20_world")
 print("BEFORE_FRAME_SIZE ",w.frame.get_size())
 quit()
