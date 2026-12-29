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
 var headings=[["east",Vector2.RIGHT],["north",Vector2.UP],["south",Vector2.DOWN]]
 for role in [2]:
  for pair in headings:
   var name=str(role)+"_"+pair[0]
   var e=setup(role,pair[1])
   snap(name+"_idle")
   w.press_test(10,w.button_screen(0),true)
   w.press_test(10,w.button_screen(0),false)
   assert(w.swing>0.0)
   snap(name+"_windup")
   var contact=false
   for t in 35:
    step()
    if e.hp<500:
     print("CONTACT ",role," ",pair[0]," tick=",t," swing=",w.swing," enemyHP=",e.hp," hit=",e.hit," hitstop=",w.hitstop," facing=",w.facing," particle_count=",w.particles.size())
     snap(name+"_contact")
     contact=true
     break
   assert(contact)
   for i in 30:step()
   # Touch aim and release with trained role-specific skill at own heading.
   e=setup(role,pair[1])
   var button=w.button_screen(2)
   w.press_test(11,button,true)
   if w.aimed(2):
    assert(w.aim_id==11)
    for i in 12:step()
    snap(name+"_skill_aim")
   else:
    assert(w.pose>0)
    snap(name+"_skill_aim")
   w.press_test(11,button,false)
   assert(w.pose>0)
   for i in 9:step()
   snap(name+"_skill_delivery")
   var struck=false
   for i in 60:
    step()
    if e.hp<500:struck=true;break
   assert(struck)
   print("SKILL ",role," ",pair[0]," enemyHP=",e.hp," facing=",w.facing)
  # A real final hit: same input, low-HP fixture. Count presentation feedback and immediate removal.
  var e=setup(role,Vector2.RIGHT);e.hp=1;e.max=1
  var xp=w.s.xp
  w.press_test(10,w.button_screen(0),true);w.press_test(10,w.button_screen(0),false)
  for i in 35:
   step()
   if not e in w.foes:
    print("LETHAL ",role," tick=",i," removed=true particles=",w.particles.size()," hitstop=",w.hitstop," XP=",w.s.xp-xp)
    snap(str(role)+"_lethal")
    break
  assert(not e in w.foes)
 print("DIRECTIONAL_PROBE_PASS size=",vp.size)
 vp.queue_free()
 await process_frame
 quit()
