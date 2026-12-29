extends RefCounted

# Behavior moved from World; one explicit authoritative owner.
var world
const FALL_LIFE=0.56
const FALL_LIMIT=12
const NUMBER_LIMIT=24
var fallen=[]
# Cache only reused source-pose/size variants. No generated texture per individual kill.
var reaction_cache={}
var combat_labels=[]

func _init(owner):
 world=owner

func hurt(d):
 if world.inv>0:return
 if world.s.get("difficulty",0)==2:d=ceili(d*1.15)
 world.combat_time=3
 if world.protection>0:d=ceili(d*0.5)
 if world.has_path(6):d=ceili(d*0.75)
 if world.has_path(20):d=ceili(d*1.15)
 d=maxi(1,d-mini(int(d*0.55),world.bonus(1)+3*world.pts(2)+2*world.pts(16)))
 if world.active_specialization()==2:d=maxi(1,ceili(d*0.92))
 world.hp-=d
 world.inv=0.58
 world.sound(130)
 if world.game_audio!=null:world.game_audio.haptic(42,0.55)
 record_number(world.player,"-"+str(d),0.6,world.c_hero_height(),Vector2.LEFT,"hurt")
 if world.hp>0:world.player_hit_feedback()
 if world.hp<=0:
  world.audio_cue("death",3)
  var fee=world.death_fee()
  world.s.coin-=fee
  world.s.pot=max(2,world.s.pot)
  world.home()
  world.reset_enemies()
  world.say("Mina seni kurtardı. Tedavi: %d altın. Ganimetin sende."%fee if fee>0 else "Mina seni kurtardı. Ganimetin sende.")

func damage(e, d, school, token, basic, direction):
 world.combat_time=3
 d+=world.bonus(0)+2*world.pts(0)+4*world.pts(4)+3*world.pts(9)
 if world.has_path(5) and world.hp*2<world.cap():d+=8
 if world.has_path(10) and world.player.distance_to(e.p)>150:d+=8
 if world.has_path(13) and e.hp==e.get("max",e.hp):d+=20
 if world.has_path(18) and e.get("stun",0)>0:d+=9
 if world.rush>0:d+=12
 if world.specialized():
  if world.role==0 and world.combo==2 and token==world.swing_practice and token>0:d+=world.deep(0)*3
  if world.role==1 and e.p.distance_to(world.player)>180:d+=world.deep(0)*2
  if world.role==2 and e.get("stun",0)>0:d+=world.deep(0)*3
  if e.hp*3<=e.get("max",e.hp):d+=world.deep(2)*2
 if world.has_path(22) and e.get("stun",0)>0:world.hp=mini(world.cap(),world.hp+2)
 if world.has_path(23) and world.triad():d+=8
 if school==0:d+=world.practice_rank(0)-1
 # A charging Alageyik faces its marked target; flanking bypasses the horn guard.
 var guarded=e.id==12 and school==0 and e.warn>0 and e.p.direction_to(world.player).dot(e.p.direction_to(e.aim))>0.25
 if guarded:
  d=maxi(1,roundi(d*0.37))
  if e.get("guard_note",-1)!=e.turn:
   e.guard_note=e.turn
   world.say("Boynuz kalkanı: yandan vur!")
 if e.hp>0 and d>0:
  world.earn_practice(e,school,token)
  if basic and world.role==school and token>0:world.oath_hit(e,token)
 var previous_hp=e.hp
 e.hp-=d
 world.audio_cue("heavy" if e.hp<=0 or (school==0 and world.combo==2) else "impact",2)
 if e.has("vault") and e.get("elite",false) and previous_hp*2>e.max and e.hp>0 and e.hp*2<=e.max:
  world.say("Muhafız öfkelendi • İşaretli alandan kaç")
 # A ranged hit wakes scripted quest enemies beyond their idle radius.
 if not (e.has("roam") or e.has("raid") or e.has("warden")):e.alert=true
 e.hit=0.15
 var heavy=basic and school==0 and world.combo==2
 var lethal=previous_hp>0 and e.hp<=0
 if previous_hp>0 and d>0:
  var heading=direction.normalized() if direction.length_squared()>0.001 else world.player.direction_to(e.p)
  if heading==Vector2.ZERO:heading=world.facing
  e.hit_heading=heading
  e.hit_guard=guarded
  var visual_h=world.c_actor_height(e)
  record_number(e.p,("BLOK " if guarded else "")+str(d),0.62 if lethal else 0.55,visual_h,heading,"guard" if guarded else ("lethal" if lethal else ("heavy" if heavy else "hit")))
  world.impact_feedback(e,school,heavy,lethal,direction,guarded)
 world.hitstop=maxf(world.hitstop,0.060 if heavy or lethal else 0.045)
 world.strikes+=1
 if e.id!=12 and not (e.has("vault") and e.get("elite",false)):e.p=world.move_safe(e.p,world.player.direction_to(e.p)*9)
 if e.hp>0:return
 if lethal:remember_fall(e)
 world.audio_cue("fallen",2)
 if e.id in world.SPECIES:world.s.field_notes[e.id]=world.s.field_notes.get(e.id,0)+1
 if e.has("vault"):
  world.wild.erase(e)
  if world.wild.is_empty():world.wave_defeated()
  return
 if e.has("raid"):
  world.raid_kill(e)
  return
 if e.has("roam"):
  world.wild.erase(e)
  world.respawns[e.roam]=world.t+60
  var amount=18+e.lv*3
  var gap=world.level()-e.lv
  # Safe regions remain useful, but repeatedly farming gray foes is inefficient.
  if gap>=5:amount=maxi(3,int(amount*0.16))
  elif gap>=3:amount=maxi(4,int(amount*0.45))
  world.award_xp(amount)
  world.s.coin+=6+e.lv
  world.s.bad_luck=world.s.get("bad_luck",0)+1
  if world.roll.randf()<0.28 or world.s.bad_luck>=5:
   world.drop_at(e.p,e.lv,0)
   world.s.bad_luck=0
  if e.id==20:world.s.pot+=1
  elif e.id==26:world.s.ore+=1
  else:world.s.leaf+=1
  world.say("Yaban avı   +"+str(amount)+" TP   +"+str(6+e.lv)+" altın")
  world.save()
  return
 if e.has("warden"):
  world.wild.erase(e)
  if e.warden not in world.s.marks:
   world.s.marks.append(e.warden)
   world.award_xp(65)
   world.reward_item(world.roll_item(e.lv,2))
   world.s.coin+=35
   world.hp=world.cap()
   world.s.pot+=1
   world.say(world.NAMES[e.warden]+" mührü   •   +65 TP   •   +1 iksir")
   if world.s.marks.size()==6:
    world.s.coin+=300
    world.say("Altı mühür birleşti. +300 altın")
   world.save()
  return
 world.foes.erase(e)
 if e.has("hunt_slot"):
  if e.hunt_slot in world.s.hunt_done:return
  world.s.hunt_done.append(e.hunt_slot)
 if e.id==12:world.reward_item(world.roll_item(3,1))
 var before=world.cap()
 world.award_xp(120 if e.id==12 else 25)
 if e.id==8:world.s.ore+=1
 world.s.coin+=50 if e.id==12 else 8
 if world.cap()>before:world.hp=world.cap()
 if world.foes.is_empty():
  world.s.q=4 if e.id==12 else 2
  world.advance_training()
  world.shots.clear()
  world.menu="loot"
  world.held=-1
  world.target=Vector2.ZERO
 world.save()

