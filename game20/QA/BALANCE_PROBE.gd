extends SceneTree

func _initialize():
 call_deferred("run")

func stats(w):
 for n in [1,2,3,5,10,15,19,20]:
  var e={"max":70,"h":35,"roam":"test"}
  w.scale_enemy(e,n)
  var champ={"max":80,"h":42,"raid":0}
  w.scale_enemy(champ,n,true)
  print("STATS level=",n," threshold=",w.threshold(n)," step=",w.requirement(n)," regular_hp=",e.hp," regular_hit=",w.strike_power(e,14)," elite_hp=",champ.hp," elite_hit=",w.strike_power(champ,14)," elite_shot=",w.strike_power(champ,12))

func migration(w):
 if not w.has_method("migrate_level_curve"):return
 var count=0
 for n in range(1,21):
  for frac in [0.0,.24,.50,.91,.99]:
   w.s.xp=w.old_threshold(n)+int(frac*(w.old_threshold(n+1)-w.old_threshold(n)))
   w.s.erase("level_curve")
   var old_xp=w.s.xp
   w.migrate_level_curve()
   assert(w.level()==n)
   if n<20:
    var before=float(old_xp-w.old_threshold(n))/(w.old_threshold(n+1)-w.old_threshold(n))
    assert(absf(w.progress()-before)<0.0051)
   var x=w.s.xp
   w.migrate_level_curve()
   assert(w.s.xp==x)
   count+=1
 print("LEGACY_LEVEL_FRACTION_IDEMPOTENT_OK ",count)

func scenario(w,raid:int,dodge:bool):
 # Fresh controlled test state on a disposable scene. Foes are spawned by the game's normal raid loader.
 w.t=0
 w.roll.seed=851
 w.respawns.clear()
 w.s.q=5
 w.s.xp=w.threshold(3)
 w.s.pot=3
 w.s.pack=[]
 w.s.paths=[]
 w.s.loadout=[0,0,0]
 w.role=0
 w.s.blade=0
 w.s.mastery=[0,0,0,0,0,0,0,0,0]
 w.s.fallen=[]
 w.s.encounters={}
 w.s.cleared=[]
 w.s.equipped=[null,null,null]
 w.s.drops=[]
 w.menu=""
 w.hp=w.cap()
 w.cooldown=0
 w.swing=0
 w.dash=0
 w.inv=0
 w.evade=0
 w.vortex=0
 w.ultimate=0
 w.hitstop=0
 w.shots=[]
 w.bolts=[]
 w.delayed=[]
 w.wild=[]
 w.foes=[]
 w.combat_time=0
 w.position_test(w.RAIDS[raid])
 var group=w.sentries(raid)
 assert(group.size()==3)
 var lv=group[0].lv
 var initial_hp=group[0].hp
 var lowest_hp=w.hp
 var hp_lost=0
 var dodges=0
 var ticks=0
 var attacks=0
 var died=false
 var started_at=w.player
 for k in range(2400):
  ticks=k+1
  group=w.sentries(raid)
  if w.wave(raid)>=2:break
  if w.player.distance_to(started_at)>900:
   died=true
   break
  var target=w.closest()
  var vec=Vector2.ZERO
  if target!=null and target.p.distance_to(w.player)>44:vec=w.player.direction_to(target.p)
  if dodge:
   for e in group:
    if e.warn>0 and not e.fire and w.player.distance_to(e.aim)<e.radius+12:
     vec=e.aim.direction_to(w.player)
     if vec==Vector2.ZERO:vec=w.player.direction_to(e.p).orthogonal()
     if w.evade<=0 and e.warn<0.26:
      w.facing=vec
      w.action(1)
      dodges+=1
     break
   if w.shots.size()>0 and w.evade<=0:
    for sh in w.shots:
     if sh[0].distance_to(w.player)<85:
      w.facing=sh[1].normalized().orthogonal()
      w.action(1)
      dodges+=1
      break
  var prior=w.hp
  var prior_hits=w.strikes
  w.t+=1.0/60
  w.routines()
  w.game(1.0/60,vec,true)
  attacks+=w.strikes-prior_hits
  if prior>w.hp:hp_lost+=prior-w.hp
  lowest_hp=mini(lowest_hp,w.hp)
  if w.menu=="loot":w.choose(1)
  if w.player.distance_to(started_at)>900:
   died=true
   break
 print("RAID_NORMAL raid=",raid," zone=",lv," dodge=",dodge," first_hp=",initial_hp," ticks=",ticks," arrived_wave=",w.wave(raid)," killed=",w.s.fallen.size()," attacks=",attacks," hp_lost=",hp_lost," lowest_hp=",lowest_hp," dodges=",dodges," died=",died," xp=",w.s.xp)
 if raid==0 and dodge:
  assert(attacks>0 and dodges>0)
 if raid==20 and not dodge:
  assert(died or w.wave(raid)<2)
 return {"wave":w.wave(raid),"lost":hp_lost,"died":died,"kills":w.s.fallen.size(),"ticks":ticks}

