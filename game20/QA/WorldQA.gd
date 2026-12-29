extends RefCounted

# Behavior moved from World; one explicit authoritative owner.
var world

func _init(owner):
 world=owner

func pilot():
 var v=Vector2.ZERO
 var atk=false
 if world.menu=="":world.t+=1.0/60;world.routines()
 if world.time<22:pass
 elif world.time<40:v=Vector2.LEFT
 elif world.time<53:v=Vector2.UP
 elif world.time<60:v=Vector2.RIGHT
 elif world.time==60 and world.menu=="":world.interact()
 elif world.time==89 and world.menu!="":world.choose(1)
 elif world.time>=90 and world.time<109:v=Vector2.DOWN
 elif world.time>=109 and world.time<221:
  if abs(world.player.y-900)>2:v=Vector2(0,sign(900-world.player.y))
  else:v=Vector2.RIGHT
 elif world.time>=221 and world.foes.size()>0:
  var e=world.closest()
  var d=world.player.distance_to(e.p)
  if d>44:v=world.player.direction_to(e.p)
  if d<65:atk=true
  if d<80 and world.time>285:world.action(2)
 world.game(1.0/60,v,atk)

func run_tests():
 world.trained_fixture()
 print("QA START")
 for j in 431:
  world.time=j
  for i in 3:world.pilot()
  if j%80==0 or j in [68,203,315]:
   world.display()
   if OS.get_environment("FILM")!="":world.frame.save_png(OS.get_environment("FILM")+"/test%d.png"%j)
 assert(world.s.q==2 and world.s.ore==2 and world.s.xp==100)
 assert(not world.valid(Vector2(1780,815)) and world.valid(Vector2(1780,900)))
 assert(not world.valid(Vector2(804,737)))
 world.choose(1)
 world.player=world.town[1].p+Vector2(35,0)
 world.interact()
 assert(world.menu=="smith")
 world.choose(2)
 assert(world.s.blade==2 and world.s.ore==0 and world.s.q==3)
 world.player=Vector2(2305,880)
 var stage_two=false
 var fired=false
 for i in 1400:
  if not world.foes:break
  var boss=world.foes[0]
  if boss.hp<boss.max*0.5:stage_two=true
  if world.shots.size()>0:fired=true
  if world.hp<60:world.action(3)
  var v=world.player.direction_to(boss.p) if world.player.distance_to(boss.p)>55 else Vector2.ZERO
  world.game(1.0/60,v,true)
 assert(stage_two and fired and world.s.q==4 and world.s.xp==220)
 world.choose(1)
 world.player=world.town[0].p
 world.interact()
 world.choose(1)
 assert(world.s.q==5 and world.s.coin==162 and world.s.rescued)
 var kids=[]
 world.children(kids)
 assert(kids.size()==2 and world.bell_echo>0)
 world.display()
 print("CHILDREN_RETURN_OK")
 print("QA END ",world.s," strikes ",world.strikes)
 var previous=world.s.coin
 world.choose(1)
 assert(world.s.coin==previous)
 var h=world.hp
 world.action(1)
 world.hurt(43)
 assert(world.hp==h)
 world.inv=0
 world.hurt(200)
 assert(world.hp==world.cap() and world.s.coin==previous)
 print("QUEST_BOSS_REWARDS_RESPAWN_OK")
 world.get_tree().quit()

func position_test(p):
 world.player=p
 world.camera.position=p-Vector2(0,18)
 world.update_cells()
 world.routines()
 world.explore(0.016)

func press_test(id, p, down):
 var event=InputEventScreenTouch.new()
 event.index=id
 event.position=p
 event.pressed=down
 world._input(event)

func check_controls():
 world.press_test(1,world.JOY,true)
 var drag=InputEventScreenDrag.new()
 drag.position=world.JOY+Vector2(72,0)
 drag.index=1
 world._input(drag)
 world.press_test(2,world.BUTTONS[0],true)
 assert(world.stick==1 and world.stick_pos==Vector2.RIGHT and world.held==2 and world.swing>0)
 world.press_test(2,world.BUTTONS[0],false)
 assert(world.held<0 and world.stick==1)
 world.press_test(1,world.JOY,false)
 assert(world.stick<0 and world.stick_pos==Vector2.ZERO)
 world.press_test(1,world.BUTTONS[6],true)
 assert(world.sprint)
 world.press_test(1,world.BUTTONS[6],true)
 world.press_test(1,world.RADAR,true)
 assert(world.menu=="map")
 world.press_test(1,world.to_map(world.RING[6]),true)
 assert(world.menu=="" and world.map_mark==world.RING[6])
 world.map_mark=Vector2.ZERO
 world.press_test(1,world.BUTTONS[5],true)
 assert(world.menu=="bag")
 world.press_test(1,Vector2(1051,75),true)
 world.hp=55
 world.press_test(1,world.BUTTONS[3],true)
 assert(world.hp==world.cap() and world.s.pot==2)
 world.s.pot=3
 world.swing=0
 world.cooldown=0
 print("TOUCH_DRAG_ATTACK_RELEASE_RUN_MAP_BAG_POTION_OK")

func verify_map():
 var start_ms=Time.get_ticks_msec()
 var path=OS.get_environment("FILM")
 var n=0
 if world.report:
  world.check_controls()
  var poses=[Vector2(1100,948),Vector2(1780,900),Vector2(2390,900)]
  for a in world.PLACES:poses.append(a-Vector2(147,0))
  poses.append_array(world.hydro)
  poses.append(world.RING[6])
  poses.append(Vector2(1100,948))
  for p in poses:
   world.t=n*2.68
   world.position_test(p)
   world.menu="map" if n==poses.size()-1 else ""
   world.display()
   if path!="":world.frame.save_png(path+"/area%02d.png"%n)
   print("POI ",n," ",world.region_name()," ",p," usable=",world.valid(p))
   n+=1
  for b in world.bridges:
   world.position_test(b)
   assert(world.valid(b) and not world.valid(b+Vector2(0,53)))
  for i in world.PLACES.size():
   world.position_test(world.PLACES[i])
   assert(world.valid(world.player))
   var guards=world.wild.filter(func(e):return e.has("warden"))
   assert(guards.size()==1)
   world.damage(guards[0],10000)
   world.explore(0.016)
   assert(world.wild.filter(func(e):return e.has("warden")).is_empty())
  assert(world.s.marks.size()==6)
  world.position_test(world.hydro[0])
  for a in world.resources():
   if a.k=="fish":
    world.gather(a)
    world.cast=0.7
    world.gather(a)
  assert(world.s.skill[2]==1)
  print("BRIDGES_MARKS_FISH_OK")
  world.position_test(Vector2(-9700,-5500))
  var patrol=world.wild.filter(func(a):return a.has("roam") and a.id!=32)
  assert(not patrol.is_empty())
  var guard=patrol[0]
  world.wild=[guard]
  world.player=guard.p+Vector2(16,0)
  for tick in 126:world.fight(1.0/60)
  assert(world.hp<world.cap())
  world.damage(guard,500)
  var source=guard.base
  world.position_test(source)
  world.t+=61
  world.explore(0.01)
  assert(world.respawns.has(guard.roam))
  world.position_test(source+Vector2(355,0))
  assert(not world.respawns.has(guard.roam))
  assert(world.wild.any(func(a):return a.get("roam","")==guard.roam))
  print("WEST_ATTACK_AND_RESPAWN_OK")
  world.wild.clear()
  world.player=Vector2(1100,948)
  world.update_cells()
  world.hp=world.cap()
  world.check_skills()
  world.test_mastery()
  world.test_aim()
  world.check_raids()
  world.check_life()
 if world.travel:
  var total=0.0
  for b in world.bridges:
   world.position_test(b-Vector2(226,0))
   for i in 115:
    world.update_cells()
    var prev=world.player
    world.player=world.move_safe(world.player,Vector2(4,0))
    assert(world.player.x>prev.x)
    total+=4
  var inhabited=0
  var population=0
  for j in 16:
   for i in 24:
    world.position_test(Vector2(-11400+i*1200,-9000+j*1200))
    assert(world.cells.size()<=15)
    var visible=world.wild.filter(func(a):return abs(a.p.x-world.player.x)<576 and abs(a.p.y-world.player.y)<324)
    if visible.size()>0:inhabited+=1
    population+=visible.size()
    n+=1
  print("POPULATION ",population," occupied ",inhabited)
  print("TERRAIN_TEST_OK sectors=",n," bridge_distance=",total)
 print("cells generated=",world.visits," max update usec=",world.worst," peak visible list=",world.max_visible," elapsed_ms=",Time.get_ticks_msec()-start_ms)
 world.get_tree().quit()

func record_route():
 if world.time==27:
  world.menu=""
  world.sprint=true
  world.goal_name="Kül Kemeri"
  world.map_mark=world.PLACES[4]
 for i in 3:
  if world.menu!="":continue
  world.t+=1.0/60
  world.routines()
  var v=world.player.direction_to(Vector2(world.player.x+24,900))
  var atk=false
  var e=world.closest()
  if world.player.x>2650 and e and world.player.distance_to(e.p)<260:
   var distance=world.player.distance_to(e.p)
   v=world.player.direction_to(e.p) if distance>48 else Vector2.ZERO
   atk=distance<63
   if distance<94:world.action(2)
   if world.hp<53:world.action(3)
  if world.time==96 and i==0:world.action(1)
  world.stick_pos=v
  world.game(1.0/60,v,atk)
 if "--dry" in OS.get_cmdline_user_args():
  if world.time%25==0:print(world.time," ",world.player," ",world.s.xp," ",world.hp," ",world.wild[0].hp if world.wild else 0)
  if world.time>=412:world.get_tree().quit()
  world.time+=1
  return
 world.display()
 if world.time%20==0:print("FRAME ",world.time," ",world.player," ",world.s.marks," ",world.cells.size())
 world.frame.save_jpg(OS.get_environment("FILM")+"/%04d.jpg"%world.time,0.94)
 if world.time>=412:world.get_tree().quit()
 world.time+=1