func action(i):
 if world.aim_id>=0:
  if i==0 or i==2 or i==7:return
  if i!=3:world.clear_aim()
 if world.menu!="":return
 if i==0 and world.cooldown<=0 and world.dash<=0:
  world.onboarding_complete(1)
  world.swing_practice=world.new_practice_token()
  world.combo=(world.combo+1)%3 if world.chain>0 else 0
  world.chain=0.91
  world.swing=0.32
  world.cooldown=0.49 if world.combo==2 else 0.36
  var e=world.closest()
  if e and e.p!=world.player and world.player.distance_to(e.p)<(131 if world.role==0 else 380):world.facing=world.player.direction_to(e.p)
  if world.role!=0:world.cooldown=(0.33 if world.learned(0)==2 else 0.43) if world.role==1 else 0.61
  if world.has_path(12):world.cooldown*=0.88
  if world.role==1:world.cooldown*=1.0-world.deep(1)*0.025-world.set_rank()*0.04
  if world.role==1:world.cooldown*=1.0-0.02*(world.practice_rank(1)-1)
  world.sound(465)
 if i==1 and world.evade<=0:
  world.onboarding_complete(2)
  world.dash=0.16
  world.inv=0.34+0.14*world.pts(11)
  world.evade=world.evade_time()
  if world.has_path(21):world.rush=2.0
  if world.oath_active(0,2):
   world.protection=maxf(world.protection,1.4)
   world.fx("ring",world.player,104,0.24,0)
  world.sound(610)
 if i==2 and world.vortex<=0:world.cast_skill(false)
 if i==7 and world.ultimate<=0:world.cast_skill(true)
 if i==3 and world.s.pot>0 and world.hp<world.cap():
  world.hp=min(world.cap(),world.hp+60+25*world.pts(15))
  world.s.pot-=1
  world.save()
  world.sound(770)
 if i==4:world.interact()
 if i==5:world.open_pack()

func move_field(e, delta):
 var prior=e.p
 var parts=maxi(1,ceili(delta.length()/4.0))
 for i in parts:e.p=world.move_safe(e.p,delta/parts)
 var distance=e.p.distance_to(prior)
 e.moving=distance>0.01
 if e.moving:e.gait=e.get("gait",0.0)+distance/(19.0 if e.id==20 else 15.0)

# Only the six actual seal towns gain civilian protection after their own warden's
# mark is earned. A pre-clear warden, another town, and every dungeon stay unchanged.
func post_clear_city_safe()->bool:
 if world.vault>=0:return false
 for i in world.PLACES.size():
  if i not in world.s.marks:continue
  var city=world.CITIES.find(world.PLACES[i])
  if city>=0 and world.city_inside(city):return true
 return false

func fight(dt):
 var chasing=0
 var peace=world.player.distance_to(Vector2(1100,900))<735 or world.player.distance_to(world.RING[6])<360 or post_clear_city_safe()
 for e in world.foes+world.wild:
  e.hit-=dt
  if world.root_keeper(e):e.root_burst=maxf(0.0,e.get("root_burst",0.0)-dt)
  e.moving=false
  if e.get("stun",0)>0:
   e.stun-=dt
   continue
  var d=world.player.distance_to(e.p)
  var boss=e.id==12
  var bat=e.id in [10,32]
  var leader=e.get("elite",false)
  var champion=leader or e.has("warden")
  var field_enemy=e.has("roam") or e.has("raid") or e.has("warden")
  var ranged=bat or (field_enemy and e.id==26)
  var rage=(boss or champion) and e.hp<e.max*0.5
  if e.has("warden"):
   if d>308:
    var dest=e.base+Vector2(43*sin(world.t*1.25),12*sin(world.t*2.5))
    e.left=dest.x<e.p.x
    world.move_field(e,e.p.direction_to(dest)*minf(60*dt,e.p.distance_to(dest)))
    e.warn=0
    continue
  elif e.has("roam") or e.has("raid"):
   if world.vault<0 and (d>(350 if e.has("raid") else (280 if ranged else 220)) or peace or (chasing>=3 and e.warn<=0) or e.base.distance_to(world.player)>(460 if e.has("raid") else 345)):
    var phase=world.t*0.85+e.base.x*0.07
    var dest=e.base+Vector2(68*sin(phase),35*cos(1.6*phase))
    e.left=dest.x<e.p.x
    var patrol_speed=72 if e.id==20 else (51 if e.id==35 else 58)
    world.move_field(e,e.p.direction_to(dest)*minf(patrol_speed*dt,e.p.distance_to(dest)))
    e.warn=0
    continue
   e.left=world.player.x<e.p.x
   chasing+=1
  elif d>(540 if e.get("alert",false) else 430) or world.player.x<1900:continue
  e.wait-=dt*(1.0+minf(0.38,0.027*(e.get("lv",1)-1)) if field_enemy else 1.0)
  if e.warn>0:
   e.warn-=dt
   if e.warn<=0:
    if e.fire:
     var number=(14 if rage else 9) if boss else ((8 if rage else 5) if champion else (3 if ranged and field_enemy else 1))
     if world.root_keeper(e):number=int(e.get("root_shot_count",5))
     for k in number:
      var root_shot=world.root_keeper(e)
      var arc=world.root_fan_angle(k,number) if root_shot else (TAU*k/number if boss or champion else (k-(number-1)/2.0)*0.18)
      var speed=(240 if champion else 215) if field_enemy else (204 if boss or bat else 185)
      var direction=e.p.direction_to(e.aim)
      if root_shot and direction==Vector2.ZERO:direction=Vector2.DOWN
      var shot=[e.p,direction.rotated(arc)*speed,2.4,world.strike_power(e,13 if boss else 12)]
      if root_shot:shot.append("root")
      world.shots.append(shot)
    else:
     if world.root_keeper(e):
      e.root_burst=0.20
      e.root_burst_at=e.aim
      e.root_burst_radius=e.radius
     if world.player.distance_to(e.aim)<e.radius and not post_clear_city_safe():world.hurt(world.strike_power(e,34 if boss else (23 if e.id==35 else 14)))
    e.wait=(0.8 if rage else 1.10) if champion else ((0.96 if e.get("lv",1)>=5 else 1.14) if field_enemy else (0.66 if rage else (1.26 if boss else 1.16)))
  elif e.wait<=0 and d<((252 if boss else 238) if boss or ranged else (112 if champion else 51)):
   e.turn+=1
   e.fire=(champion and e.turn%2==0) or (ranged and not champion) or (boss and (d>128 or e.turn%2==0))
   e.aim=world.player
   e.radius=(98 if rage else 80) if boss else (49 if field_enemy else 41)
   if champion:e.radius=83 if rage else 68
   e.warn=(0.84 if champion else (0.76 if e.id==35 else 0.60)) if field_enemy else (0.82 if boss else (0.74 if e.id==35 else 0.51))
   # Keeper alternates a locked radial root eruption and an aimed thorn fan, also in rage.
   if world.root_keeper(e):
    e.fire=e.turn%2==0
    e.root_shot_count=8 if rage else 5
    e.radius=83 if rage else 68
    e.warn=0.84
   # Other vaults retain their previous attack schedule unchanged.
   elif e.has("vault") and champion and rage and e.turn%3==0:
    if world.vault in [0,2,4,6]:
     e.fire=false
     e.radius=111 if world.vault!=2 else 98
     e.warn=0.90
    else:
     e.fire=true
     e.radius=83
     e.warn=0.76
   if boss and rage and e.turn%3==0:
    e.fire=false
    e.radius=104
    e.warn=0.92
  elif d>(138 if ranged else (56 if boss else 36)):
   var pursuit=(88 if ranged else (140 if e.id==20 else (92 if e.id==35 else 110))) if field_enemy else (86 if bat else (126 if boss else 112))
   var velocity=e.p.direction_to(world.player)*pursuit
   if field_enemy:
    var separation=Vector2.ZERO
    for other in world.wild:
     var gap=e.p.distance_to(other.p)
     if other!=e and gap<31:separation+=other.p.direction_to(e.p)*(1.0-gap/31)*pursuit
    # Neighbor avoidance bends the chase instead of accelerating a dense group.
    velocity=(velocity+separation.limit_length(pursuit*0.4)).limit_length(pursuit)
   world.move_field(e,velocity*dt)
 for a in world.shots.duplicate():
  var start=a[0]
  a[0]+=a[1]*dt
  a[2]-=dt
  var stop=world.projectile_barrier(start,a[0])
  # Preserve the old endpoint-based hit check on clear shots. When solid cover
  # interrupts a tick, never hit a player whose center is on its far side.
  var contact=a[0] if stop>1.0 else Geometry2D.get_closest_point_to_segment(world.player,start,start.lerp(a[0],stop))
  var before_cover=stop>1.0 or (stop>0.0 and (world.player-start).dot(a[0]-start)<stop*start.distance_squared_to(a[0]))
  if before_cover and contact.distance_to(world.player)<15 and world.projectile_barrier(contact,world.player)>1.0:
   world.shots.erase(a)
   if not post_clear_city_safe():world.hurt(a[3])
  elif stop<=1.0 or a[2]<0:world.shots.erase(a)