func ranged_quest(w,dodge):
 w.t=0
 w.s.q=3
 w.s.xp=100
 w.s.pot=3
 w.s.blade=2
 w.s.pack=[]
 w.s.paths=[7]
 w.s.loadout=[1,1,1]
 w.role=1
 w.s.mastery=[0,0,0,0,0,0,0,0,0]
 w.s.equipped=[null,null,null]
 w.menu=""
 w.hp=w.cap()
 w.cooldown=0
 w.swing=0
 w.dash=0
 w.inv=0
 w.evade=0
 w.vortex=0
 w.ultimate=0
 w.hitstop=0
 w.shots=[]
 w.bolts=[]
 w.delayed=[]
 w.wild=[]
 w.foes=[]
 w.target=Vector2.ZERO
 w.sprint=false
 w.combat_time=0
 w.position_test(Vector2(2030,878))
 w.reset_enemies()
 var initial_pos=Vector2(2390,878)
 var boss=w.foes[0]
 assert(boss.id==12 and absf(w.player.distance_to(boss.p)-360)<1.0)
 var moved=0.0
 var turn_max=0
 var hp_lost=0
 var ticks=0
 var died=false
 for k in range(1800):
  ticks=k+1
  if w.s.q==4:break
  if w.player.x<1900:
   died=true
   break
  var v=Vector2.ZERO
  if dodge:
   if boss.warn>0 and not boss.fire and w.player.distance_to(boss.aim)<boss.radius+10:
    v=boss.aim.direction_to(w.player)
    if v==Vector2.ZERO:v=Vector2.UP
    if w.evade<=0 and boss.warn<0.32:
     w.facing=v
     w.action(1)
   if boss.fire and boss.warn>0: v=w.player.direction_to(boss.p).orthogonal()
   if w.shots.size()>0 and w.evade<=0:
    for sh in w.shots:
     if sh[0].distance_to(w.player)<85:
      w.facing=sh[1].normalized().orthogonal()
      w.action(1)
      break
   if w.player.distance_to(boss.p)>350:v=w.player.direction_to(boss.p)
  var prior=w.hp
  w.t+=1.0/60
  w.routines()
  w.game(1.0/60,v,true)
  if prior>w.hp:hp_lost+=prior-w.hp
  moved=maxf(moved,boss.p.distance_to(initial_pos))
  turn_max=maxi(turn_max,boss.turn)
 print("RANGED_BOSS distance_start=360 dodge=",dodge," ticks=",ticks," move=",moved," turns=",turn_max," hp_lost=",hp_lost," died=",died," quest_stage=",w.s.q)
 if w.has_method("move_field"):
  assert(moved>75 and turn_max>1)
  if not dodge:assert(hp_lost>0)
  else:assert(w.s.q==4 and not died)
 return {"turns":turn_max,"lost":hp_lost,"died":died,"stage":w.s.q}

