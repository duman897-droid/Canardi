extends SceneTree
var w
var checks=0
func _initialize():call_deferred("run")
func check(message,ok):
 assert(ok,message)
 checks+=1
 print("PASS ",message)
func fingerprint(value):
 return str(value).sha256_text()
func run():
 w=load("res://World.tscn").instantiate()
 root.add_child(w)
 w.offline=true
 w.menu=""
 w.s.intro_done=true
 w.s.tips=false
 w.s.q=5
 w.s.rescued=true
 w.s.role=0
 w.s.deep=[0,0,0]
 w.s.paths=[0]
 w.s.mastery=[1,1,1,0,0,0,0,0,0]
 w.s.xp=w.threshold(9)
 w.hp=w.cap()
 var b=[]
 var no_pilot=[]
 var dens=[]
 var changed_art=0
 for y in range(0,5):
  for x in range(0,10):
   var c=Vector2i(x,y)
   var s=w.sector(c)
   var items=[]
   for i in s[0]:
    var name=i.k.replace("crownPilot","crown")
    if name!=i.k:changed_art+=1
    items.append([i.p,i.h,name])
   var floor_records=[]
   for i in s[2]:
    if str(i[1]).begins_with("tuftPilot"):
     changed_art+=1
     continue
    floor_records.append(i)
   b.append([c,items,s[1],floor_records,s[3]])
   for d in s[3]:
    if d.k=="den":dens.append(d)
 for p in [Vector2(4700,-6840),Vector2(-7500,-5480),Vector2(-2900,5530),Vector2(8130,7250),Vector2(13050,710),Vector2(6300,500),Vector2(-3100,-400)]:
  var cell=Vector2i((p/600).floor())
  no_pilot.append(w.sector(cell))
 print("SECTOR_CONTRACT sha256=",fingerprint(b))
 print("OTHER_REGION_CONTRACT sha256=",fingerprint(no_pilot))
 print("PILOT_VISUAL_ALTERATIONS ",changed_art)
 for d in dens:assert(d.p.distance_to(Vector2(1100,900))>700)
 check("no seed-generated den in safe town",not dens.is_empty())
 var walk=[]
 for p in [Vector2(1100,948),Vector2(1400,900),Vector2(4200,1500)]:
  w.position_test(p)
  for y in range(-130,130,5):
   for x in range(-290,290,5):walk.append(w.valid(p+Vector2(x,y)))
 print("WALK_CONTRACT sha256=",fingerprint(walk))
 print("BASE_WALL_CONTRACT sha256=",fingerprint(w.base_walls))
 w.position_test(Vector2(1100,948))
 check("square center walkable",w.valid(w.player))
 check("fountain collision retained",not w.valid(Vector2(1100,835)))
 var hp=w.hp
 for i in 180:w.fight(1.0/60)
 check("safe-town no damage",w.hp==hp)
 if w.has_method("pilot_canopy_enemy_hidden"):
  w.pilot_occlusion_targets=[Vector2(4160,1420)]
  check("behind-canopy target fades",w.pilot_canopy_enemy_hidden(Vector2(4160,1480),140))
  check("off-side target stays crisp",not w.pilot_canopy_enemy_hidden(Vector2(4330,1480),140))
  check("front target stays crisp",not w.pilot_canopy_enemy_hidden(Vector2(4160,1380),140))
  w.pilot_occlusion_targets.clear()
  check("empty scope no hostile canopy fade",not w.pilot_canopy_enemy_hidden(Vector2(4160,1480),140))
 print("WORLD_CONTRACT ",checks," PASS")
 w.free()
 quit(0)