func game(dt, v, attacking):
 if world.menu!="":return
 if world.hitstop>0:
  world.hitstop-=dt
  return
 tick_visual(dt)
 world.aim_tick(dt)
 world.bell_echo=maxf(0,world.bell_echo-dt)
 if world.vault<0:world.life_step(dt)
 world.life-=dt
 world.update_fx(dt)
 if world.menu!="":return
 if world.vault<0:
  world.update_cells()
  world.explore(dt)
 else:world.room_step(dt)
 world.cooldown-=dt
 world.chain-=dt
 world.evade-=dt
 world.dash-=dt
 world.pulse-=dt
 world.vortex-=dt
 world.inv-=dt
 var old=world.swing
 world.swing-=dt
 if old>0.225 and world.swing<=0.225 and world.role!=0:
  world.fire(world.facing,world.basic_power(),world.learned(0)==1 or world.oath_active(1,2),world.role,world.swing_practice)
  world.bolts.back().basic=true
  if world.oath_active(1,1):
   world.arrow_cycle=(world.arrow_cycle+1)%3
   if world.arrow_cycle==0:
    world.fire(world.facing,roundi(world.basic_power()*0.65),false,1,world.swing_practice)
    world.bolts.back().p-=world.facing*38
    world.bolts.back().left+=38
    world.bolts.back().echo=true
 if old>0.225 and world.swing<=0.225 and world.role==0:
  for e in world.foes.duplicate()+world.wild.duplicate():
   if world.player.distance_to(e.p)<(88 if e.id==12 else 68) and (world.combo==2 or world.facing.dot(world.player.direction_to(e.p))>=-0.16) and world.projectile_barrier(world.player,e.p)>1.0:
    world.damage(e,roundi(world.basic_power()*(1.85 if world.combo==2 else 1.0)),0,world.swing_practice,true)
    if world.learned(0)==2:world.hp=min(world.cap(),world.hp+3)
    if world.s.blade==1:world.hp=min(world.cap(),world.hp+4)
 if v.length()>0:
  world.target=Vector2.ZERO
 elif world.target!=Vector2.ZERO:
  if world.target.distance_to(world.player)<5:world.target=Vector2.ZERO
  else:v=world.player.direction_to(world.target)
 world.moving=v.length()>0.1
 if world.aim_id<0 and world.moving and world.swing<=0 and world.dash<=0:world.facing=v.normalized()
 var direction=world.facing if world.dash>0 else v.normalized()
 var speed=(570*1.06 if world.active_specialization()==1 else 570.0) if world.dash>0 else (107 if world.swing>0 else 188)
 var running=world.sprint and world.swing<=0 and world.dash<=0 and world.aim_id<0
 if running:speed=292*(1.08 if world.equipped_trait()==1 and world.at_rest() else 1.0)
 if world.aim_id>=0:speed=136
 if world.dash<=0:speed*=1.0+0.08*world.pts(7)-0.1*world.pts(6)
 var delta=direction*speed*dt
 var times=max(1,ceili(delta.length()/4))
 var start=world.player
 var station=world.local_stop() if times>0 else -1
 for i in times:
  var next_pos=world.move_safe(world.player,delta/times)
  if station>0:
   var stall=Rect2(world.counter_pos(station)-Vector2(69,28),Vector2(138,31))
   if stall.has_point(next_pos) and not stall.has_point(world.player):
    if not stall.has_point(Vector2(next_pos.x,world.player.y)):next_pos.y=world.player.y
    elif not stall.has_point(Vector2(world.player.x,next_pos.y)):next_pos.x=world.player.x
    else:next_pos=world.player
  world.player=next_pos
 world.moving=start!=world.player
 if world.s.get("onboarding",4)==0 and world.moving and world.dash<=0:
  world.onboarding_distance+=start.distance_to(world.player)
  if world.onboarding_distance>=72.0:world.onboarding_complete(0)
 world.step_time+=start.distance_to(world.player)/(22.0 if running else 16.0)
 # Advance the eight authored frame cycle by actual displacement. Two foot contacts
 # per loop match the existing 48/39 px audio spacing; no physics or timers changed.
 world.gait_phase=fposmod(world.gait_phase+start.distance_to(world.player)/(96.0 if running else 78.0),1.0)
 world.footstep(start.distance_to(world.player),running)
 if attacking:world.action(0)
 if world.menu=="":world.fight(dt)
 for a in world.effects.duplicate():
  a[2]-=dt
  if a[2]<=0:world.effects.erase(a)
 var desired=world.player-Vector2(0,18)+world.facing*(5 if world.moving else 0)
 world.camera.position=world.camera.position.lerp(desired,1.0-exp(-dt*23))
 world.camera.position=world.room_center if world.vault>=0 else world.camera.position.round()

func fx(kind, p, size, duration, source):
 world.particles.append([kind+str(world.role if source<0 else source)+"_",p,size,duration,duration])

func trim_contacts():
 var count=0
 for a in world.particles:
  if a.size()>5:count+=1
 if count<20:return
 for a in world.particles:
  if a.size()>5:
   world.particles.erase(a)
   return