func showcase_frame():
 if world.time==0:world.trained_fixture()
 var slot=int(world.time/150)
 var stage=world.time%150
 var phase=stage-26
 if phase<0:
  if stage==0:
   world.bolts.clear()
   world.delayed.clear()
   world.effects.clear()
   world.shots.clear()
   world.foes.clear()
   world.particles.clear()
   world.wild.clear()
   world.swing=0
   world.dash=0
   world.combat_time=0
   world.s.xp=200
   world.role=slot
   world.s.loadout=[slot,slot,slot]
   world.open_book()
  if stage in [3,10,17]:
   var row=int((stage-3)/7)
   var options=[2,1,1,1,1,1,2,2,1]
   world.book_click(Vector2(506+354*(options[slot*3+row]-1),187+141*row))
 else:
  if phase==0:
   world.menu="class"
   world.change_class(slot)
   assert(world.role==slot and world.menu=="")
   world.protection=0
   world.player=Vector2(2260,900)
   world.camera.position=world.player-Vector2(0,18)
   world.update_cells()
   world.foes.clear()
   world.wild.clear()
   world.effects.clear()
   world.shots.clear()
   world.particles.clear()
   world.bolts.clear()
   world.delayed.clear()
   world.facing=Vector2.RIGHT
   world.vortex=0
   world.ultimate=0
   world.cooldown=0
   world.hitstop=0
   world.strikes=0
   world.hp=world.cap()
   for i in 5:
    world.spawn(8 if i%2==0 else 10,world.player.x+158+22*i,world.player.y+(i-2)*39,298)
  if phase==5 and slot==1:world.press_test(2,world.BUTTONS[2],true)
  if slot==1 and phase>=5 and phase<30:
   world.drag_test(2,world.BUTTONS[2]+Vector2(86,40-2*(phase-5)))
  if phase==30 and slot==1:world.press_test(2,world.BUTTONS[2]+Vector2(86,-10),false)
  if phase==22 and slot!=1:world.tap(world.BUTTONS[2],2)
  if phase==35:world.press_test(2,world.BUTTONS[7],true)
  if phase>=35 and phase<64:
   var diff=Vector2(78,-49).lerp(Vector2(25,4),float(phase-35)/28)
   world.drag_test(2,world.BUTTONS[7]+diff)
  if phase==64:world.press_test(2,world.BUTTONS[7]+Vector2(25,4),false)
  if phase==90:world.tap(world.BUTTONS[1],2)
  for tick in 3:
   world.t+=1.0/60
   world.routines()
   world.stick_pos=Vector2.RIGHT if phase<14 else Vector2.ZERO
   world.game(1.0/60,world.stick_pos,(phase>=14 and phase<20) or phase in [39,50,83,106,119])
  if phase==122:
   print("CLASS ",world.role," hits ",world.strikes," cooldowns ",world.vortex," ",world.ultimate)
   assert(world.strikes>0 and world.ultimate>0)
 if not "--dry" in OS.get_cmdline_user_args() and (OS.get_environment("CLASS_SEGMENT")=="" or slot==int(OS.get_environment("CLASS_SEGMENT"))):
  world.display()
  world.frame.save_jpg(OS.get_environment("FILM")+"/%04d.jpg"%world.time,0.95)
 if world.time>=449:world.get_tree().quit()
 world.time+=1

func check_skills():
 for slot in 3:
  world.change_class(slot)
  assert(world.role==slot and world.menu=="")
  for index in [0,2,7]:
   world.foes.clear()
   world.bolts.clear()
   world.particles.clear()
   world.delayed.clear()
   world.swing=0
   world.inv=0
   world.cooldown=0
   world.ultimate=0
   world.vortex=0
   world.hitstop=0
   world.spawn(8,world.player.x+48,world.player.y,500)
   var foe=world.foes[0]
   world.press_test(2,world.BUTTONS[index],true)
   world.press_test(2,world.BUTTONS[index],false)
   var qty=world.delayed.size()+world.bolts.size()
   world.press_test(2,world.BUTTONS[index],true)
   world.press_test(2,world.BUTTONS[index],false)
   assert(qty==world.delayed.size()+world.bolts.size())
   assert(foe.hp==500)
   if slot==1 and index==2:assert(world.bolts.size()==5)
   if slot==1 and index==7:assert(world.delayed.size()==3)
   for j in 95:
    if index==0:world.game(0.016,Vector2.ZERO,false)
    else:world.update_fx(0.016)
   assert(foe.hp<500)
   if index==7:assert(world.ultimate>8)
   if index==2:assert(world.vortex>2)
   if (slot==2 and index==2) or (slot==0 and index==7):
    assert(foe.stun>1)
    var start=foe.p
    world.fight(0.05)
    assert(foe.p==start and foe.stun>0)
   print("SKILL_OK ",slot," ",index," damage ",500-foe.hp)
 print("ALL_CLASSES_OK")

func test_mastery():
 world.trained_fixture()
 world.player=Vector2(1100,948)
 world.foes.clear()
 world.wild.clear()
 world.shots.clear()
 world.bolts.clear()
 world.delayed.clear()
 world.menu=""
 world.swing=0
 world.dash=0
 world.combat_time=0
 world.s.xp=0
 world.tap(world.BOOK,1)
 assert(world.menu=="book")
 world.book_click(Vector2(506,328))
 assert(world.s.mastery[1]==0)
 world.s.xp=200
 for slot in 3:
  world.role=slot
  world.s.loadout=[slot,slot,slot]
  for choice in [1,2]:
   for row in 3:
    world.book_click(Vector2(506+354*(choice-1),187+141*row))
    assert(world.learned(row)==choice)
   world.menu=""
   world.cooldown=0
   world.action(0)
   if slot==0:assert(world.basic_power()==(29 if choice==1 else 23))
   if slot==1:assert(is_equal_approx(world.cooldown,0.43 if choice==1 else 0.33))
   if slot==2:assert(world.basic_power()==(32 if choice==1 else 44))
   world.swing=0
   world.cast_skill(false)
   if slot==0:assert(world.delayed[0][2]==(204 if choice==1 else 157) and world.vortex==(5 if choice==1 else 3.5))
   if slot==1:assert(world.bolts.size()==(7 if choice==1 else 5) and world.bolts[0].damage==(43 if choice==1 else 53))
   if slot==2:assert(world.protection==(0 if choice==1 else 2))
   world.delayed.clear()
   world.bolts.clear()
   world.cast_skill(true)
   if slot==1:assert(world.delayed.size()==(4 if choice==1 else 3) and world.delayed[0][2]==(135 if choice==1 else 182))
   else:
    assert(world.delayed.size()==(2 if choice==1 else 1))
    assert(world.delayed[0][3]==([86,0,120][slot] if choice==1 else [121,0,170][slot]))
   world.delayed.clear()
   print("MASTERY_OK ",slot," ",choice)
 assert(world.s.mastery==[2,2,2,2,2,2,2,2,2])
 world.inv=0
 world.hp=100
 world.hurt(22)
 assert(world.hp==89)
 world.book_click(Vector2(506,187))
 assert(world.learned(0)==2)
 print("MASTERY_LOCKS_AND_GUARD_OK")

func drag_test(id, pos):
 var e=InputEventScreenDrag.new()
 e.index=id
 e.position=pos
 world._input(e)

func test_aim():
 world.trained_fixture()
 world.menu=""
 world.dash=0
 world.swing=0
 world.hitstop=0
 world.bolts.clear()
 world.delayed.clear()
 world.foes.clear()
 world.wild.clear()
 world.s.xp=0
 world.s.mastery=[0,0,0,0,0,0,0,0,0]
 for slot in 3:
  world.role=slot
  world.s.loadout=[slot,slot,slot]
  for i in ([2,7] if slot==1 else [7]):
   var pad=world.BUTTONS[i]
   world.ultimate=0
   world.vortex=0
   world.press_test(0,world.JOY,true)
   world.press_test(3,pad,true)
   world.drag_test(0,world.JOY+Vector2(40,0))
   world.drag_test(3,pad+Vector2(-56,0))
   for j in 60:world.game(1.0/60,world.stick_pos,false)
   assert(world.aim_id==3 and world.charge==1 and world.stick==0 and world.delayed.is_empty() and world.bolts.is_empty())
   world.press_test(0,world.JOY,false)
   assert(world.aim_id==3)
   var expected=world.aim_pos()
   assert(expected.x<world.player.x)
   world.press_test(3,pad+Vector2(-56,0),false)
   if i==2:
    assert(world.bolts.size()==5 and world.bolts[2].v.x<0 and world.bolts[2].damage==46 and world.vortex==4)
   else:
    assert(world.delayed[0][0]==expected and world.ultimate==10 and world.delayed[0][3]==roundi([78,34,112][slot]*1.3))
   world.press_test(3,pad,true)
   assert(world.aim_id<0)
   world.bolts.clear()
   world.delayed.clear()
   world.ultimate=0
   world.vortex=0
   world.press_test(3,pad,true)
   world.drag_test(3,world.CANCEL_SPOT)
   world.press_test(3,world.CANCEL_SPOT,false)
   assert(world.aim_id<0 and world.bolts.is_empty() and world.delayed.is_empty() and world.ultimate==0 and world.vortex==0)
   print("AIM_RELEASE_CANCEL_OK ",slot," ",i)

