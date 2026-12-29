extends SceneTree
var w
var vp:SubViewport
var out:String
func _initialize():call_deferred("run")
func setup(role,heading):
 w.menu=""
 w.s.intro_done=true
 w.s.q=5
 w.s.rescued=true
 w.s.tips=false
 w.s.role=role
 w.s.discipline=0
 w.s.deep=[0,0,0]
 w.s.paths=[role*7]
 w.s.loadout=[role,role,role]
 w.s.trained=[role*3,role*3+1,role*3+2]
 w.s.training_stage=3
 w.s.mastery=[0,0,0,0,0,0,0,0,0]
 w.s.oaths=[0,0,0]
 w.s.practice=[0,0,0]
 w.s.blade=0
 w.s.pot=3
 w.s.xp=w.threshold(7)
 w.s.equipped=[null,null,null]
 w.s.pack=[]
 w.role=role
 w.hp=w.cap()
 w.position_test(Vector2(2400,1000))
 w.camera.position=w.player-Vector2(0,18)
 w.t=4
 w.hour=12
 w.night=0
 w.life=0
 w.note_left=0
 w.rank_notice_left=0
 w.foes.clear()
 w.wild.clear()
 w.bolts.clear()
 w.delayed.clear()
 w.shots.clear()
 w.particles.clear()
 w.effects.clear()
 w.swing=0
 w.pose=0
 w.dash=0
 w.inv=0
 w.hitstop=0
 w.cooldown=0
 w.vortex=0
 w.ultimate=0
 w.chain=0
 w.combo=0
 w.target=Vector2.ZERO
 w.aim_id=-1
 w.sprint=false
 w.held=-1
 w.stick=-1
 w.stick_pos=Vector2.ZERO
 w.facing=heading
 w.moving=false
 var enemy=w.player+heading*42
 assert(w.valid(enemy) and w.projectile_barrier(w.player,enemy)>1.0)
 var e={"p":enemy,"k":"enemy","id":8,"h":34,"hp":500,"max":500,"wait":0.65,"warn":0.0,"hit":0.0,"turn":0,"fire":false,"aim":Vector2.ZERO,"lv":7,"stun":10.0}
 w.foes=[e]
 return e
func snap(name):
 w.camera.position=w.player-Vector2(0,18)
 if w.frame:w.frame.fill(Color(0,0,0,0))
 w.display()
 assert(w.frame.save_png(out+"/"+name+".png")==OK)
func step():
 w.t+=1.0/60.0
 w.game(1.0/60.0,Vector2.ZERO,false)
func run():
 out=OS.get_environment("OUT")
 vp=SubViewport.new()
 vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 vp.world_2d=World2D.new()
 root.add_child(vp)
 w=load("res://World.tscn").instantiate()
 vp.add_child(w)
 w.set_process(false)
 w.offline=true
 for role in 3:
  for pair in [["north",Vector2.UP],["south",Vector2.DOWN]]:
   var name=str(role)+"_"+pair[0]
   var e=setup(role,pair[1])
   w.press_test(10,w.button_screen(0),true)
   w.press_test(10,w.button_screen(0),false)
   var saw=false
   for n in 35:
    step()
    if w.swing>0 and w.swing<=0.085:
     snap(name+"_recovery")
     saw=true;break
   assert(saw and e.hp<500)
   var dir="b" if pair[0]=="north" else "f"
   var textures=[]
   for phase in 3:
    var k="heroAttack"+str(role)+"_"+dir+str(phase)
    var art=w.tex(k)
    var native=w.baked(k,art,w.grid_size(roundi(52*art.get_width()/float(art.get_height()))),52).get_image().get_data()
    assert(native not in textures)
    textures.append(native)
   print("RECOVERY ",role," ",pair[0]," swing=",w.swing," hp=",e.hp," 3/3 distinct native textures")
 print("RECOVERY_PASS")
 vp.queue_free()
 await process_frame
 quit()