func impact_feedback(e, school, heavy, lethal, direction, guarded=false):
 trim_contacts()
 var actual=world.role if school<0 else school
 var heading=direction.normalized() if direction.length_squared()>0.001 else world.player.direction_to(e.p)
 if heading==Vector2.ZERO:heading=world.facing
 var center=e.p-Vector2(0,maxi(12,mini(38,roundi(e.h*0.44))))
 if world.art_manual_v27 and world.root_keeper(e):center=e.p-Vector2(0,roundi(world.c_actor_height(e)*0.44))
 world.fx("hit",center,56 if heavy or lethal else 44,0.23,actual)
 world.particles.back().append([actual,posmod(roundi(heading.angle()*8/TAU),8),heavy,lethal,guarded])

func player_hit_feedback():
 trim_contacts()
 world.fx("hit",world.player-Vector2(0,17),34,0.18,0)
 world.particles.back().append([3,0,false,false])

func pixel_streak(im, a, b, tone, width):
 var steps=maxi(1,ceili(a.distance_to(b)))
 for i in steps+1:
  var p=Vector2i(a.lerp(b,float(i)/steps).round())
  var rect=Rect2i(p,Vector2i(width,width)).intersection(Rect2i(0,0,im.get_width(),im.get_height()))
  if rect.has_area():im.fill_rect(rect,tone)

func contact_texture(style, heading, heavy, lethal, phase):
 var key=Vector4i(style,heading,phase,int(heavy)+2*int(lethal))
 if world.contact_textures.has(key):return world.contact_textures[key]
 var im=Image.create_empty(40,40,false,Image.FORMAT_RGBA8)
 var middle=Vector2(20,20)
 var forward=Vector2.from_angle(TAU*heading/8.0)
 var cross=forward.orthogonal()
 var light=Color(["fff0b1","e0ffea","e2fcff","ffd3bc"][style])
 var vivid=Color(["ffad52","74dbab","70d9ff","f26c68"][style])
 var shade=Color(["9b5e38","387f6f","4e7ec7","9f3d55"][style])
 var extent=5+phase*2+(3 if heavy else 0)+(3 if lethal else 0)
 if style==0:
  # The curved sword cut is a double warm-white streak, normal to attack heading.
  var a=middle-forward*3-cross*extent
  var b=middle+forward*3
  var c=middle-forward*3+cross*extent
  if phase<=2:
   world.pixel_streak(im,a,b,vivid,2 if heavy else 1)
   world.pixel_streak(im,b,c,vivid,2 if heavy else 1)
   world.pixel_streak(im,a+forward,b+forward,light)
   world.pixel_streak(im,b+forward,c+forward,light)
 elif style==1:
  # Arrow impact follows the actual bolt vector, not the current hero facing.
  for i in [-1,0,1]:
   var point=middle+cross*i*(3+phase)+forward*(phase+1)
   world.pixel_streak(im,point-forward*2,point+forward*(extent if i==0 else extent*0.55),light if i==0 else vivid)
 elif style==2:
  # Frost contact has an angular, outward-opening crystalline silhouette.
  for i in 5:
   var ray=forward.rotated((i-2)*PI/4)
   var p=middle+ray*(4+phase*2)
   world.pixel_streak(im,p-ray*2,p+ray*(extent*0.5),vivid,1)
   if phase<3:world.pixel_streak(im,p,p+ray.orthogonal()*3,light)
 else:
  # Red grain indicates a received hit, distinct from all outgoing skills.
  for i in 5:
   var ray=Vector2.from_angle(i*TAU/5)
   var p=middle+ray*(5+phase*2)
   world.pixel_streak(im,p,p+ray*4,vivid)
 # Sparse directional trailing sparks. Finishing hits fan wider and resolve gold.
 var spokes=8 if heavy or lethal else (5 if style==0 or style==2 else 3)
 for i in spokes:
  var ray=forward.rotated((i-(spokes-1)/2.0)*0.56 if style==1 else i*TAU/spokes)
  var point=middle+ray*(extent+1+phase*2)
  var tone=light if phase<=1 and i%2==0 else vivid if phase<3 else shade
  if lethal and i%2==0:tone=Color("ffe095") if phase<3 else Color("aa6c38")
  world.pixel_streak(im,point,point+ray*(3 if heavy or lethal else 1),tone)
 if lethal:
  # A short four-corner broken ring, rather than a persistent screen overlay.
  var r=8+phase*3
  var gold=Color("ffdc88") if phase<3 else Color("ac7543")
  for x in [-1,1]:
   for y in [-1,1]:
    var p=middle+Vector2(x*r,y*r)
    world.pixel_streak(im,p,p+Vector2(-x*4,0),gold)
    world.pixel_streak(im,p,p+Vector2(0,-y*4),gold)
 if phase==0:
  world.pixel_streak(im,middle-Vector2(1,1),middle+Vector2(1,1),light,2)
 world.contact_textures[key]=ImageTexture.create_from_image(im)
 return world.contact_textures[key]

func paint_contact(a):
 var hit=a[5]
 var phase=clampi(int(4*(1-a[3]/a[4])),0,3)
 if hit.size()>4 and hit[4]:
  # A blocked but damaging contact is a cool glancing diamond, not a full hit bloom.
  var heading=Vector2.from_angle(hit[1]*TAU/8.0)
  var center:Vector2=a[1]
  var cross=heading.orthogonal()
  var radius=12+phase*3
  for sign_value in [-1,1]:
   var p=center+cross*radius*sign_value
   world.bar(p-Vector2(2,2),4,4,"9bd8f0")
   if not world.reduced_fx:world.bar(p-heading*(5+phase*2),4,2,"e9f9fa")
  return
 if hit[0]!=3:
  # Keep a restrained original hit core; added particles do not blanket the target.
  var f=clampi(int(12*(1-a[3]/a[4])),0,11)
  var size=int(a[2])
  if world.reduced_fx:size=32 if not hit[2] and not hit[3] else 40
  world.put(a[0]+str(f),a[1]+Vector2(0,size/2.0),size,false,size)
 if world.reduced_fx:
  if hit[0]==3 and phase<2:world.bar(a[1]-Vector2(2,2),4,4,"f26c68")
  return
 world.put(world.contact_texture(hit[0],hit[1],hit[2],hit[3],phase),a[1]+Vector2(0,40),80,false,80)

# Presentation-only: no changes to physical e.p, collision, HP, or save data.
func hit_offset(e):
 if e.get("hit",0.0)<=0 or not e.has("hit_heading"):return Vector2.ZERO
 var strength=clampf(e.hit/0.15,0.0,1.0)
 return (Vector2(e.hit_heading)*strength*strength*(2 if e.get("hit_guard",false) or world.reduced_fx else 8)).snapped(Vector2(2,2))