func check_raids():
 for n in range(1,21):
  world.s.xp=world.threshold(n)
  assert(world.level()==n)
  if n<20:
   world.s.xp+=world.requirement(n)-1
   assert(world.level()==n)
 world.s.xp=0
 for i in world.RAIDS.size():
  world.position_test(world.raid_point(i))
  assert(world.valid(world.player) and world.sentries(i).size()==3)
  world.set_mark(world.to_map(world.RAIDS[i]))
  assert(world.map_mark==world.raid_point(i))
  print("RAID ",i," zone ",world.zone(world.player)," usable ",world.valid(world.player)," members ",world.sentries(i).size())
  for e in world.sentries(i):
   assert(world.valid(e.p))
   world.damage(e,10000)
  assert(world.wave(i)==1)
  world.explore(0.016)
  assert(world.sentries(i).size()==1 and world.sentries(i)[0].elite)
  world.damage(world.sentries(i)[0],10000)
  var size=world.s.pack.size()
  assert(world.wave(i)==2)
  world.interact()
  assert(world.wave(i)==3 and world.s.pack.size()==size+1)
  world.claim(i)
  assert(world.s.pack.size()==size+1)
  world.explore(0.016)
  assert(world.sentries(i).is_empty())
 assert(world.s.pack[0].grade==3)
 var count_items=world.s.pack.size()
 world.open_pack()
 world.pack_tap(Vector2(609,481))
 assert(world.s.pack.size()==count_items-1 and world.bonus(2)>0)
 var money=world.s.coin
 world.pack_tap(Vector2(892,481))
 assert(world.s.coin==money)
 world.pack_tap(Vector2(892,481))
 assert(world.s.coin>money)
 world.drop_at(world.player,7,2)
 world.pick_drops()
 assert(world.s.pack[0].grade>=2 and world.s.pack[0].lv==7)
 var baseline=world.cap()
 world.s.equipped[2]=null
 assert(world.cap()<baseline)
 world.s.equipped[1]=world.roll_item(20,3,1)
 world.hp=100
 world.protection=0
 world.inv=0
 world.hurt(20)
 assert(world.hp==91)
 var weak={"max":70,"h":35}
 var hard=weak.duplicate()
 world.scale_enemy(weak,1)
 world.scale_enemy(hard,20)
 assert(hard.hp>weak.hp and world.strike_power(hard,14)>world.strike_power(weak,14))
 print("ZONE_LEVEL_LOOT_EQUIP_SELL_ONCE_OK")

func film_raid():
 if world.time==0:
  world.s.role=0
  world.role=0
  world.s.xp=170
  world.hp=world.cap()
  world.player=world.RAIDS[0]+Vector2(-329,60)
  world.position_test(world.player)
  world.menu="map"
 if world.time==40:world.set_mark(world.to_map(world.RAIDS[0]))
 if world.time>=40 and world.menu=="":
  for tick in 3:
   world.t+=1.0/60
   world.routines()
   var dest=world.raid_point(0)
   var end=world.wave(0)>=2
   var e=null
   for a in world.sentries(0):
    if e==null or world.player.distance_to(a.p)<world.player.distance_to(e.p):e=a
   if e:dest=e.p
   var gap=world.player.distance_to(dest)
   var v=world.player.direction_to(dest) if gap>(61 if end else 43) else Vector2.ZERO
   world.stick_pos=v
   if not end and e:
    if e.elite and gap<130 and world.ultimate<=0:world.action(7)
    elif gap<83 and world.vortex<=0:world.action(2)
    if world.hp<60:world.action(3)
   world.game(1.0/60,v,e!=null and gap<65)
   if end and gap<63 and world.wave(0)==2 and world.time>183:world.action(4)
 if world.time==254:world.action(5)
 if world.time==302:world.tap(Vector2(609,481),4)
 if world.time==353:world.menu=""
 if world.time%20==0:print(world.time," stage ",world.wave(0)," player ",world.player," hp ",world.hp," loot ",world.s.pack.size()," bonus ",world.bonus(0)," xp ",world.s.xp)
 if not "--dry" in OS.get_cmdline_user_args() and (OS.get_environment("SEG")=="" or int(world.time/130)==int(OS.get_environment("SEG"))):
  world.display()
  world.frame.save_jpg(OS.get_environment("FILM")+"/%04d.jpg"%world.time,0.94)
 if world.time==389:
  assert(world.wave(0)==3 and world.bonus(0)>0)
  world.get_tree().quit()
 world.time+=1

func check_life():
 world.menu=""
 world.player=Vector2(1100,948)
 world.update_cells()
 for i in 7200:
  world.clock=float(i)/10
  world.light_time()
  world.advance_people(0.1)
  for n in world.travellers:
   if not world.valid(n.p):
    print("BLOCKED ",n.p)
    assert(false)
 var money=world.s.coin
 var xp=world.s.xp
 world.player=world.travellers[0].p
 world.interact()
 assert(world.menu=="ada")
 world.choose(1)
 assert(world.s.letter)
 world.player=world.travellers[1].p
 world.interact()
 assert(world.menu=="riza")
 world.choose(1)
 assert(not world.s.letter and world.s.coin==money+15 and world.s.xp==xp+25)
 world.menu="ada"
 world.choose(1)
 assert(not world.s.letter)
 world.life_step(0.2)
 world.menu="ada"
 world.choose(1)
 assert(world.s.letter)
 world.menu=""
 world.player=Vector2(3080,974)
 world.update_cells()
 world.wildlife.clear()
 world.living_animals(0.05)
 var escaped=false
 for group in world.wildlife.values():
  if escaped:break
  for a in group:
   if world.player.distance_to(a.p)>510:continue
   var old=a.p
   world.player=old+Vector2(17,0)
   world.living_animals(0.05)
   if a.flee and world.player.distance_to(a.p)>17:escaped=true
   if escaped:break
 assert(escaped)
 print("DAY_PATH_LETTER_FLEE_OK")

func film_life():
 var segment=int(world.time/150)
 var local=world.time%150
 if local==0:
  world.menu=""
  world.foes.clear()
  world.wild.clear()
  world.wildlife.clear()
  world.shots.clear()
  world.life=0
  world.player=[Vector2(1100,948),Vector2(1100,948),Vector2(1440,900)][segment]
  world.camera.position=world.player-Vector2(0,18)
  world.update_cells()
  world.clock=[280.0,504.0,329.0][segment]
  if segment==1:
   for a in world.travellers:a.wait=0
  if segment==2:
   world.wildlife.clear()
   world.wildlife[Vector2i(2,1)]=[]
   for i in 2:
    var p=Vector2(1580+74*i,919-45*i)
    world.wildlife[Vector2i(2,1)].append({"k":"animal","p":p,"home":p,"i":i,"h":26 if i==0 else 18,"f":0.0,"phase":i*2.8,"walk":false,"left":false,"flee":false})
 for j in 3:
  world.t+=1.0/60
  if segment==1:world.clock+=0.24
  world.routines()
  var v=Vector2.ZERO
  if segment==0 and local>20 and local<55:v=Vector2.LEFT
  if segment==0 and local>=65 and local<110:v=Vector2.RIGHT
  if segment==2 and local>=12 and local<143:v=Vector2.RIGHT
  world.stick_pos=v
  world.game(1.0/60,v,false)
 if OS.get_environment("SEG")=="" or segment==int(OS.get_environment("SEG")):
  world.display()
  world.frame.save_jpg(OS.get_environment("FILM")+"/%04d.jpg"%world.time,0.96)
 if world.time%50==0:print(world.time," ",world.hour," ",world.player," ",world.grid_draws)
 if world.time>=449:world.get_tree().quit()
 world.time+=1

func test_story():
 assert(world.menu=="intro" and not world.s.intro_done)
 for i in 905:
  if world.menu=="intro":world.intro_step(1.0/60)
  if i%120==0:world.display()
 assert(world.menu=="" and world.s.intro_done and world.clock==192)
 world.tap(Vector2(158,119),0)
 assert(world.menu=="journal")
 world.display()
 world.tap(Vector2(327,525),0)
 assert(not world.s.tips)
 world.tap(Vector2(575,525),0)
 assert(world.menu=="intro")
 world.intro_step(0.04)
 world.tap(Vector2(1034,34),0)
 assert(world.menu=="journal" and world.clock==192)
 world.map_mark=Vector2(1900,900)
 world.tap(Vector2(820,525),0)
 assert(world.menu=="" and world.map_mark==Vector2.ZERO)
 world.open_classes()
 world.path_tap(world.PATH_POS[14])
 world.path_tap(Vector2(907,272))
 assert(world.role==0 and world.s.paths.is_empty())
 print("PROLOGUE_JOURNAL_REPLAY_OK")
 world.get_tree().quit()

func film_story():
 if world.time==0:assert(world.menu=="intro")
 if world.time==350:world.tap(Vector2(363,38),0)
 if world.time==415:world.tap(Vector2(820,525),0)
 for j in 3:
  if world.menu=="intro":world.intro_step(1.0/60)
  elif world.menu=="":
   world.t+=1.0/60
   world.routines()
   world.stick_pos=world.player.direction_to(world.town[0].p) if world.time>415 and world.player.distance_to(world.town[0].p)>18 else Vector2.ZERO
   world.game(1.0/60,world.stick_pos,false)
   if world.s.q==0 and world.time>=449 and world.player.distance_to(world.town[0].p)<95 and world.near()==world.town[0]:world.interact()
 if world.time==485 and world.menu=="mina":world.select(1)
 if int(world.time/170)==int(OS.get_environment("SEG")):
  world.display()
  world.frame.save_jpg(OS.get_environment("FILM")+"/%04d.jpg"%world.time,0.96)
 if world.time>=509:
  print("STORY FILM ",world.s.q," ",world.menu)
  world.get_tree().quit()
 world.time+=1

