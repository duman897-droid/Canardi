extends SceneTree
var w
var checks=0
var bad=0
func _initialize():call_deferred("run")
func check(message,ok):
 checks+=1
 if not ok:bad+=1
 print("PASS " if ok else "FAIL ",message)
func run():
 w=load("res://World.tscn").instantiate()
 w.set_script(load("res://QA/V20_Aspect/safe_fixture.gd"))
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
 var sectors=[]
 var outside=[]
 var species={}
 var dens=[]
 var forest_points=[]
 for y in range(0,5):
  for x in range(0,10):
   var c=Vector2i(x,y)
   var s=w.sector(c)
   var items=[]
   for i in s[0]:
    var name=i.k
    if w.PILOT_FOREST.has_point(i.p) and w.biome(i.p)==1 and name.begins_with("crown"):
     species[name]=species.get(name,0)+1
     forest_points.append(i.p)
     name="pilot-crown"
    items.append([i.p,i.h,name])
   sectors.append([c,items,s[1],s[2],s[3]])
   for d in s[3]:
    if d.k=="den":dens.append(d)
 print("SPECIES ",species)
 print("SECTOR_FULL_SHA=",str(sectors).sha256_text())
 for p in [Vector2(4700,-6840),Vector2(-7500,-5480),Vector2(-2900,5530),Vector2(8130,7250),Vector2(13050,710),Vector2(6300,500),Vector2(-3100,-400)]:
  outside.append(w.sector(Vector2i((p/600).floor())))
 print("REMOTE_SHA=",str(outside).sha256_text())
 var walk=[]
 for p in [Vector2(1100,948),Vector2(1400,900),Vector2(4200,1500)]:
  w.position_test(p)
  for y in range(-130,130,5):
   for x in range(-290,290,5):walk.append(w.valid(p+Vector2(x,y)))
 print("WALK_SHA=",str(walk).sha256_text()," samples=",walk.size())
 print("BASE_WALL_SHA=",str(w.base_walls).sha256_text())
 w.position_test(Vector2(1100,948))
 check("square walkable",w.valid(w.player))
 check("fountain footprint",not w.valid(Vector2(1100,835)))
 var hp=w.hp
 for i in 180:w.fight(1.0/60)
 check("town safe",w.hp==hp)
 if w.has_method("pilot_cover_hit"):
  check("three or more independent forest silhouettes",species.size()>=3)
  var masks=0
  var leaves=0
  var opaque=0
  for k in ["crownPilot0","crownPilot2","crownPilot4","crownPilot8"]:
   for gust in range(-4,5):
    var mask=w.tex(k+"cover"+str(gust)).get_image()
    var source=w.tex(k+"_"+str(gust)).get_image()
    var m=mask.get_data()
    var original=source.get_data()
    check("mask dimension "+k+str(gust),m.size()==original.size())
    var faded=0
    var root_lost=0
    var roots=0
    var rgb_lost=0
    for y in range(mask.get_height()):
     for x in range(mask.get_width()):
      var off=(y*mask.get_width()+x)*4
      if m[off]!=original[off] or m[off+1]!=original[off+1] or m[off+2]!=original[off+2]:rgb_lost+=1
      if original[off+3]>150 and m[off+3]<100:faded+=1
      if y>mask.get_height()*0.84 and original[off+3]>150:
       roots+=1
       if m[off+3]!=original[off+3]:root_lost+=1
    assert(root_lost==0 and rgb_lost==0 and faded>100 and roots>100,k)
    leaves+=faded
    opaque+=roots
    masks+=1
  print("MASKS ",masks," leaves_faded=",leaves," opaque_root=",opaque)
  var p=Vector2(4200,1550)
  check("behind leaf hit",w.pilot_cover_hit("crownPilot8",p,160,0,p-Vector2(26,75)))
  check("front stays opaque",not w.pilot_cover_hit("crownPilot8",p,160,0,p+Vector2(0,16)))
  check("offside stays opaque",not w.pilot_cover_hit("crownPilot8",p,160,0,p-Vector2(140,56)))
 print("WORLD21_CONTRACT ",checks-bad,"/",checks," PASS")
 w.free()
 quit(1 if bad else 0)
