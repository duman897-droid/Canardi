extends SceneTree
var w
var vp:SubViewport
var out=""
func _initialize():call_deferred("run")
func setup(p):
 w.menu=""
 w.player=p
 w.camera.position=w.player-Vector2(0,18)
 w.update_cells()
 w.wild.clear()
 w.foes.clear()
 w.shots.clear()
 w.bolts.clear()
 w.delayed.clear()
 w.hp=w.cap()
 w.inv=0
 w.stick=-1
 w.held=-1
 w.target=Vector2.ZERO
 w.swing=0
 w.dash=0
 w.hitstop=0
 w.explore(0)
func frame(name):
 if out=="":return
 w.camera.position=w.player-Vector2(0,18)
 if w.frame:w.frame.fill(Color(0,0,0,0))
 w.display()
 assert(w.frame.save_png(out+"/"+name+".png")==OK)
func fight_ticks(n):
 for i in n:
  w.fight(1.0/60.0)
  w.inv-=1.0/60.0
  w.t+=1.0/60.0
func move_tick(v):
 w.t+=1.0/60.0
 w.game(1.0/60.0,v,false)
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
 w.preview=0
 w.choose_origin()
 w.finish_intro()
 w.menu=""
 w.s.intro_done=true
 w.s.q=5
 w.s.rescued=true
 w.role=0
 w.s.role=0
 w.s.discipline=0
 w.s.paths=[0]
 w.s.loadout=[0,0,0]
 w.s.trained=[0]
 w.s.tips=false
 w.clock=368
 w.light_time()
 w.s.marks=[]
 for i in range(1,7):
  setup(w.CITIES[i])
  assert(not w._combat.post_clear_city_safe())
  var guards=[]
  for e in w.wild:
   if e.has("warden"):guards.append(e)
  assert(guards.size()==1)
  var guardian=guards[0]
  assert(guardian.warden==w.PLACES.find(w.CITIES[i]))
  fight_ticks(180)
  var loss=w.cap()-w.hp
  print("PRECLEAR_CITY ",i," ",w.CITY_NAMES[i]," damage=",loss," turn=",guardian.turn)
  assert(loss>0 and guardian.turn>0)
 # A single mark protects just its corresponding city, not the others.
 w.s.marks=[w.PLACES.find(w.CITIES[1])]
 setup(w.CITIES[1]);assert(w._combat.post_clear_city_safe())
 setup(w.CITIES[2]);assert(not w._combat.post_clear_city_safe())
 print("ONE_MARK_SCOPE PASS")
 w.s.marks=[0,1,2,3,4,5]
 var edges=[[1,Vector2(6184,-8),Vector2(6184,-275)],[3,Vector2(-6994,-5988),Vector2(-6994,-6223)],[6,Vector2(13271,1218),Vector2(13271,1469)]]
 w.s.xp=w.threshold(9)
 for row in edges:
  var city=row[0]
  var edge=row[1]
  var den=row[2]
  setup(edge)
  assert(w.valid(edge) and w.city_inside(city) and w._combat.post_clear_city_safe())
  var real_den=false
  for e in w.wild:
   if e.has("roam") and e.base==den:real_den=true
  assert(real_den)
  fight_ticks(240)
  print("POST_CLEAR_CITY ",city," ",edge," hp_loss=",w.cap()-w.hp," real_den=",real_den)
  assert(w.hp==w.cap() and real_den)
  if city==1:frame("city_safe")
  # Actual movement exits the city into the generated den's side. Stop after clear city border.
  var direction=edge.direction_to(den)
  for _i in 20:
   move_tick(direction)
   if not w.city_inside(city):break
  assert(not w._combat.post_clear_city_safe() and not w.city_inside(city))
  var exit_pos=w.player
  # Real generated enemy resumes combat outside; no artificial attack appended.
  var outside_hit=false
  for _i in 300:
   move_tick(Vector2.ZERO)
   if w.hp<w.cap():
    outside_hit=true
    break
  print("OUTSIDE_DANGER ",city," exit=",exit_pos," hp_loss=",w.cap()-w.hp)
  assert(outside_hit)
  if city==1:frame("city_outside")
  # Reproduce an in-flight real enemy projectile; re-enter before impact and retain no loss inside.
  var firing_position=edge+direction*35
  if not w.valid(firing_position):firing_position=exit_pos
  setup(firing_position)
  assert(not w._combat.post_clear_city_safe())
  # Here the closest real den acquires the player and fires under normal AI.
  var acquired=false
  for _i in 300:
   move_tick(Vector2.ZERO)
   if not w.shots.is_empty():
    acquired=true
    break
  assert(acquired)
  var count1=w.shots.size()
  var hp_before=w.hp
  for _i in 30:
   move_tick(-direction)
   if w.city_inside(city):break
  assert(w._combat.post_clear_city_safe())
  var hp_on_entry=w.hp
  print("ARRIVING_SHOTS ",city," launched=",count1," on_entry=",w.shots.size()," hp_before=",hp_before," hp_on_entry=",hp_on_entry)
  assert(w.shots.size()>0)
  for _i in 180:move_tick(Vector2.ZERO)
  print("AFTER_ENTRY ",city," hp_loss=",hp_on_entry-w.hp," shots_remaining=",w.shots.size())
  assert(w.hp==hp_on_entry)
 # Controlled ordinary melee windup immediately beside a cleared city border:
 # the identical real AI attack is harmless just inside, consequential just outside.
 var inside=Vector2(6184,-8)
 var outside=Vector2(6184,-24)
 for safe in [true,false]:
  var p=inside if safe else outside
  setup(p)
  assert(w._combat.post_clear_city_safe()==safe)
  var enemy=p+Vector2(0,-16)
  assert(w.valid(enemy))
  w.wild=[{"k":"enemy","p":enemy,"base":enemy,"id":29,"h":34,"hp":110,"max":110,"wait":0.0,"warn":0.04,"hit":0.0,"turn":1,"fire":false,"aim":p,"radius":49,"lv":4,"roam":"QA_melee_fixture"}]
  fight_ticks(5)
  var loss=w.cap()-w.hp
  print("MELEE_BORDER safe=",safe," HP_loss=",loss)
  assert((loss==0) if safe else (loss>0))
 # A normal raid outside the cleared city retains enemies and threat.
 setup(w.RAIDS[0])
 assert(not w._combat.post_clear_city_safe())
 var raid_members=0
 for e in w.wild:
  if e.has("raid") and e.raid==0:raid_members+=1
 assert(raid_members>0)
 print("RAID_UNCHANGED members=",raid_members)
 # A dungeon has no protection, including while all marks collected.
 w.enter_room(1)
 assert(w.vault==1 and not w._combat.post_clear_city_safe())
 print("DUNGEON_UNCHANGED PASS")
 vp.queue_free()
 await process_frame
 quit()