func preview_ui():
 if world.time==0:world.trained_fixture()
 var quick="--uitest" in OS.get_cmdline_user_args()
 if world.time==0:
  world.menu=""
  world.s.role=0
  world.s.tips=false
  world.s.intro_done=true
  world.t=0.5
  world.routines()
  world.player=world.town[0].p+Vector2(36,66)
  world.camera.position=world.player-Vector2(0,18)
  world.update_cells()
 if world.time==45:
  world.tap(world.BUTTONS[4],0)
  assert(world.menu=="mina")
 if world.time==100:
  world.tap(Vector2(424,556),0)
  assert(world.menu=="" and world.s.q==1)
 if world.time==108:
  world.tap(Vector2(363,38),0)
  assert(world.menu=="journal")
 if world.time==163:
  world.tap(Vector2(820,525),0)
  world.tap(world.BOOK,0)
  assert(world.menu=="book")
 if world.time==210:
  world.tap(Vector2(1050,77),0)
  for j in 5:world.s.pack.append(world.roll_item(1+j,1,j%3))
  world.tap(world.BUTTONS[5],0)
  assert(world.menu=="bag")
 if world.time==230:
  world.tap(Vector2(954,145),0)
  world.tap(Vector2(892,481),0)
  world.tap(Vector2(892,481),0)
  assert(world.s.pack.size()==5 and not world.selling and world.s.pack[0].locked)
 if world.time==259:
  world.tap(Vector2(609,481),0)
  assert(world.s.equipped[0]!=null and world.s.pack.size()==4)
 if world.time==276:
  assert(world.s.equipped[0].locked)
  world.tap(Vector2(532,145),0)
  for item in world.s.pack:assert(item.power<=world.s.pack[0].power)
 if world.time==283:
  world.tap(Vector2(1051,75),0)
  world.player=Vector2(2220,900)
  world.camera.position=world.player-Vector2(0,18)
  world.update_cells()
  assert(world.menu=="")
 if world.time==290:world.start_aim(7,7,world.BUTTONS[7])
 if world.time==291:world.move_aim(world.BUTTONS[7]+Vector2(78,-14))
 if world.time==316:world.release_aim(7,world.BUTTONS[7]+Vector2(78,-14))
 if world.time==333:world.action(2)
 if world.time==350:world.action(1)
 if world.menu=="":
  for j in 3:
   world.t+=1.0/60
   world.routines()
   world.game(1.0/60,Vector2.ZERO,false)
 if quick:
  if world.time in [10,50,111,175,215,245,272,300,356]:
   world.display()
   world.frame.save_png(OS.get_environment("FILM")+"/ui%d.png"%world.time)
 elif int(world.time/130)==int(OS.get_environment("SEG")):
  world.display()
  world.frame.save_jpg(OS.get_environment("FILM")+"/%04d.jpg"%world.time,0.96)
 if world.time==357:assert(world.ultimate>0 and world.vortex>0 and world.evade>0)
 if world.time>=389:
  if quick:
   for key in ["class","map","smith","ada","riza","camp","loot"]:
    world.menu=key
    world.display()
    world.frame.save_png(OS.get_environment("FILM")+"/"+key+".png")
  print("MOBILE_HUD_SPEECH_JOURNAL_PACK_COOLDOWN_OK")
  world.get_tree().quit()
 world.time+=1

func verify_paths():
 world.s.training_stage=3
 world.s.practice=[130,130,130]
 world.menu=""
 world.tap(Vector2(59,55),3)
 assert(world.menu=="class" and world.remaining()==1)
 world.buy_path(5)
 assert(world.s.paths.is_empty())
 world.buy_path(7)
 world.buy_path(0)
 assert(world.s.paths==[7] and world.s.loadout==[1,1,1] and world.skill_ready(0) and not world.skill_ready(1) and not world.skill_ready(2))
 world.s.xp=world.threshold(3)
 world.buy_path(0)
 assert(not world.has_path(0))
 world.s.xp=world.threshold(4)
 world.buy_path(0)
 assert(world.has_path(0))
 world.s.xp=world.threshold(6)
 world.buy_path(14)
 assert(not world.has_path(14))
 world.s.xp=world.threshold(7)
 world.buy_path(14)
 assert(world.has_path(14))
 world.award_xp(world.threshold(20))
 for n in [21,22,23,1,3,5,6,8,10,12,13]:world.buy_path(n)
 assert(world.has_path(6) and not world.has_path(13) and world.cap()==450)
 world.tap(world.PATH_POS[0],1)
 world.tap(Vector2(907,349),1)
 world.tap(world.PATH_POS[14],1)
 world.tap(Vector2(907,410),1)
 world.tap(world.PATH_POS[7],1)
 world.tap(Vector2(907,471),1)
 assert(world.s.loadout==[0,2,1] and world.role==0)
 world.display()
 world.tap(Vector2(1064,62),1)
 world.cast_skill(false)
 world.cast_skill(true)
 assert(world.delayed.size()==4 and world.delayed[0][6]==2 and world.delayed[1][6]==1)
 assert(world.ultimate==10 and world.vortex==6)
 world.open_classes()
 world.buy_path(15)
 assert(not world.has_path(15))
 world.delayed.clear()
 world.combat_time=0
 world.tap(Vector2(904,570),1)
 assert(world.s.paths.size()>0)
 world.tap(Vector2(904,570),1)
 assert(world.remaining()==20 and world.s.paths.is_empty() and world.s.loadout==[0,0,0])
 for n in [14,7,0]:world.buy_path(n)
 world.tap(world.PATH_POS[14],1)
 world.tap(Vector2(907,471),1)
 world.tap(world.PATH_POS[7],1)
 world.tap(Vector2(907,410),1)
 assert(world.s.loadout==[2,1,2])
 world.cast_skill(false)
 assert(world.bolts.size()==5 and world.bolts[0].school==1)
 world.bolts.clear()
 world.buy_path(1)
 world.buy_path(3)
 world.buy_path(1)
 assert(world.has_path(1))
 world.buy_path(3)
 assert(not world.has_path(3))
 world.verify_combos()
 print("PATH_GRAPH_HYBRID_RESET_CAPSTONE_OK")
 world.get_tree().quit()

func verify_combos():
 var count_combos=0
 for basic in 3:
  for middle in 3:
   for last in 3:
    world.menu="class"
    for row in 3:
     world.path_tap(world.PATH_POS[[basic,middle,last][row]*7])
     world.path_tap(Vector2(907,349+61*row))
    assert(world.s.loadout==[basic,middle,last] and world.role==basic)
    world.menu=""
    world.swing=0
    world.cooldown=0
    world.action(0)
    assert(world.swing>0 and world.basic_power()>0)
    world.swing=0
    world.cast_skill(false)
    if middle==1:assert(world.bolts.size()==5 and world.bolts[0].school==1)
    else:assert(world.delayed.size()==1 and world.delayed[0][6]==middle)
    assert(world.vortex==[5,4,6][middle])
    world.cast_skill(true)
    assert(world.delayed.back()[6]==last and world.delayed.back()[2]==[116,135,143][last])
    assert(world.triad()==(basic!=middle and basic!=last and last!=middle))
    world.delayed.clear()
    world.bolts.clear()
    count_combos+=1
 assert(count_combos==27)
 print("LOADOUT_MATRIX_OK ",count_combos)

func path_film():
 if world.time==0:
  world.s.training_stage=3
  world.s.practice=[130,130,130]
  world.award_xp(world.threshold(7))
  world.note_left=0
  world.menu=""
  world.s.tips=false
 if world.time==21:world.tap(Vector2(59,55),0)
 if world.time==49:world.buy_path(0)
 if world.time==76:world.buy_path(14)
 if world.time==100:world.tap(Vector2(907,410),0)
 if world.time==122:world.buy_path(7)
 if world.time==146:world.tap(Vector2(907,471),0)
 if world.time==167:world.buy_path(22)
 if world.time==186:world.buy_path(23)
 if world.time==216:world.tap(Vector2(366,578),0)
 if world.time==247:
  world.tap(Vector2(1050,77),0)
  assert(world.s.loadout==[0,2,1] and world.menu=="")
  world.player=Vector2(2250,900)
  world.camera.position=world.player-Vector2(0,18)
  world.s.q=1
  world.reset_enemies()
  world.update_cells()
 if world.time==255:world.action(2)
 if world.time==273:world.start_aim(7,7,world.BUTTONS[7])
 if world.time==275:world.move_aim(world.BUTTONS[7]+Vector2(35,-7))
 if world.time==302:world.release_aim(7,world.BUTTONS[7]+Vector2(35,-7))
 if world.menu=="":
  for j in 3:
   world.t+=1.0/60
   world.routines()
   world.game(1.0/60,Vector2.RIGHT if world.time>336 else Vector2.ZERO,world.time>326)
 if int(world.time/120)==int(OS.get_environment("SEG")):
  world.display()
  world.frame.save_jpg(OS.get_environment("FILM")+"/%04d.jpg"%world.time,0.96)
 if world.time>=359:
  print("HYBRID_FILM_OK ",world.s.loadout)
  world.get_tree().quit()
 world.time+=1