func movement(w):
 w.s.q=0
 w.s.xp=0
 w.s.paths=[]
 w.s.loadout=[0,0,0]
 w.s.equipped=[null,null,null]
 w.role=0
 w.menu=""
 w.foes=[]
 w.wild=[]
 var start=w.bridges[3]-Vector2(226,0)
 var distance_walk=0.0
 var distance_run=0.0
 for run_mode in [false,true]:
  w.position_test(start)
  w.step_time=0.0
  w.sprint=run_mode
  w.cooldown=0.0
  w.swing=0.0
  w.dash=0.0
  w.inv=0.0
  w.evade=0.0
  w.hitstop=0.0
  w.target=Vector2.ZERO
  for i in 60:w.game(1.0/60,Vector2.RIGHT,false)
  var traveled=w.player.distance_to(start)
  if run_mode:distance_run=traveled
  else:distance_walk=traveled
  print("PLAYER_MOVEMENT run=",run_mode," one_sec_distance=",traveled," stride_phase=",w.step_time)
  assert(absf(traveled-(292.0 if run_mode and w.has_method("move_field") else (335.0 if run_mode else 188.0)))<1.0)
 w.position_test(start)
 w.sprint=false
 w.facing=Vector2.RIGHT
 w.evade=0.0
 w.action(1)
 for i in 15:w.game(1.0/60,Vector2.ZERO,false)
 print("PLAYER_DASH_REAL distance=",w.player.distance_to(start))
 assert(w.player.distance_to(start)>80 and w.player.distance_to(start)<100)

 # Find one clear 190-unit corridor in the real map near the first enemy camp.
 w.position_test(w.RAIDS[0])
 var player=Vector2.ZERO
 var foe=Vector2.ZERO
 for y in range(-240,241,24):
  for x in range(-240,241,24):
   var a=w.RAIDS[0]+Vector2(x,y)
   var b=a-Vector2(190,0)
   var clear=true
   for j in 20:
    if not w.valid(b.lerp(a,j/19.0)):clear=false
   if clear:
    player=a
    foe=b
    break
  if player!=Vector2.ZERO:break
 assert(player!=Vector2.ZERO)
 w.player=player
 w.t=0
 w.foes=[]
 for kind in [20,32,29,35,26]:
  var e=field_foe(kind,foe)
  w.wild=[e]
  for i in 12:w.fight(1.0/60)
  var speed=foe.distance_to(e.p)*5.0
  print("ENEMY_MOVEMENT id=",kind," actual_speed=",speed)
  var want=float([140,88,110,92,88][[20,32,29,35,26].find(kind)]) if w.has_method("move_field") else float([117,70,88,88,88][[20,32,29,35,26].find(kind)])
  assert(absf(speed-want)<1.0)
  if w.has_method("move_field"):
   var walked=e.gait
   assert(e.moving and walked>0)
   e.stun=1
   w.fight(1.0/60)
   assert(not e.moving and e.gait==walked)
 var first=field_foe(29,foe)
 w.wild=[first,field_foe(29,foe-Vector2(7,0)),field_foe(29,foe-Vector2(14,0))]
 w.fight(1.0/60)
 var crowd_speed=first.p.distance_to(foe)*60.0
 print("CROWD_CHASE_SPEED ",crowd_speed)
 if w.has_method("move_field"):assert(crowd_speed<=111.0)
 print("NORMAL_MOVEMENT_AND_GAIT_OK")

func field_foe(kind,p):
 return {"k":"enemy","id":kind,"base":p,"p":p,"h":35,"hp":500,"max":500,"wait":10.0,"warn":0.0,"hit":0.0,"turn":0,"fire":false,"aim":Vector2.ZERO,"raid":0,"member":99,"lv":3}

func run():
 var w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.offline=true
 w.roll.seed=851
 w.menu=""
 stats(w)
 migration(w)
 movement(w)
 var tank=scenario(w,0,false)
 var dodge=scenario(w,0,true)
 var danger=scenario(w,20,false)
 if w.has_method("migrate_level_curve"):
  assert(tank.wave==2 and tank.lost>=85 and not tank.died)
  assert(dodge.wave==2 and dodge.lost<=26 and not dodge.died)
  assert(danger.died and danger.kills==0)
  print("CHALLENGE_AND_DODGE_ACCEPTANCE_OK")
 ranged_quest(w,false)
 ranged_quest(w,true)
 print("NORMAL_BALANCE_PROBE_DONE")
 w.queue_free()
 await process_frame
 quit()
