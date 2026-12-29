extends SceneTree
var w
var checks=0
var bad=0
var d=""
func _initialize():call_deferred("run")
func check(ok,name):
 checks+=1
 if not ok:bad+=1
 print("PASS " if ok else "FAIL ",name)
func touch(p,id=7):
 var e=InputEventScreenTouch.new()
 e.index=id
 e.position=p
 e.pressed=true
 w._input(e)
 e.pressed=false
 w._input(e)
func click(p,anchor="center"):
 touch(w.ui_screen(p,anchor))
func snap(name):
 w.display()
 check(w.frame.save_png(d+"/"+name+".png")==OK,"frame "+name)
func pos(p):
 w.player=p
 w.camera.position=p-Vector2(0,18)
 w.update_cells()
 w.wild.clear()
 w.foes.clear()
 w.life=0
 w.note_left=0
 w.rank_notice_left=0
func run():
 d=OS.get_environment("OUT")
 var vp=SubViewport.new()
 vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 vp.world_2d=World2D.new()
 root.add_child(vp)
 w=load("res://World.tscn").instantiate()
 vp.add_child(w)
 w.set_process(false)
 w.offline=true
 check(w.menu=="origin","normal fresh class menu")
 snap("origin")
 click(Vector2(936,300))
 check(w.preview==2,"select mage")
 click(Vector2(918,557))
 check(w.menu=="intro","start intro via actual touch")
 click(Vector2(1060,40))
 check(w.menu=="","skip intro")
 w.s.tips=false
 w.s.q=5
 w.s.rescued=true
 w.clock=368
 w.light_time()
 pos(w.DAWN)
 snap("town")
 click(Vector2(1050,83),"right")
 check(w.menu=="map","map via minimap")
 snap("map")
 click(w.to_map(w.RAIDS[8]))
 check(w.menu=="" and w.map_mark==w.raid_point(8),"Buz-area raid marker unchanged")
 w.map_mark=Vector2.ZERO
 click(Vector2(1050,83),"right")
 click(w.to_map(w.CITIES[2]))
 check(w.menu=="" and w.map_mark==w.CITIES[2],"Buz city marker unchanged")
 w.map_mark=Vector2.ZERO
 click(Vector2(1050,83),"right")
 click(Vector2(273,30))
 check(w.menu=="map" and w.explorer_map,"discovery page")
 snap("discovery_map")
 click(w.to_map(w.landmark_point(1,0)))
 check(w.menu=="" and w.map_mark==w.landmark_point(1,0),"vault map marker")
 print("MARK ",w.map_mark," ",w.goal_name)
 click(Vector2(1050,83),"right")
 click(Vector2(968,30))
 check(w.menu=="","map close")
 print("SUMMARY ",checks-bad,"/",checks," failures=",bad)
 quit(1 if bad else 0)
