extends SceneTree
var w
func _initialize():call_deferred("run")
func run():
 w=load("res://World.tscn").instantiate();root.add_child(w);w.set_process(false)
 w.offline=true;w.menu="";w.s.intro_done=true;w.s.q=5;w.s.rescued=true;w.s.tips=false;w.s.citadel=true;w.s.cleared=Array(range(21));w.s.marks=Array(range(6));w.s.vaults=[]
 w.role=0;w.s.role=0;w.s.discipline=0;w.s.deep=[0,0,0];w.s.paths=[0];w.s.trained=[0];w.s.loadout=[0,0,0];w.s.mastery=[0,0,0,0,0,0,0,0,0];w.s.equipped=[null,null,null];w.s.xp=w.threshold(9);w.s.onboarding=4;w.hp=w.cap()
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://QA/V212_CityRoads/route_geometry.json"))
 var checks=0;var failures=0;var walked=0;var total_steps=0;var total_distance=0.0
 for r in rows:
  var pts=[]
  for raw in r.points:pts.append(Vector2(raw[0],raw[1]))
  var start=pts[0]
  w.position_test(start);w.menu="";w.foes.clear();w.wild.clear();w.shots.clear();w.bolts.clear();w.delayed.clear();w.dash=0;w.swing=0;w.hitstop=0;w.sprint=false;w.inv=0;w.combat_time=0;w.hp=w.cap()
  var good=true
  # Paths sampled against actual collision and short normal World.game movement.
  # No teleport after start, no direct damage, no new collision dimensions.
  for i in pts.size():
   var p:Vector2=pts[i]
   checks+=1
   if not w.valid(p):print("BAD_CENTER ",r.area," ",r.kind," ",p);failures+=1;good=false
   if i==0:continue
   var from:Vector2=pts[i-1]
   for z in range(1,4):
    var q=from.lerp(p,float(z)/4)
    checks+=1
    if not w.valid(q):print("BAD_SEGMENT ",r.area," ",r.kind," ",q);failures+=1;good=false
   var limit=mini(60,ceili(w.player.distance_to(p)/3)+10)
   for step in limit:
    if w.player.distance_to(p)<3.5:break
    var before=w.player
    w.t+=1.0/60.0;w.routines();w.game(1.0/60.0,w.player.direction_to(p),false)
    total_steps+=1;total_distance+=before.distance_to(w.player)
   if w.player.distance_to(p)>4:
    print("WALK_FAIL ",r.area," ",r.kind," target ",p," actual ",w.player)
    failures+=1;good=false;break
  if good:
   walked+=1
   print("ROUTE_PASS ",r.area," ",r.kind," ",pts.size()," points, final gap ",w.player.distance_to(pts[-1]))
 print("CITY_ROADS ",walked,"/",rows.size()," checked ",checks," failures ",failures," ticks ",total_steps," distance ",total_distance)
 w.free()
 quit(1 if failures else 0)