func verify_training():
 assert(world.menu=="intro" and world.s.training_stage==0 and world.s.paths.is_empty() and world.s.trained==[0] and world.s.practice==[0,0,0])
 world.press_test(0,Vector2(1034,34),true)
 world.press_test(0,Vector2(1034,34),false)
 assert(world.menu=="" and world.s.intro_done)
 world.press_test(0,world.BUTTONS[2],true)
 world.press_test(0,world.BUTTONS[2],false)
 world.press_test(0,world.BUTTONS[7],true)
 world.press_test(0,world.BUTTONS[7],false)
 assert(world.delayed.is_empty() and world.bolts.is_empty() and world.vortex==0 and world.ultimate==0 and world.aim_id<0 and world.s.practice==[0,0,0])
 # Empty basic swing while in the village. No successful contact, no practice.
 for j in 50:world.game(1.0/60,Vector2.ZERO,true)
 for j in 60:world.game(1.0/60,Vector2.ZERO,false)
 assert(world.s.practice==[0,0,0])
 world.press_test(0,Vector2(59,55),true)
 world.buy_path(7)
 assert(world.s.paths.is_empty())
 world.tap(Vector2(1064,62),0)
 # Actual movement and ordinary interaction: approach Mina around the fountain.
 for destination in [Vector2(940,948),Vector2(940,830)]:
  for i in 200:
   if world.player.distance_to(destination)<8:break
   world.game(1.0/60,world.player.direction_to(destination),false)
 assert(world.player.distance_to(world.town[0].p)<98)
 world.tap(world.BUTTONS[4],0)
 assert(world.menu=="mina")
 world.tap(Vector2(424,556),0)
 assert(world.s.q==1 and world.s.training_stage==1)
 world.tap(Vector2(59,55),0)
 world.buy_path(0)
 assert(world.s.paths==[0] and world.skill_ready(0) and not world.skill_ready(1) and not world.skill_ready(2))
 assert(world.practice_rank(0)==1 and world.practice_gate(3)!="")
 world.tap(Vector2(907,410),0)
 assert(not world.skill_ready(1))
 world.buy_path(7)
 assert(not world.has_path(7))
 world.tap(Vector2(1064,62),0)
 # Travel along the bridge and defeat the four mandatory foes using only basic attack.
 for destination in [Vector2(960,900),Vector2(2025,900),Vector2(2150,900)]:
  for j in 700:
   if world.player.distance_to(destination)<9:break
   world.game(1.0/60,world.player.direction_to(destination),false)
 assert(world.player.x>2000)
 for j in 6500:
  if world.s.q==2:break
  if world.hp<55 and world.s.pot>0:world.action(3)
  var enemy=world.closest()
  if enemy==null:break
  var dir=world.player.direction_to(enemy.p) if world.player.distance_to(enemy.p)>57 else Vector2.ZERO
  world.game(1.0/60,dir,true)
 assert(world.s.q==2 and world.s.training_stage==2 and world.s.ore==2)
 assert(world.s.practice[0]>0 and world.s.practice[0]<=world.strikes and world.s.practice[1]==0 and world.s.practice[2]==0)
 print("PRACTICE_HUNT earned=",world.s.practice," successful_hits=",world.strikes," rank=",world.practice_rank(0))
 world.tap(Vector2(424,556),0)
 assert(world.menu=="")
 # After actual quest victory, learn special explicitly. Nihai remains locked.
 for j in 230:world.game(1.0/60,Vector2.ZERO,false)
 world.tap(Vector2(59,55),0)
 world.tap(world.PATH_POS[0],0)
 world.tap(Vector2(907,410),0)
 assert(world.skill_ready(1) and not world.skill_ready(2))
 world.tap(Vector2(907,471),0)
 assert(not world.skill_ready(2))
 world.tap(Vector2(1064,62),0)
 print("NATURAL_TRAINING_INTRO_M1_BASIC_HUNT_SPECIAL_OK")
 for destination in [Vector2(1321,900),Vector2(1321,845)]:
  for j in 250:
   if world.player.distance_to(destination)<8:break
   world.game(1.0/60,world.player.direction_to(destination),false)
 assert(world.player.distance_to(world.town[1].p)<98)
 world.tap(world.BUTTONS[4],0)
 assert(world.menu=="smith")
 world.tap(Vector2(728,556),0)
 assert(world.s.q==3 and world.s.blade==2 and world.s.training_stage==3)
 world.tap(Vector2(59,55),0)
 world.tap(world.PATH_POS[0],0)
 world.tap(Vector2(907,471),0)
 assert(not world.skill_ready(2) and world.level()==2)
 world.tap(Vector2(1064,62),0)
 for destination in [Vector2(1321,900),Vector2(2025,900),Vector2(2350,900)]:
  for j in 700:
   if world.player.distance_to(destination)<9:break
   world.game(1.0/60,world.player.direction_to(destination),false)
 for j in 9500:
  if world.s.q==4:break
  if world.hp<55 and world.s.pot>0:world.action(3)
  var enemy=world.closest()
  if enemy==null:break
  var dir=world.player.direction_to(enemy.p) if world.player.distance_to(enemy.p)>60 else Vector2.ZERO
  if world.player.distance_to(enemy.p)<120 and world.vortex<=0:world.action(2)
  if enemy.warn>0 and enemy.aim.distance_to(world.player)<enemy.radius:world.action(1)
  world.game(1.0/60,dir,true)
 assert(world.s.q==4 and world.level()>=3)
 assert(world.practice_rank(0)>=2 and world.s.practice[0]<=world.strikes and world.s.practice[1]==0 and world.s.practice[2]==0)
 # Longer V13 boss legitimately crosses rank 3 on some routes; gates follow earned contacts.
 assert(world.practice_gate(3)=="")
 assert((world.practice_gate(5)=="")==(world.s.practice[0]>=35))
 assert((world.practice_gate(6)=="")==(world.s.practice[0]>=75))
 print("PRACTICE_BOSS earned=",world.s.practice," successful_hits=",world.strikes," rank=",world.practice_rank(0))
 world.tap(Vector2(424,556),0)
 for j in 230:world.game(1.0/60,Vector2.ZERO,false)
 world.tap(Vector2(59,55),0)
 world.tap(world.PATH_POS[0],0)
 world.tap(Vector2(907,471),0)
 assert(world.skill_ready(2))
 world.tap(Vector2(1064,62),0)
 world.press_test(0,world.BUTTONS[7],true)
 world.press_test(0,world.BUTTONS[7],false)
 assert(world.ultimate>0 and not world.delayed.is_empty())
 print("NATURAL_TRAINING_FORGE_BOSS_ULTIMATE_OK")
 world.get_tree().quit()

func test_roads():
 world.menu=""
 world.s.citadel=true
 for i in 21:world.s.cleared.append(i)
 for i in 6:world.s.marks.append(i)
 world.player=world.stop_p(0)
 world.update_cells()
 var start_coin=world.s.coin
 world.s.coin+=5000 # Fixture budget, not a runtime grant. Existing destination assertions remain.
 var spent=0
 for n in range(1,29):
  world.open_ledger(0)
  world.selected_stop=n
  var balance=world.s.coin
  var fee=world.route_fee(0,n)
  world.road_trip()
  assert(world.s.coin==balance-fee)
  spent+=fee
  print("Stop ",n," ",world.player," ",world.valid(world.player)," ",world.local_stop()," ",world.travel_note)
  assert(world.menu=="" and world.valid(world.player) and world.local_stop()==n)
  if n<22:
   assert(world.player.distance_to(world.counter_pos(n))<79)
   world.interact()
   assert(world.menu=="ledger")
  world.selected_stop=0
  balance=world.s.coin
  fee=world.route_fee(n,0)
  world.road_trip()
  assert(world.s.coin==balance-fee)
  spent+=fee
  assert(world.local_stop()==0 and world.valid(world.player))
 assert(world.s.coin==start_coin+5000-spent)
 world.s.coin=start_coin # End fixture accounting; original harvest/cargo reward tests below.
 print("TRAVEL_29_OK • ücret toplamı ",spent)
 var stock=world.s.pot
 for i in 3:
  world.player=world.grain_pos(i)
  assert(world.valid(world.player))
  world.interact()
  assert(not world.harvestable(i))
 assert(world.s.grain==3)
 world.player=world.MILL+Vector2(0,33)
 world.interact()
 world.interact()
 assert(world.s.pot==stock+1 and world.s.grain==0)
 world.player=world.stop_p(0)
 print("HARVEST_ONCE_OK")
 world.open_ledger(0)
 world.selected_stop=1
 world.road_action()
 assert(world.s.cargo==1)
 world.open_ledger(0)
 world.road_trip()
 assert(world.local_stop()==0)
 world.player=world.stop_p(1)
 world.update_cells()
 var coin=world.s.coin
 world.road_action()
 assert(world.s.cargo==-1 and world.s.shipments==[1] and world.s.coin==coin+world.route_reward(1))
 world.road_action()
 assert(world.s.coin==coin+world.route_reward(1))
 print("CARGO_REWARD_ONCE_OK")
 for page in 3:
  world.open_ledger(page)
  world.display()
  if OS.get_environment("FILM")!="":world.frame.save_png(OS.get_environment("FILM")+"/page%d.png"%page)
 print("LEDGER_OK")
 world.get_tree().quit()

func film_roads():
 var seg=int(world.time/120)
 var local=world.time%120
 if local==0:
  world.menu=""
  world.s.tips=false
  world.s.q=5
  world.s.rescued=true
  world.s.paths=[0]
  world.s.cleared=[0,1,2]
  world.s.marks=[0,1,2]
  world.s.shipments=[1]
  world.s.field_notes={8:2,10:2,12:1,20:3,23:2,26:1,29:4,32:2,35:1}
  world.player=[Vector2(1090,707),Vector2(1530,904),world.stop_p(1)+Vector2(0,54),world.stop_p(24)+Vector2(30,54)][seg]
  world.clock=[274.0,275.0,553.0,300.0][seg]
  world.camera.position=world.player-Vector2(0,18)
  world.update_cells()
  world.wild.clear()
  world.foes.clear()
  world.life=0
  world.light_time()
 if seg==2 and local==69:world.open_ledger(0)
 if seg==3 and local==72:world.open_ledger(1)
 if seg==0 and local==43:world.interact()
 for j in 3:
  if world.menu=="": 
   world.t+=1.0/60
   world.routines()
   var v=Vector2.ZERO
   if seg==0:
    if local>=20 and local<41:v=Vector2.LEFT
    if local>=55 and local<80:v=Vector2.RIGHT
    if local>=80 and local<110:v=Vector2.DOWN
   if seg==1 and local<52:v=Vector2.RIGHT
   if seg==2 and local<30:v=Vector2.RIGHT
   if seg==2 and local>=30 and local<53:v=Vector2.LEFT
   if seg==3 and local<27:v=Vector2.RIGHT
   world.stick_pos=v
   world.game(1.0/60,v,false)
 if seg==int(OS.get_environment("SEG")):
  world.display()
  world.frame.save_jpg(OS.get_environment("FILM")+"/%04d.jpg"%world.time,0.96)
 if world.time>=479:
  print("ROAD_FILM_OK")
  world.get_tree().quit()
 world.time+=1