func visual_source(key,h,w,mode,phase,pilot=false):
 var identifier="%s:%d:%d:%s:%d"%[key,h,w,mode,phase]+("_v23" if pilot else "")
 if reaction_cache.has(identifier):return reaction_cache[identifier]
 var source=world.tex(key)
 var native_keeper=key.begins_with("v26Keeper")
 var image=world.baked(key,source,w,h,pilot,world.solid_art(key)).get_image().duplicate() if not native_keeper and (world.solid_art(key) or pilot) else source.get_image().duplicate()
 image.convert(Image.FORMAT_RGBA8)
 if image.get_size()!=Vector2i(w/2,h/2):image.resize(w/2,h/2,Image.INTERPOLATE_NEAREST)
 var height=h
 if mode=="fall":
  height=world.grid_size(h*[1.0,0.76,0.48,0.28][phase])
  image.resize(w/2,height/2,Image.INTERPOLATE_NEAREST)
 var bytes=image.get_data()
 var pixel_width=image.get_width()
 for i in range(0,bytes.size(),4):
  if bytes[i+3]<100:
   bytes[i+3]=0
   continue
  var x=int(i/4)%pixel_width
  var y=int(i/4)/pixel_width
  if mode=="fall":
   # Collapse towards the feet and erode alpha in stable pixel clusters, no blood/dismemberment.
   if phase>=2 and posmod(x*11+int(y)*7+int(x/3)*13,11)<(3 if phase==2 else 8):
    bytes[i+3]=0
    continue
   for channel in 3:bytes[i+channel]=clampi(roundi(bytes[i+channel]*(1.0-0.13*phase)),0,255) if pilot else clampi(roundi(bytes[i+channel]*(1.0-0.13*phase)/8.0)*8,0,255)
  else:
   # Lift material value rather than replacing the actor with a white silhouette.
   var hi=maxi(bytes[i],maxi(bytes[i+1],bytes[i+2]))
   var gain=58 if mode=="flash" else 26
   if hi<70:gain=mini(gain,24)
   for channel in 3:
    var add=gain if mode=="flash" else (12 if channel==0 else gain)
    bytes[i+channel]=clampi(bytes[i+channel]+add,0,255) if pilot else clampi(roundi((bytes[i+channel]+add)/8.0)*8,0,255)
  bytes[i+3]=255
 if pilot:bytes=world._art_pilot.remap(bytes,image.get_width(),image.get_height(),"rootKeeper"+key.trim_prefix("v26Keeper") if native_keeper else key,false)
 var tex=ImageTexture.create_from_image(Image.create_from_data(image.get_width(),image.get_height(),false,Image.FORMAT_RGBA8,bytes))
 # 64 small, source-pose variants maximum; leaving the cache does not remove active render textures.
 if reaction_cache.size()>=64:reaction_cache.erase(reaction_cache.keys()[0])
 reaction_cache[identifier]=tex
 return tex

func flash_enemy(e,v,body):
 # One contact beat, softer when effects are reduced. Overlay uses the same posed sprite.
 if not e.has("hit_heading") or e.hit<(0.105 if world.reduced_fx else 0.075):return
 var h=int(v.h);var w=int(v.w)
 var tex=visual_source(v.key,h,w,"guard" if e.get("hit_guard",false) else "flash",0,world.art_v23_at(e.p))
 world.put(tex,body,h,v.flip,w)

func remember_fall(e):
 var visual=world.enemy_visual(e)
 var p:Vector2=e.p
 # Bats drop to the ground during collapse; all others keep their actual contact foot.
 if fallen.size()>=FALL_LIMIT:fallen.pop_front()
 fallen.append({"k":"fallen","p":p,"h":visual.h,"v":visual,"life":FALL_LIFE,"scene":world.vault,"room":world.room_stage,"heading":e.get("hit_heading",Vector2.RIGHT),"bat":e.id==10,"boss":e.id==12 or e.get("elite",false) or e.has("warden")})

func active_falls():
 var result=[]
 for a in fallen:
  if a.scene!=world.vault or (a.scene>=0 and a.room!=world.room_stage):continue
  if abs(a.p.x-world.camera.position.x)>world.view_size.x/2+100 or abs(a.p.y-world.camera.position.y)>world.view_size.y/2+100:continue
  result.append(a)
 return result

func paint_fall(a):
 var progress=clampf(1-a.life/FALL_LIFE,0.0,0.999)
 var phase=clampi(int(progress*4),0,3)
 var v=a.v
 var h=world.grid_size(v.h*[1.0,0.76,0.48,0.28][phase])
 var p:Vector2=a.p+Vector2(a.heading)*minf(progress*12,6)
 if a.bat:p.y-=roundi(16*(1-progress))
 var tex=visual_source(v.key,v.h,v.w,"fall",phase,world.art_v23_at(a.p))
 world.put(tex,p,h,v.flip,v.w)
 if phase>=1 and not world.reduced_fx:
  for i in (6 if a.boss else 3):
   var side=Vector2.from_angle(i*TAU/(6 if a.boss else 3))
   var q=p+side*(5+progress*18)-Vector2(0,5+progress*12)
   world.bar(q,4 if a.boss and phase<3 else 2,2,"c4a278" if phase<3 else "887259")

func clear_visual():
 fallen.clear()
 combat_labels.clear()
 for a in world.effects.duplicate():
  if a.size()>3:world.effects.erase(a)

func tick_visual(dt):
 for a in fallen.duplicate():
  a.life-=dt
  if a.life<=0:fallen.erase(a)

func record_number(p,amount,lifetime,h,heading,style):
 # First three fields retained for old QA and timers; metadata is transient only.
 if world.effects.size()>=NUMBER_LIMIT:world.effects.pop_front()
 world.effects.append([p,amount,lifetime,{"h":h,"heading":heading,"style":style,"duration":lifetime}])

# Level badge belongs to the health bar, not the independent floating damage lane.
# Five native rows, no glyph atlas or fuzzy resize; readable at the mobile base resolution.
const LEVEL_DIGITS=["111101101101111","010110010010111","111001111100111","111001111001111","101101111001001","111100111001111","111100111101111","111001010010010","111101111101111","111101111001111"]
func paint_level_badge(level_value,at):
 var message=str(clampi(level_value,1,99))
 var width=message.length()*8+4
 world.bar(at,width,14,"21182a")
 for j in message.length():
  var pixels=LEVEL_DIGITS[int(message[j])]
  for i in 15:
   if pixels[i]=="1":world.bar(at+Vector2(2+j*8+(i%3)*2,2+int(i/3)*2),2,2,"f1e5ca")

func number_width(message):
 var w=0
 for ch in message:w+=world.widths.get(ch,6)
 return maxi(14,w)

func layout_numbers():
 combat_labels.clear()
 var blocked=[Rect2(world.player-Vector2(48,world.c_hero_height()+26),Vector2(96,32))]
 # Existing names and quest/level labels reserve their actual text spans.
 for entry in world.labels:
  var width=number_width(entry[0])
  blocked.append(Rect2(entry[1]-Vector2(width*0.5+6,18),Vector2(width+12,36)))
 for e in world.foes+world.wild:
  var h=world.c_actor_height(e)
  blocked.append(Rect2(e.p-Vector2(41,h+18+(16 if e.id==10 else 0)),Vector2(102,24)))
 for a in world.effects:
  if a.size()<4:continue
  var meta=a[3]
  var width=number_width(a[1])+12
  var age=1.0-a[2]/meta.duration
  var base:Vector2=a[0]-Vector2(0,meta.h*0.56+age*20)
  var sign_value=1 if meta.heading.x>=0 else -1
  var gap=meta.h*0.32+width*0.5+13
  var found=false
  for lane in range(8):
   var direction=sign_value if lane%2==0 else -sign_value
   var lane_y=int(lane/2)
   var at=base+Vector2(direction*(gap+maxi(0,lane_y-1)*12),(-1 if lane_y%2 else 1)*ceili(lane_y/2.0)*30)
   var rect=Rect2(at-Vector2(width/2.0,13),Vector2(width,26))
   if rect.position.x<world.frame_origin.x+12 or rect.end.x>world.frame_origin.x+world.frame_size.x-12:continue
   if rect.position.y<world.frame_origin.y+12 or rect.end.y>world.frame_origin.y+world.frame_size.y-12:continue
   var clear=true
   for b in blocked:
    if rect.grow(4).intersects(b):
     clear=false
     break
   if not clear:continue
   blocked.append(rect.grow(3))
   combat_labels.append([a[1],at,meta.style,rect])
   found=true
   break
  # If crowded, keep the most readable older/nearby numbers rather than cover HP or another number.
  if not found:continue

