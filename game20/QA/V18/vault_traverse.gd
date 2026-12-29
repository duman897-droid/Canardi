extends SceneTree
var w
var capture_dir=""
var steps=0
var capture_id=0
func _initialize():
 call_deferred("run")
func tick(v=Vector2.ZERO,attack=false):
 w.t+=1.0/60.0
 w.routines()
 w.game(1.0/60.0,v,attack)
 steps+=1
func capture(name):
 if capture_dir=="" or name=="":return
 w.display()
 assert(w.frame.save_png(capture_dir+"/"+name+".png")==OK)
func go(p,limit=360):
 for k in limit:
  if w.player.distance_to(p)<12:return true
  tick(w.player.direction_to(p))
 return false
func tap_button():
 w.press_test(4,w.BUTTONS[4],true)
 w.press_test(4,w.BUTTONS[4],false)
func run():
 capture_dir=OS.get_environment("FILM")
 w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.offline=true
 w.menu=""
 w.s.intro_done=true
 w.s.tips=false
 w.s.q=5
 w.s.rescued=true
 w.roll.seed=851
 # This is a disposable, hypothetical chapter-complete test hero at the site's recommended
 # level, with ordinary level-matched gear; no direct damage or invincibility cheats.
 for region in range(7):
  w.role=region%3
  var role=w.role
  var lv=w.zone(w.LANDMARKS[region][0])
  w.s.role=role
  w.s.discipline=role
  w.s.deep=[0,0,0]
  w.s.paths=[role*7]
  w.s.loadout=[role,role,role]
  w.s.trained=[role*3,role*3+1,role*3+2]
  w.s.mastery=[0,0,0,0,0,0,0,0,0]
  w.s.xp=w.threshold(lv)
  w.s.blade=2
  w.s.pot=5
  w.s.equipped=[null,null,null]
  for slot in 3:w.s.equipped[slot]=w.roll_item(lv,1,slot)
  w.hp=w.cap()
  w.s.shrines.append(region)
  w.position_test(w.LANDMARKS[region][0])
  w.foes.clear()
  w.wild.clear()
  w.combat_time=0
  w.bolts.clear()
  w.delayed.clear()
  w.shots.clear()
  w.dash=0
  w.swing=0
  w.cooldown=0
  w.vortex=0
  w.ultimate=0
  w.evade=0
  w.inv=0
  var initial_coin=w.s.coin
  var initial_xp=w.s.xp
  var initial_pack=w.s.pack.size()
  var initial_steps=steps
  var strike_start=w.strikes
  tap_button()
  if w.vault!=region:
   printerr("ENTRY FAILED ",region," menu ",w.menu," near ",w.near());quit(1);return
  for stage in 3:
   if w.room_stage!=stage:
    printerr("STAGE FAILED ",region," ",stage);quit(1);return
   var center=w.room_center
   for pivot in w.room_pillars():
    assert(not w.valid(center+pivot))
   for y in range(-199,200,10):assert(w.valid(center+Vector2(0,y)))
   # No remote next-room prompt from the southern spawn.
   assert(w.near().k=="leave")
   for k in 70:
    if not w.wild.is_empty():break
    tick()
   if w.wild.size()!=[2,3,1][stage]:
    printerr("ENCOUNTER FAILED ",region," ",stage," ",w.wild.size());quit(1);return
   if region==3 or stage==2:
    w.life=0
    w.note_left=0
    w.rank_notice_left=0
    capture("region%d_stage%d_start"%[region,stage])
   var min_hp=w.hp
   var turns=0
   var fight_start=steps
   var initial_count=w.wild.size()
   for k in 4200:
    if w.vault<0:
     printerr("DIED ",region," stage ",stage," step ",steps," hp ",w.hp);quit(1);return
    if w.wild.is_empty():break
    var enemy=w.closest()
    var gap=w.player.distance_to(enemy.p)
    var v=Vector2.ZERO
    var desired=48 if role==0 else 190
    if gap>desired+10:v=w.player.direction_to(enemy.p)
    elif gap<desired-35 and role!=0:v=enemy.p.direction_to(w.player)
    # React to the actual red warning instead of taking every hit.
    for e in w.wild:
     turns+=int(e.warn>0.0)
     if e.warn>0.0 and not e.fire and w.player.distance_to(e.aim)<e.radius+35:
      var evade_dir=e.aim.direction_to(w.player)
      if evade_dir==Vector2.ZERO:evade_dir=Vector2.DOWN
      v=evade_dir
      if w.evade<=0:w.facing=v;w.action(1)
    if w.hp<0.42*w.cap() and w.s.pot>0:w.action(3)
    if w.vortex<=0 and gap<(150 if role==0 or role==2 else 320):w.action(2)
    if w.ultimate<=0 and gap<310:w.action(7)
    tick(v,true)
    min_hp=mini(min_hp,w.hp)
   if not w.wild.is_empty() or w.room_wave!=stage+1:
    printerr("COMBAT TIMEOUT ",region," ",stage," alive ",w.wild.size()," position ",w.player," enemy ",w.closest().p if w.closest()!=null else null)
    quit(1);return
   var fight_time=steps-fight_start
   if region==3 and stage!=2:capture("region%d_stage%d_open"%[region,stage])
   # Wave cannot spawn remotely; walk and tap the gate.
   if stage<2:
    for k in 95:tick()
    assert(w.wild.is_empty() and w.room_stage==stage)
   if not go(center+Vector2(0,-185)):
    printerr("GATE WALK FAILED ",region," ",stage," at ",w.player);quit(1);return
   assert(w.near()!=null and w.near().k==("leave" if stage==2 else "advance"))
   tap_button()
   print("ROOM_REAL_COMBAT ",region," class ",role," room ",stage," enemies ",initial_count," sim_seconds ",fight_time/60.0," min_hp ",min_hp," warning_ticks ",turns)
  assert(w.vault==-1)
  assert(region in w.s.vaults)
  assert(w.s.pack.size()==initial_pack+1)
  assert(w.s.coin-initial_coin==50+lv*4)
  assert(w.s.xp-initial_xp==55+lv*6)
  w.combat_time=0
  tap_button()
  assert(w.vault==-1 and w.s.pack.size()==initial_pack+1)
  print("VAULT_REWARD_ONCE ",region," role ",role," zone ",lv," ticks ",steps-initial_steps," strikes ",w.strikes-strike_start)
 print("NORMAL_COMBAT_21_ROOMS_7_REWARDS_OK")
 quit()