func check_realms():
 world.menu=""
 world.s.tips=false
 var dest=OS.get_environment("FILM")
 for i in 7:
  world.position_test(world.CITIES[i])
  assert(world.valid(world.player) and world.biome(world.player)==i)
  assert(world.landmark_point(i,3)==world.hydro[i+6])
  for j in 4:
   var p=world.landmark_point(i,j)
   world.position_test(p)
   print("VISIT ",i," ",j," ",world.biome(p)," ",world.valid(p)," ",p)
   assert(world.valid(p) and world.biome(p)==i)
   world.explorer_map=true
   world.set_mark(world.to_map(p))
   assert(world.map_mark==p)
  world.position_test(world.LANDMARKS[i][1])
  world.combat_time=0
  world.interact()
  assert(i in world.s.towers and world.map_mark==world.LANDMARKS[i][2])
  world.position_test(world.LANDMARKS[i][2])
  world.interact()
  assert(i in world.s.shrines and world.map_mark==world.LANDMARKS[i][0])
  world.position_test(world.LANDMARKS[i][0])
  world.interact()
  assert(world.vault==i)
  var before=world.s.pack.size()
  for w in 3:
   world.room_step(2)
   assert(world.wild.size()==[2,3,1][w])
   if w==2:assert(world.wild[0].elite)
   for mob in world.wild.duplicate():world.damage(mob,99999)
   if w<2:
    world.room_step(2)
    assert(world.wild.is_empty() and world.room_stage==w)
    world.player=world.room_center+Vector2(0,-185)
    world.interact()
    assert(world.room_stage==w+1)
  assert(world.room_wave==3 and world.s.pack.size()==before+1 and i in world.s.vaults)
  world.player=world.room_center+Vector2(0,-185)
  world.interact()
  world.interact()
  assert(world.vault==-1 and world.s.pack.size()==before+1)
  world.position_test(world.CITIES[i])
  world.wild.clear()
  world.menu=""
  world.life=0
  world.gear_flash=0
  world.note_left=0
  world.t=3.5
  world.s.q=5
  world.s.rescued=true
  world.s.paths=[0]
  world.camera.position=world.player-Vector2(0,68)
  world.display()
  if dest!="":world.frame.save_png(dest+"/city%d.png"%i)
 world.menu="map"
 world.display()
 if dest!="":world.frame.save_png(dest+"/world.png")
 print("SEVEN_CITIES_28_SITES_21_WAVES_OK")
 world.get_tree().quit()

func film_realms():
 var shot=int(world.time/54)
 var local=world.time%54
 if local==0 and shot<13:
  world.menu=""
  world.s.tips=false
  world.s.q=5
  world.s.rescued=true
  world.s.paths=[0]
  world.s.xp=world.threshold(10)
  world.hp=world.cap()
  world.s.marks=[0,1,2,3,4,5]
  world.s.cleared=range(21)
  world.s.towns=range(7)
  world.explorer_map=true
  var p=world.CITIES[clampi(shot-1,0,6)]+Vector2(-146,30)
  if shot==8:p=world.LANDMARKS[2][1]+Vector2(0,122)
  if shot==9:p=world.LANDMARKS[2][2]+Vector2(0,122)
  if shot==10:p=world.hydro[9]
  if shot==11:p=world.LANDMARKS[0][0]+Vector2(0,134)
  if shot==12:p=world.LANDMARKS[0][0]
  world.position_test(p)
  world.clock=303.0 if shot!=9 else 544.0
  world.light_time()
  world.wild.clear()
  world.foes.clear()
  world.life=0
  world.gear_flash=0
  world.note_left=0
  world.combat_time=0
  if shot==0:world.menu="map"
  if shot==12:world.enter_room(0)
 for j in 3:
  if world.menu=="": 
   world.t+=1.0/60
   world.routines()
   var v=Vector2.ZERO
   if shot<8 and local<35:v=Vector2.RIGHT
   if shot in [8,9,11] and local<13:v=Vector2.UP
   if shot in [8,9] and local==23 and j==0:world.interact()
   if shot>=12:
    var dist=10000.0
    for m in world.wild:
     if m.p.distance_to(world.player)<dist:
      dist=m.p.distance_to(world.player)
      v=world.player.direction_to(m.p)
    if dist<55:v=Vector2.ZERO
   world.stick_pos=v
   world.game(1.0/60,v,shot>=12)
 if int(world.time/189)==int(OS.get_environment("SEG")):
  world.display()
  world.frame.save_jpg(OS.get_environment("FILM")+"/%04d.jpg"%world.time,0.96)
 if world.time>=755:
  print("REALM_FILM_OK")
  world.get_tree().quit()
 world.time+=1

func snap_class(tag):
 world.display()
 var folder=OS.get_environment("FILM")
 if folder!="":world.frame.save_png(folder+"/"+tag+".png")

func check_origin():
 var initial=world.s.duplicate(true)
 for i in 3:
  world.s=initial.duplicate(true)
  world.menu="origin"
  world.tap(Vector2(218+358*i,231),1)
  assert(world.preview==i and not world.specialized())
  world.snap_class("select"+str(i))
  world.tap(Vector2(918,557),1)
  assert(world.menu=="intro" and world.role==i and world.s.paths==[7*i] and world.s.loadout==[i,i,i])
  assert(world.skill_ready(0) and not world.skill_ready(1) and not world.skill_ready(2))
  world.finish_intro()
  assert(world.s.intro_done and world.menu=="")
  world.position_test(Vector2(1100,948))
  world.life=0
  world.facing=Vector2.DOWN
  world.snap_class("world"+str(i))
  world.menu="mina"
  world.choose(1)
  world.position_test(Vector2(2112,885))
  var first=world.foes[0]
  var start_hp=first.hp
  world.cooldown=0
  world.swing=0
  for tick in 24:world.game(1.0/60,Vector2.ZERO,true)
  assert(first.hp<start_hp and world.s.practice[i]>0)
  print("CLASS_FIRST_HIT_OK ",i," damage ",start_hp-first.hp)
  world.reset_room_fx()
  world.combo=0
  world.chain=0
  world.position_test(Vector2(1100,948))
  world.s.xp=world.threshold(8)
  world.hp=world.cap()
  for j in 3:
   assert(world.s.equipped[j].school==i and world.bonus(j)>0)
   world.reward_item(world.roll_item(8,2,j))
  world.open_pack()
  assert(world.rare_count()==0)
  for j in [2,1]:
   world.chosen=j
   world.tap(Vector2(609,481),0)
  assert(world.rare_count()==2 and world.set_rank()==1)
  world.chosen=0
  world.snap_class("equipment"+str(i))
  var item=world.s.pack[0]
  world.tap(Vector2(609,481),0)
  assert(world.s.equipped[2]==item and world.set_rank()==2)
  world.s.pack[0].school=(i+1)%3
  world.tap(Vector2(609,481),0)
  assert(world.s.equipped[2]==item)
  world.open_classes()
  assert(world.blocked(((i+1)%3)*7)!="" and world.skill_blocked((i+1)%3,0)!="")
  world.tap(Vector2(907,410),0)
  assert(not world.skill_ready(1))
  world.s.q=3
  world.advance_training()
  world.s.xp=world.threshold(20)
  world.s.practice[i]=90
  for j in [1,2]:world.tap(Vector2(907,349+61*j),0)
  assert(world.skill_ready(1) and world.skill_ready(2))
  for j in range(1,7):
   world.tap(world.TREE[j],0)
   world.tap(Vector2(907,272),0)
   assert(world.has_path(i*7+j))
  for j in 3:
   world.tap(world.TREE[j+7],0)
   for k in world.MAX_RANK[j]:world.tap(Vector2(907,272),0)
   assert(world.deep(j)==world.MAX_RANK[j])
   if j==0:world.snap_class("tree"+str(i))
  assert(world.remaining()==0)
  world.tap(Vector2(904,570),0)
  world.tap(Vector2(904,570),0)
  assert(world.remaining()==19 and world.s.paths==[i*7] and world.skill_ready(2) and world.role==i)
  print("ORIGIN_TREE_EQUIPMENT_RESET_OK ",i)
 world.get_tree().quit()

func check_persistence():
 if "--new-origin" in OS.get_cmdline_user_args():
  assert(world.menu=="origin")
  world.tap(Vector2(934,225),1)
  world.tap(Vector2(918,557),1)
  world.finish_intro()
  world.save()
  print("WRITE_MAGE_OK")
 elif "--old-origin" in OS.get_cmdline_user_args():
  assert(not world.specialized() and world.s.loadout==[0,2,1] and world.has_path(23) and world.menu=="")
  world.save()
  print("LEGACY_MIX_OK")
 else:
  assert(world.menu=="" and world.specialized() and world.role==2 and world.s.paths==[14] and world.s.equipped[0].school==2)
  print("RESUME_MAGE_OK")
 world.get_tree().quit()