func draw_numbers():
 for entry in combat_labels:
  var style=entry[2]
  var rect:Rect2=entry[3]
  world.bar(rect.position,roundi(rect.size.x),roundi(rect.size.y),"211928")
  world.bar(rect.position,roundi(rect.size.x),2,"83bfd2" if style=="guard" else ("e9ba75" if style in ["lethal","heavy"] else ("d76c65" if style=="hurt" else "a99c89")))
  world.write_ui(entry[0],entry[1],1 if style in ["lethal","heavy"] else (2 if style=="hurt" else (3 if style=="guard" else 0)))

func aim_point(reach):
 var e=world.closest()
 if e and world.player.distance_to(e.p)<=reach:return e.p
 return world.player+world.facing*reach

func cast_skill(big, manual, charged):
 if not world.skill_ready(2 if big else 1):
  var reason=world.skill_blocked(world.family(2 if big else 1),2 if big else 1)
  world.say(reason if reason!="" else "Yol ağacından beceriyi öğren.")
  return
 var school=world.family(2 if big else 1)
 var token=world.new_practice_token()
 world.cast_school=school
 var point=world.aim_point(174 if school==0 else 350) if manual==null else manual
 var multiplier=1+0.30*charged
 if point!=world.player:world.facing=world.player.direction_to(point)
 world.pose=0.35
 world.sound([345,760,1050][school])
 var power=(world.level()-1)*4+5*world.pts(17)+15*world.pts(20)+(5*world.set_rank() if school==2 else 0)
 if big:
  world.ultimate=world.ult_time()
  var radius=world.skill_radius()
  var wait=[0.38,0.58,0.78][school]
  var count_hits=3 if school==1 else 1
  if world.learned(2)==1:count_hits+=1
  for i in count_hits:
   var strength=[78,34,112][school]+power
   if world.learned(2)==2:strength+=[35,0,50][school]
   if i>0 and school!=1:strength=(40 if school==0 else 60)+5*world.pts(17)+15*world.pts(20)
   world.delayed.append([point,wait+i*0.32,radius,roundi(strength*multiplier),wait+i*0.32,true,school,token])
  world.fx("mark",point,radius*2.25,wait,school)
 elif school==1:
  world.vortex=world.special_time()
  var span=3 if world.learned(1)==1 else 2
  for j in range(-span,span+1):world.fire(world.facing.rotated(j*0.19),roundi((35+power+(10 if world.learned(1)==2 else 0))*multiplier),true,school,token)
 else:
  world.vortex=world.special_time()
  var radius=157 if school==0 else 177
  if school==0 and world.learned(1)==1:radius=204

  if school==2 and world.learned(1)==2:world.protection=2.0
  world.fx("mark",world.player,2.15*radius,0.14,school)
  world.delayed.append([world.player,0.14,radius,(54 if school==0 else 42)+power,0.14,false,school,token])

func fire(direction, amount, pierces, source, token):
 var v=direction.normalized() if direction!=Vector2.ZERO else Vector2.RIGHT
 world.bolts.append({"school":world.role if source<0 else source,"p":world.player+v*9,"v":v,"left":385.0,"damage":amount,"pierce":pierces,"seen":[],"practice":token})

func update_fx(dt):
 world.rush=maxf(0,world.rush-dt)
 world.protection=maxf(0,world.protection-dt)
 world.note_left-=dt
 world.rank_notice_left-=dt
 world.combat_time-=dt
 world.pose-=dt
 world.ultimate-=dt
 for a in world.particles.duplicate():
  a[3]-=dt
  if a[3]<=0:world.particles.erase(a)
 for a in world.delayed.duplicate():
  a[1]-=dt
  if a[1]>0:continue
  world.delayed.erase(a)
  world.fx("burst" if a[5] else "ring",a[0],a[2]*2.35,0.48,a[6])
  world.sound([129,520,260][a[6]])
  for e in world.foes.duplicate()+world.wild.duplicate():
   if e.p.distance_to(a[0])>a[2]:continue
   if (a[6]==2 and not a[5]) or (a[6]==0 and a[5]):
    e.stun=0.45 if e.id==12 or e.has("warden") or (e.has("vault") and e.get("elite",false)) else ((2.8 if world.learned(1)==1 else 1.8)+0.10*(world.practice_rank(2)-1) if a[6]==2 else 1.1)
    e.warn=0
   world.damage(e,a[3],a[6],a[7],false,a[0].direction_to(e.p))
 for b in world.bolts.duplicate():
  var adv=dt*(610 if b.school==1 else 495)
  var start=b.p
  b.p+=adv*b.v
  b.left-=adv
  var stop=world.projectile_barrier(start,b.p)
  if stop==0.0:
   world.bolts.erase(b)
   continue
  var reachable=start.lerp(b.p,minf(stop,1.0))
  var travel=reachable-start
  var travel_length=travel.length()
  var heading=travel/travel_length if travel_length>0.000001 else b.v
  var contacts=[]
  for e in world.foes.duplicate()+world.wild.duplicate():
   if e in b.seen:continue
   if stop<=1.0 and (e.p-start).dot(b.p-start)>=stop*start.distance_squared_to(b.p):continue
   var contact=Geometry2D.get_closest_point_to_segment(e.p,start,reachable)
   var radius=34.0 if e.id==12 else 21.0
   if contact.distance_to(e.p)>radius:continue
   if world.projectile_barrier(contact,e.p)<=1.0:continue
   # Circle entry along the swept segment, not insertion order of enemy dictionaries.
   var offset=e.p-start
   var projected=offset.dot(heading)
   var perpendicular_sq=maxf(0.0,offset.length_squared()-projected*projected)
   var entry=clampf(projected-sqrt(maxf(0.0,radius*radius-perpendicular_sq)),0.0,travel_length)
   contacts.append([entry,offset.length_squared(),contacts.size(),e])
  contacts.sort_custom(func(a,b):
   if a[0]!=b[0]:return a[0]<b[0]
   if not is_equal_approx(a[1],b[1]):return a[1]<b[1]
   return a[2]<b[2])
  for candidate in contacts:
   var e=candidate[3]
   if not (e in world.foes or e in world.wild):continue
   b.seen.append(e)
   var impact=b.damage
   if world.oath_active(1,2) and b.get("basic",false) and b.seen.size()>1:impact+=roundi(b.damage*0.25)
   # One fan volley hurts a large boss once at full strength; overlapping shafts glance off.
   # Basic shots have independent tokens, so this does not nerf regular archer attacks.
   if e.id==12 and b.school==1 and b.practice>0:
    if e.get("last_arrow_practice",-1)==b.practice:impact=roundi(impact*0.55)
    else:e.last_arrow_practice=b.practice
   if b.get("echo",false):
    impact=maxi(1,impact-int(world.bonus(0)*0.35))
    world.fx("hit",e.p,46,0.24,1)
   world.damage(e,impact,b.school,b.practice,b.get("basic",false),b.v)
   if world.s.blade==1:world.hp=min(world.cap(),world.hp+4)
   if not b.pierce:
    b.left=0
    break
  if stop<=1.0 or b.left<=0:world.bolts.erase(b)