func film_origin():
 if world.time==0:world.film_initial=world.s.duplicate(true)
 var slot=int(world.time/144)
 var f=world.time%144
 if f==0:
  world.s=world.film_initial.duplicate(true)
  world.menu="origin"
  world.preview=slot
  world.t=2.0
  world.reset_room_fx()
  world.gear_flash=0
  world.life=0
  world.note_left=0
 if f==32:
  world.tap(Vector2(918,557),0)
  world.finish_intro()
  world.position_test(Vector2(1100,948))
  world.life=0
  world.s.tips=false
  world.facing=Vector2.DOWN
 if f==82:
  world.reset_room_fx()
  world.s.xp=world.threshold(10)
  world.s.training_stage=3
  world.s.practice[slot]=82
  world.combat_time=0
  world.swing=0
  world.open_classes()
  for j in [1,2]:world.tap(Vector2(907,349+61*j),0)
  for j in range(1,6):
   world.tap(world.TREE[j],0)
   world.tap(Vector2(907,272),0)
  world.tap(world.TREE[6],0)
 if f==99:world.tap(Vector2(907,272),0)
 if f==112:
  for j in 3:world.reward_item(world.roll_item(10,2,j))
  world.open_pack()
 if f in [118,126,134]:
  world.chosen=int((f-118)/8)
  world.tap(Vector2(609,481),0)
 for j in 3:
  world.t+=1.0/60
  if world.menu=="":
   world.routines()
   var v=Vector2.RIGHT if f<54 else (Vector2.DOWN if f<63 else Vector2.ZERO)
   world.stick_pos=v
   world.game(1.0/60,v,f>=64 and f<73)
 if slot==int(OS.get_environment("SEG")):
  world.display()
  world.frame.save_jpg(OS.get_environment("FILM")+"/%04d.jpg"%world.time,0.97)
 if world.time>=431:
  print("ORIGIN_FILM_OK")
  world.get_tree().quit()
 world.time+=1

func start_teacher_test(i):
 world.menu="origin"
 world.preview=i
 world.choose_origin()
 if world.menu=="intro":world.finish_intro()
 world.reset_room_fx()
 world.s.tips=false
 world.position_test(world.COURT+Vector2(0,46))
 world.life=0
 world.gear_flash=0
 assert(world.valid(world.player))
 assert(world.near()!=null and world.near().k=="mentor")
 world.interact()
 assert(world.menu=="oath")
 world.tap(Vector2(576,514),0)
 assert(world.s.trials[i]==0 and world.menu=="")

func check_oaths():
 var initial=world.s.duplicate(true)
 for i in 3:
  world.s=initial.duplicate(true)
  world.start_teacher_test(i)
  world.life=0
  world.protection=0
  world.inv=0
  world.evade=0
  world.snap_class("teacher"+str(i))
  world.menu="journal"
  world.tap(Vector2(842,94),0)
  assert(not world.oath_local and world.menu=="oath")
  world.snap_class("task"+str(i))
  world.tap(Vector2(576,514),0)
  world.position_test(Vector2(2130,910))
  world.foes.clear()
  world.wild.clear()
  world.spawn(8,2180 if i==0 else 2350,910,5000)
  var e=world.foes[0]
  e.wait=200
  e.stun=200
  world.facing=Vector2.RIGHT
  world.cooldown=0
  world.chain=0
  world.combo=0
  for k in 510:
   world.t+=1.0/60
   world.game(1.0/60,Vector2.ZERO,true)
   e.p=world.player+Vector2(50 if i==0 else 220,0)
   if world.s.trials[i]>=world.REQUIRED[i]:break
  print("TRIAL_HITS ",i," ",world.s.trials[i])
  assert(world.s.trials[i]==world.REQUIRED[i])
  world.reset_room_fx()
  world.foes.clear()
  world.wild.clear()
  world.s.marks=range(6)
  world.position_test(world.school_site()+Vector2(0,38))
  assert(world.valid(world.player) and world.near().k=="mentor")
  world.interact()
  assert(world.can_bind())
  world.snap_class("reward"+str(i))
  var before=world.s.pack.size()
  var xp=world.s.xp
  world.tap(Vector2(387,378),0)
  assert(world.s.oaths[i]==1 and world.s.pack.size()==before+1 and world.s.pack[0].heirloom==i and world.s.xp==xp+85)
  world.open_pack()
  world.snap_class("prize"+str(i))
  world.menu=""
  if i==0:
   world.hp=world.cap()-15
   world.combo=2
   var tok=world.new_practice_token()
   world.oath_hit(e,tok)
   world.oath_hit(e,tok)
   assert(world.hp==world.cap()-7)
  if i==1:
   world.arrow_cycle=2
   world.cooldown=0
   world.action(0)
   world.game(0.1,Vector2.ZERO,false)
   assert(world.bolts.size()==2)
  if i==2:
   e.stun=0
   e.frost_time=world.t
   world.oath_hit(e,world.new_practice_token())
   assert(e.stun>0)
  world.reset_room_fx()
  world.interact()
  world.tap(Vector2(765,378),0)
  assert(world.s.oaths[i]==2 and world.s.pack.size()==before+1 and world.s.xp==xp+85)
  if i==0:
   world.evade=0
   world.action(1)
   assert(world.protection>1.3)
  if i==1:
   world.cooldown=0
   world.action(0)
   world.game(0.1,Vector2.ZERO,false)
   assert(world.bolts[0].pierce)
  if i==2:
   world.vortex=5.0
   world.oath_hit(e,world.new_practice_token())
   assert(is_equal_approx(world.vortex,4.6))
  print("OATH_BOTH_EFFECTS_REWARD_ONCE_OK ",i)
 world.get_tree().quit()

func oath_reload():
 assert(world.s.discipline==2 and world.s.equipped[0].school==2 and world.role==2)
 if "--oath-write" in OS.get_cmdline_user_args():
  assert(world.s.oaths==[0,0,0] and world.s.trials==[-1,-1,-1])
  world.s.trials[2]=2
  world.save()
  print("V16_IMPORT_OK")
 else:
  if "--oath-read" in OS.get_cmdline_user_args():
   assert(world.s.trials[2]==2)
   print("V17_RESUME_OK")
   world.s.trials[2]=world.REQUIRED[2]
   world.s.marks=range(6)
   world.position_test(world.school_site()+Vector2(0,42))
   world.interact()
   assert(world.can_bind())
   world.tap(Vector2(387,378),0)
   assert(world.s.oaths[2]==1)
  else:
   assert(world.s.oaths[2]==1 and world.s.pack.size()==1 and world.s.pack[0].heirloom==2)
   var xp=world.s.xp
   world.interact()
   assert(world.can_bind())
   world.tap(Vector2(765,378),0)
   assert(world.s.pack.size()==1 and xp==world.s.xp and world.s.oaths[2]==2)
   print("V17_SWAPPED_AFTER_RELOAD_OK")
 world.get_tree().quit()

func film_oaths():
 if world.time==0:world.film_initial=world.s.duplicate(true)
 var i=int(world.time/218)
 var f=world.time%218
 if f==0:
  world.s=world.film_initial.duplicate(true)
  world.s.q=1
  world.s.intro_done=true
  world.s.marks=range(6)
  world.start_teacher_test(i)
  world.s.trials[i]=-1
  world.map_mark=Vector2.ZERO
  world.life=0
  world.clock=305
  world.light_time()
  world.wild.clear()
  world.foes.clear()
  world.combo=0
  world.chain=0
  world.cooldown=0
  world.facing=Vector2.UP
 if f==26:world.interact()
 if f==71:
  world.tap(Vector2(576,514),0)
  world.position_test(Vector2(2130,900))
  world.wild.clear()
  world.foes.clear()
  world.spawn(8,2180 if i==0 else 2370,900,550)
  world.foes[0].wait=9.0
  world.facing=Vector2.RIGHT
  world.life=0
  world.s.trials[i]=world.REQUIRED[i]-1
 if f==130:
  world.reset_room_fx()
  world.foes.clear()
  world.wild.clear()
  world.s.trials[i]=world.REQUIRED[i]
  world.position_test(world.school_site()+Vector2(0,46))
  world.life=0
  world.facing=Vector2.UP
 if f==152:world.interact()
 if f==200:
  world.tap(Vector2(387,378),0)
  world.open_pack()
 for k in 3:
  if world.menu=="": 
   world.t+=1.0/60
   world.routines()
   if f>=71 and f<130:world.game(1.0/60,Vector2.ZERO,f<115)
   else:world.life_step(1.0/60)
 if i==int(OS.get_environment("SEG")):
  world.display()
  world.frame.save_jpg(OS.get_environment("FILM")+"/%04d.jpg"%world.time,0.96)
 if world.time>=653:
  print("OATH_FILM_OK")
  world.get_tree().quit()
 world.time+=1

func change_class(i):
 world.trained_fixture()
 world.role=i
 world.s.role=i
 world.s.loadout=[i,i,i]
 world.menu=""
 world.combo=0
 world.chain=0
 world.swing=0
 world.pose=0
 world.held=-1
 world.stick=-1
 world.stick_pos=Vector2.ZERO
 world.target=Vector2.ZERO
 world.save()
 if not world.s.intro_done:
  world.begin_intro()
  return
 world.say(world.CLASSES[world.role]+"   •   "+world.NAMES5[world.role*3+1]+"   /   "+world.NAMES5[world.role*3+2])

func trained_fixture():
 world.s.practice=[0,0,0]
 world.s.training_stage=3
 world.s.trained=[0,1,2,3,4,5,6,7,8]