func draw_fx():
 if world.protection>0:
  for i in 12:
   var angle=i*TAU/12+world.t*3
   world.put("bolt2",world.player+Vector2(33*cos(angle),30*sin(angle)-5),19)
 for a in world.particles:
  if a.size()>5:
   world.paint_contact(a)
   continue
  var f=clampi(int(12*(1-a[3]/a[4])),0,11)
  var height=int(a[2]*(1 if a[0].begins_with("hit") else 0.73))
  world.put(a[0]+str(f),a[1]+Vector2(0,height*0.5),height,false,int(a[2]))
 for a in world.delayed:
  if not a[5]:continue
  var h=a[1]/a[4]
  if a[6]==2:
   for i in 9:world.put("bolt2",a[0]+Vector2(128,-256)*(h+i*0.037)+Vector2(0,35-i*3),76-7*i)
  if a[6]==1:
   for j in 13:
    var p=a[0]+Vector2(cos(j*2.4),sin(j*2.4)*0.63)*sqrt(j)*34
    for i in 5:world.put("bolt1",p+Vector2(67,-258)*(h+i*0.024)+Vector2(0,8),18-i*3)
    world.put("shaft5",p+Vector2(67,-258)*h+Vector2(0,14),29)
 for b in world.bolts:
  # Short, class-specific trails preserve the readability of the projectile head.
  var trail=3 if world.reduced_fx else (5 if b.school==1 else 7)
  for i in trail:
   var width=(20 if b.school==1 else 28)-i*3
   world.put("bolt"+str(b.school),b.p-Vector2(0,14)-b.v*((6 if b.school==1 else 4)*i)+Vector2(0,14-i),width)
  if b.school==1:world.put("shaft"+str(posmod(roundi(b.v.angle()*16/TAU),16)),b.p+Vector2(0,5),38)
 if world.dash>0:
  for i in (3 if world.reduced_fx else 6):world.put("bolt"+str(world.role),world.player-world.facing*(i*9),39-5*i)
 if world.pose>0:world.put("bolt"+str(world.cast_school),world.player+world.facing*12,27)

func basic_power():
 return [19,17,28][world.role]+(world.level()-1)*2+5*world.s.blade+([6,0,0][world.role] if world.learned(0)==1 else ([0,0,12][world.role] if world.learned(0)==2 else 0))

func aimed(i):
 return i==7 or (i==2 and world.family(1)==1)

func start_aim(i, id, pos):
 if not world.skill_ready(2 if i==7 else 1):
  var reason=world.skill_blocked(world.family(2 if i==7 else 1),2 if i==7 else 1)
  world.say(reason if reason!="" else "Yol ağacından beceriyi öğren.")
  return
 if world.aim_id!=-1 or world.dash>0 or (world.ultimate if i==7 else world.vortex)>0:return
 world.aim_id=id
 world.aim_button=i
 world.aim_down=pos
 world.aim_drag=Vector2.ZERO
 world.aim_cancel=false
 world.aim_base=world.facing
 world.charge=0.0
 world.target=Vector2.ZERO
 if id==world.MOUSE_AIM:world.move_aim(world.get_viewport().get_mouse_position())

func move_aim(pos):
 world.aim_cancel=pos.distance_to(world.ui_screen(world.mirrored_control(world.CANCEL_SPOT),world.combat_anchor()))<56*world.ui_scale
 if world.aim_id==world.MOUSE_AIM:world.aim_drag=world.frame_origin+pos-world.player
 else:world.aim_drag=(pos-world.aim_down)/world.ui_scale

func aim_pos():
 var reach=174.0 if world.family(1 if world.aim_button==2 else 2)==0 else (385.0 if world.aim_button==2 else 350.0)
 if world.aim_drag.length()<10:
  var enemy=world.closest()
  if enemy and world.player.distance_to(enemy.p)<=reach:return enemy.p
  return world.player+world.aim_base*reach
 var vector=world.aim_drag if world.aim_id==world.MOUSE_AIM else world.aim_drag*(reach/112.0)
 if world.aim_button==2:return world.player+vector.normalized()*reach
 return world.player+vector.limit_length(reach)

func clear_aim():
 world.aim_id=-1
 world.aim_button=-1
 world.aim_cancel=false
 world.charge=0.0

func release_aim(id, pos, canceled):
 if world.aim_id<0 or id!=world.aim_id:return
 world.move_aim(pos)
 var button=world.aim_button
 var point=world.aim_pos()
 var power=world.charge
 var valid_cast=not canceled and not world.aim_cancel and world.menu=="" and world.dash<=0 and (world.ultimate if button==7 else world.vortex)<=0
 world.clear_aim()
 if valid_cast:world.cast_skill(button==7,point,power)

func aim_tick(dt):
 if world.aim_id<0:return
 if world.aim_id==world.MOUSE_AIM:world.move_aim(world.get_viewport().get_mouse_position())
 if world.charge<1.0:
  world.charge=minf(1,world.charge+dt/0.9)
  if world.charge==1:world.sound(880)
 var point=world.aim_pos()
 if point!=world.player and world.swing<=0:world.facing=world.player.direction_to(point)

func skill_radius():
 return 182 if world.family(2)==1 and world.learned(2)==2 else [116,135,143][world.family(2)]

func paint_aim():
 if world.aim_id<0 or world.menu!="" or world.aim_cancel:return
 var p=world.aim_pos()
 var color=["ffba57","5dffbc","89ecff"][world.family(2 if world.aim_button==7 else 1)]
 if world.aim_button==2:
  var span=3 if world.learned(1)==1 else 2
  for i in range(-span,span+1):
   var dir=world.player.direction_to(p).rotated(i*0.19)
   for j in range(2,22):
    var pt=world.player+dir*(j*17+fposmod(world.t*42,16))
    world.bar(pt,5,3,color)
   world.put("shaft"+str(posmod(roundi(dir.angle()*16/TAU),16)),world.player+dir*375+Vector2(0,16),32)
 else:
  var radius=world.skill_radius()
  world.put("mark"+str(world.family(2 if world.aim_button==7 else 1))+"_8",p+Vector2(0,radius*1.2),roundi(radius*2.4))
  for j in 72:
   var a=TAU*j/72+world.t*0.4
   world.bar(p+Vector2.from_angle(a)*radius,4,3,color)
  for j in range(1,13):world.bar(world.player.lerp(p,j/13.0),4,3,color)
  world.bar(p-Vector2(10,1),21,3,"fff8d5")
  world.bar(p-Vector2(1,10),3,21,"fff8d5")
 for i in 5:
  var v=Vector2.from_angle(world.t*5+i*TAU/5)
  world.put("bolt"+str(world.family(2 if world.aim_button==7 else 1)),world.player+v*(33-world.charge*19)-Vector2(0,5),int(10+14*world.charge))

func strike_power(e, base):
 var field_enemy=e.has("roam") or e.has("raid") or e.has("warden")
 if not field_enemy:return roundi(base+2.0*(e.get("lv",1)-1))
 return roundi((base+3+2.9*(e.get("lv",1)-1))*(1.48 if e.get("elite",false) else (1.22 if e.has("warden") else 1.0)))

func scale_enemy(e, lv, elite):
 e.lv=lv
 e.elite=elite
 e.max=roundi(e.max*(1.08+0.150*(lv-1))*(2.10 if elite else 1.0))
 e.hp=e.max
 if elite:e.h+=16

func raid_tick():
 world.focus_raid=-1
 for i in world.RAIDS.size():
  var p=world.RAIDS[i]
  var gap=world.player.distance_to(p)
  if gap>615:continue
  if gap<410:world.focus_raid=i
  if world.wave(i)>=2:continue
  var members=1 if world.wave(i)==1 else 3
  for j in members:
   var key=i*10+world.wave(i)*5+j
   if key in world.s.fallen:continue
   var alive=false
   for e in world.wild:
    if e.get("member",-1)==key:alive=true
   if alive:continue
   var elite=members==1
   var home=p+(Vector2(0,8) if elite else [Vector2(-98,26),Vector2(5,103),Vector2(94,5)][j])
   var kind=[[29,23,29,35],[35,26,35,26],[32,29,32,20]][i%3][3 if elite else j]
   var e={"k":"enemy","p":home,"base":home,"id":kind,"h":42,"hp":80,"max":80 if elite else 57,"wait":0.86,"warn":0.0,"hit":0.0,"turn":0,"fire":false,"aim":Vector2.ZERO,"raid":i,"member":key}
   world.scale_enemy(e,world.zone(p),elite)
   world.wild.append(e)

func raid_kill(e):
 var i=e.raid
 world.wild.erase(e)
 if e.member in world.s.fallen:return
 world.s.fallen.append(e.member)
 var xp=(40 if e.elite else 14)+e.lv*3
 world.award_xp(xp)
 world.s.coin+=e.lv+6
 if e.elite:
  world.s.encounters[i]=2
  world.say("Lider düştü • Sandığa yaklaş ve Aç'a dokun")
 elif i*10 in world.s.fallen and (i*10+1) in world.s.fallen and (i*10+2) in world.s.fallen:
  world.s.encounters[i]=1
  world.say("Muhafızlar düştü • Lider geliyor")
 else:
  if world.roll.randf()<0.3:world.drop_at(e.p,e.lv,0)
  world.say("Muhafız   +"+str(xp)+" TP")
 world.save()

func reset_room_fx():
 world.clear_aim()
 world.shots.clear()
 world.delayed.clear()
 world.bolts.clear()
 world.particles.clear()
 world.effects.clear()
 clear_visual()
 world.target=Vector2.ZERO
 world.dash=0
 world.swing=0
 world.hitstop=0
 world.held=-1
 world.stick=-1
 world.stick_pos=Vector2.ZERO
 world.combat_time=0
 world.focus_raid=-1

func room_step(dt):
 if not world.wild.is_empty() or world.room_wave>=3 or world.room_wave>world.room_stage:return
 world.room_delay-=dt
 if world.room_delay>0:return
 
 var boss=world.room_wave==2
 var amount=[2,3,1][world.room_wave]
 for j in amount:
  var kind=world.ROOM_PACKS[world.vault][2 if boss else (j+world.room_wave)%2]
  # Distinct encounter placement: flanking entry guards, staggered gallery, central keeper.
  var local=Vector2((j-(amount-1)*0.5)*238,-137)
  if world.room_stage==1:local=Vector2((j-1)*230,(-137 if j!=1 else -64))
  if world.room_stage==2:local=Vector2(0,-124)
  var p=world.room_center+local
  var e={"k":"enemy","p":p,"base":p,"id":kind,"h":41 if not boss else 65,"hp":80,"max":(210 if world.vault in world.s.shrines else 280) if boss else 63,"wait":0.98,"warn":0.0,"hit":0.0,"turn":0,"fire":false,"aim":Vector2.ZERO,"raid":-1,"vault":world.vault}
  world.scale_enemy(e,world.zone(world.room_center),boss)
  world.wild.append(e)
 world.room_delay=0

func wave_defeated():
 world.room_wave+=1
 world.room_delay=1.35
 world.shots.clear()
 if world.room_wave<3:
  world.say("Oda temizlendi   •   Kuzey geçidi açıldı")
  return
 if world.vault not in world.s.vaults:
  world.s.vaults.append(world.vault)
  var lv=world.zone(world.room_center)
  world.award_xp(55+lv*6)
  world.s.coin+=50+lv*4
  world.reward_item(world.roll_item(lv,3 if world.s.vaults.size()==7 else 2,world.vault%3))
  world.save()
  world.sound(823)
  world.say("Muhafız düştü   •   Ödül heybende")

func earn_practice(e, school, token):
 if school not in [0,1,2] or token<=0 or world.practice_awarded.has(token):return
 # A token earns one point after its first eligible hit, regardless of bolts or area targets.
 var enemy_level=e.get("lv",3 if e.id==12 else 1)
 if world.level()-enemy_level>4 or world.s.practice[school]>=world.PRACTICE_LEVELS.back():return
 world.practice_awarded[token]=true
 if world.practice_awarded.size()>128:world.practice_awarded.erase(world.practice_awarded.keys()[0])
 var before=world.practice_rank(school)
 world.s.practice[school]+=1
 var after=world.practice_rank(school)
 if after>before:
  world.rank_notice=["Kılıç","Avcı","Ayaz"][school]+" Yetkinliği "+str(after)
  world.rank_notice_left=3.5

func oath_hit(e, token):
 var repeat_hit=world.role==2 and world.t-e.get("frost_time",-100.0)<=2.0
 if world.role==2:
  e.frost_time=world.t
  if world.oath_active(2,1) and repeat_hit and world.t>=e.get("next_frost",0.0):
   e.stun=maxf(e.get("stun",0.0),0.32 if e.id==12 or e.get("elite",false) or e.has("warden") else 0.85)
   e.next_frost=world.t+3.0
   e.warn=0.0
   world.fx("ring",e.p,90,0.35,2)
 if token==world.oath_token:return
 if world.oath_active(2,2) and world.vortex>0:
  world.vortex=maxf(0,world.vortex-0.4)
  world.fx("hit",world.player-Vector2(0,17),39,0.24,2)
 if world.oath_active(0,1) and world.combo==2:
  var gain=mini(8,world.cap()-world.hp)
  world.hp+=gain
  if gain>0:
   world.effects.append([world.player,"+"+str(gain),0.6])
   world.fx("ring",world.player,81,0.25,0)
 var passes=[world.combo==2,world.player.distance_to(e.p)>=150,repeat_hit][world.role]
 if not passes and world.role!=2:return
 world.oath_token=token
 if not passes or world.s.trials[world.role]<0 or world.s.trials[world.role]>=world.REQUIRED[world.role]:return
 world.s.trials[world.role]+=1
 var ready=world.s.trials[world.role]==world.REQUIRED[world.role]
 if ready:world.say("Sınav tamam   •   "+world.CITY_NAMES[world.role]+" seni bekliyor")
 elif not world.exam_hud():world.say(world.EXAMS[world.role]+"   •   "+world.exam_count())
 world.sound(870 if ready else 630)
 if ready and world.map_mark==Vector2.ZERO and world.s.cargo<0:
  world.map_mark=world.school_site()
  world.goal_name=world.CITY_NAMES[world.role]
 world.save()