func configure():
 world.offline="--film" in OS.get_cmdline_user_args() or "--test" in OS.get_cmdline_user_args()
 world.demo="--film" in OS.get_cmdline_user_args()
 world.ai="--test" in OS.get_cmdline_user_args()
 world.world_video="--journey" in OS.get_cmdline_user_args()
 world.report="--survey" in OS.get_cmdline_user_args()
 world.travel="--travel" in OS.get_cmdline_user_args()
 world.showcase="--classes" in OS.get_cmdline_user_args()
 if world.world_video or world.report or world.travel or world.showcase:world.offline=true
 world.road_film="--roadfilm" in OS.get_cmdline_user_args()
 world.road_test="--roadtest" in OS.get_cmdline_user_args()
 world.realm_test="--realmtest" in OS.get_cmdline_user_args()
 world.realm_film="--realmfilm" in OS.get_cmdline_user_args()
 if world.road_film or world.road_test or world.realm_test or world.realm_film:world.offline=true
 world.origin_test="--origin-test" in OS.get_cmdline_user_args()
 world.origin_film="--origin-film" in OS.get_cmdline_user_args()
 if world.origin_test or world.origin_film:world.offline=true
 world.oath_test="--oath-test" in OS.get_cmdline_user_args()
 world.oath_film="--oath-film" in OS.get_cmdline_user_args()
 if world.oath_test or world.oath_film:world.offline=true
 world.raid_film="--raidfilm" in OS.get_cmdline_user_args()
 world.living_demo="--living" in OS.get_cmdline_user_args()
 world.ui_demo="--uifilm" in OS.get_cmdline_user_args() or "--uitest" in OS.get_cmdline_user_args()
 world.path_demo="--pathfilm" in OS.get_cmdline_user_args()
 world.path_test="--pathtest" in OS.get_cmdline_user_args()
 world.progression_test="--progressiontest" in OS.get_cmdline_user_args()
 if world.ui_demo or world.path_demo or world.path_test or world.progression_test:world.offline=true
 world.storyfilm="--storyfilm" in OS.get_cmdline_user_args()
 world.storytest="--storytest" in OS.get_cmdline_user_args()
 if world.raid_film or world.living_demo or world.storyfilm or world.storytest:world.offline=true

func prepare_scene():
 if world.world_video:
  world.film_max=496
  world.player=Vector2(1100,948)
  world.camera.position=world.player-Vector2(0,18)
  world.menu="map"
  world.update_cells()

func after_world():
 if world.oath_test:
  world.check_oaths()
  return true
 if world.realm_test:
  world.check_realms()
  return true
 if world.road_test:
  world.test_roads()
  return true
 if OS.get_environment("CANARDI_TEST")=="yes" and "--road-save" in OS.get_cmdline_user_args():
  world.s.cleared=[0]
  world.s.field_notes[8]=3
  world.s.cargo=1
  world.save()
  world.save()
  print("ROAD_WRITE_OK")
  world.get_tree().quit()
  return true
 if OS.get_environment("CANARDI_TEST")=="yes" and "--road-load" in OS.get_cmdline_user_args():
  assert(world.s.field_notes[8]==3 and world.s.cargo==1 and world.s.cleared==[0])
  if "--realm-migrate" in OS.get_cmdline_user_args():
   assert(world.s.shrines.is_empty() and world.s.towers.is_empty() and world.s.vaults.is_empty())
   world.menu=""
   world.position_test(world.LANDMARKS[0][1])
   world.interact()
   world.position_test(world.LANDMARKS[0][2])
   world.interact()
   world.position_test(world.LANDMARKS[0][0])
   world.interact()
   assert(world.vault==0)
   for w in 3:
    world.room_step(2)
    for m in world.wild.duplicate():world.damage(m,99999)
   assert(world.s.vaults==[0])
   world.save()
   print("V14_MIGRATION_DUNGEON_OK")
  if "--realm-resume" in OS.get_cmdline_user_args():
   assert(world.s.shrines==[0] and world.s.towers==[0] and world.s.vaults==[0])
   assert(world.vault==-1 and world.player==world.LANDMARKS[0][0])
   var coins=world.s.coin
   var count=world.s.pack.size()
   world.interact()
   assert(count>0 and world.s.pack.size()==count and coins==world.s.coin and world.vault==-1)
   print("REWARD_RELOAD_ONCE_OK")
  print("ROAD_LOAD_OK")
  world.get_tree().quit()
  return true
 if world.path_test:
  world.verify_paths()
  return true
 return false

func prepare_origin():
 if world.origin_test or world.origin_film:
  world.s.intro_done=false
  world.s.training_stage=0
  world.menu="origin"
  return true
 return false

func after_origin():
 if world.origin_test:
  world.check_origin()
  return true
 return false

func after_ready():
 if OS.get_environment("OATH_RELOAD")=="yes":
  world.oath_reload()
  return
 if OS.get_environment("CLASS_CHECK")=="yes":
  world.check_persistence()
  return
 if world.progression_test:
  world.verify_training()
  return
 if world.storytest:
  world.test_story()
  return
 if "--hybrid-write" in OS.get_cmdline_user_args() and OS.get_environment("CANARDI_TEST")=="yes":
  world.s.xp=world.threshold(5)
  world.s.paths=[0,14,7,23]
  world.s.loadout=[0,2,1]
  world.s.role=0
  world.s.training_stage=3
  world.s.trained=[0,7,5]
  world.save()
  world.get_tree().quit()
  return
 if "--hybrid-read" in OS.get_cmdline_user_args() and OS.get_environment("CANARDI_TEST")=="yes":
  assert(world.s.loadout==[0,2,1] and world.triad() and world.has_path(23) and world.remaining()==1)
  assert(world.s.training_stage==3 and world.skill_ready(0) and world.skill_ready(1) and world.skill_ready(2))
  assert(world.s.practice==[0,0,0] and world.has_path(23) and world.practice_gate(23)=="")
  print("HYBRID_SAVE_RELOAD_OK")
  world.get_tree().quit()
  return
 if "--save-probe" in OS.get_cmdline_user_args() and OS.get_environment("CANARDI_TEST")=="yes":
  assert(not FileAccess.file_exists(world.SAVE))
  world.s.q=2
  world.s.ore=3
  world.menu="camp"
  world.choose(2)
  assert(world.s.ore==3 and world.s.coin==0)
  world.s.ore=5
  world.menu="camp"
  world.choose(2)
  assert(world.s.ore==2 and world.s.coin==18)
  world.s.marks.append(1)
  world.s.paths=[14]
  world.change_class(2)
  world.s.mastery[6]=2
  world.s.equipped[0]=world.roll_item(3,2,0)
  world.s.equipped[0].locked=true
  world.s.cleared.append(2)
  world.s.fallen.append(10)
  world.clock=591.0
  world.s.letter=true
  world.player=world.PLACES[0]
  world.save()
  print("CAMP_RESERVE_OK")
  world.get_tree().quit()
 if "--restore-probe" in OS.get_cmdline_user_args() and OS.get_environment("CANARDI_TEST")=="yes":
  assert(world.learned(0)==2 and world.role==2 and world.s.q==2 and world.s.marks==[1] and world.s.coin==18 and world.player==world.PLACES[0])
  assert(world.s.cleared==[2] and world.s.fallen==[10] and world.bonus(0)>0)
  assert(world.s.letter and world.clock==591.0 and world.s.paths==[14] and world.s.loadout==[2,2,2])
  assert(world.s.intro_done and world.menu=="")
  if "--check-lock" in OS.get_cmdline_user_args():assert(world.s.equipped[0].locked)
  world.save()
  print("SAVE_RELOAD_OK")
  world.get_tree().quit()
 if world.ai:world.run_tests()
 if world.report or world.travel:world.verify_map()

func skip_frame():
 if OS.get_environment("CANARDI_TEST")=="yes" and "--save-probe" in OS.get_cmdline_user_args():return true
 return false

func before_origin_frame():
 if world.ai or world.report or world.travel or world.origin_test or OS.get_environment("CLASS_CHECK")=="yes":return true
 if world.oath_test or OS.get_environment("OATH_RELOAD")=="yes":return true
 if world.oath_film:
  world.film_oaths()
  return true
 if world.origin_film:
  world.film_origin()
  return true
 return false

func before_intro_frame():
 if world.realm_film:
  world.film_realms()
  return true
 if world.road_film:
  world.film_roads()
  return true
 if world.path_demo:
  world.path_film()
  return true
 if world.ui_demo:
  world.preview_ui()
  return true
 if world.storyfilm:
  world.film_story()
  return true
 return false

func after_intro_frame():
 if world.living_demo:
  world.film_life()
  return true
 if world.raid_film:
  world.film_raid()
  return true
 if world.showcase:
  world.showcase_frame()
  return true
 if world.world_video:
  world.record_route()
  return true
 if world.demo:
  for i in 3:world.pilot()
  world.display()
  if world.time%60==0:print("Frame ",world.time,"  ",world.player,"  cache ",world.cpu.size())
  world.frame.save_jpg(OS.get_environment("FILM")+"/%04d.jpg"%world.time,0.94)
  if world.time>=world.film_max:world.get_tree().quit()
  world.time+=1
  return true
 return false

func grid_check():
 if world.offline and "--grid-check" in OS.get_cmdline_user_args():
  var pixels=world.frame.get_data()
  var bad=0
  var stride=world.frame_size.x*4
  for y in range(0,world.frame_size.y,2):
   for x in range(0,world.frame_size.x,2):
    var k=y*stride+x*4
    var c=pixels.decode_u32(k)
    if pixels.decode_u32(k+4)!=c or pixels.decode_u32(k+stride)!=c or pixels.decode_u32(k+stride+4)!=c:bad+=1
  print("GRID_TEST ",bad," / ",world.frame_size.x*world.frame_size.y/4)
  assert(bad==0)

