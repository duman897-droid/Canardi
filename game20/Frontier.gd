extends "res://Land.gd"
const RAIDS=[Vector2(3440,900),Vector2(-1260,660),Vector2(420,-1420),Vector2(2950,3270),Vector2(-2030,-2460),Vector2(4760,-1720),Vector2(-4050,3100),Vector2(-2010,5270),Vector2(3970,-5690),Vector2(7100,-3240),Vector2(-5970,-2390),Vector2(-6000,6700),Vector2(7080,5600),Vector2(8810,300),Vector2(11040,-3610),Vector2(-9350,-3350),Vector2(11830,4010),Vector2(14700,-6700),Vector2(-10430,7340),Vector2(15010,7960),Vector2(15450,-8240)]
const LAKES=[Vector4(-8440,2280,755,538),Vector4(-4890,-4260,655,500),Vector4(5520,-1130,707,436),Vector4(10550,5470,870,682),Vector4(-4360,5650,765,540),Vector4(13200,-4300,712,523),Vector4(-4530,-1150,630,410),Vector4(7740,1280,652,480),Vector4(3080,-6320,547,419),Vector4(-8620,-6450,560,470),Vector4(-1090,4390,525,390),Vector4(6790,6560,510,435),Vector4(14480,1660,558,424)]
const REGIONS=["Çanardı Vadisi","Gölgeli Koru","Ayaz Tepeleri","Sazlıklar","Kehribar Ormanı","Kızıl Kum","Kül Boğazı"]
const NAMES=["Kehribar","Sazliman","Buz Tacı","Yeşilhisar","Külkemer","Güneşhan"]
const CITIES=[Vector2(-3100,-400),Vector2(6300,500),Vector2(4700,-6840),Vector2(-7500,-5480),Vector2(-2900,5530),Vector2(8130,7250),Vector2(13050,710)]
const RING=[CITIES[2],CITIES[1],CITIES[6],CITIES[5],CITIES[4],CITIES[3],CITIES[0]]
const LANDMARKS=[[Vector2(-6020,-610),Vector2(-2100,1180),Vector2(-3900,960)],[Vector2(9010,-910),Vector2(4870,1250),Vector2(6620,2210)],[Vector2(6970,-6460),Vector2(5580,-8190),Vector2(3580,-4790)],[Vector2(-9470,-5050),Vector2(-6200,-6360),Vector2(-7040,-4710)],[Vector2(-5070,7490),Vector2(-2770,3940),Vector2(-1520,7060)],[Vector2(11820,7000),Vector2(6400,7930),Vector2(9230,6300)],[Vector2(14900,-900),Vector2(12020,2140),Vector2(11440,380)]]
const PLACES=[RING[4],RING[5],RING[0],RING[1],RING[2],RING[3]]
const CAMPS=[Vector2(-9400,-7850),Vector2(-5400,-6970),Vector2(-6120,-3380),Vector2(-2650,-3400),Vector2(-10500,-1870),Vector2(-7150,770),Vector2(-5900,3350),Vector2(-1970,2070),Vector2(-9260,5180),Vector2(-7460,8170),Vector2(-1940,8250),Vector2(910,6570),Vector2(2680,-7750),Vector2(7100,-7980),Vector2(9050,-6220),Vector2(11400,-7200),Vector2(14700,-3600),Vector2(5530,-4010),Vector2(3490,-2680),Vector2(9850,-2800),Vector2(10280,-280),Vector2(5250,2400),Vector2(8400,3490),Vector2(12420,3440),Vector2(15100,5020),Vector2(4600,4690),Vector2(9800,7880),Vector2(13340,8030),Vector2(3760,7660)]
const CROSSINGS=[-7410, -3900, -1110, 900, 3750, 6710]
var guide:Image
var generation_guide:Image
const ICONS=[2,5,1,5,7,6]
const TILE=600
const MINIMUM=Vector2(-11400,-9210)
const MAXIMUM=Vector2(16200,9210)
var cells={}
var center=Vector2i(999,999)
# One speculative bordering row/column. Never participate in active simulation.
var pending_cells={}
var pending_step={}
var pending_direction=Vector2i.ZERO
var last_stream_pos=Vector2.INF
const PREWARM_DISTANCE=184.0
const PREWARM_BUDGET_USEC=950
const GENERATION_CHUNK=8
var bridges=[]
var sites=[]
var wild=[]
var map_mark=Vector2.ZERO
var base_props=[]
var base_walls=[]
var ground_things=[]
var active=[]
var visits=0
var worst=0
var max_visible=0
var hydro=[]
var footprints=[]
var trail_time=0.0
var map_biome=-1
const PILOT_TILES=[202,203,204,205,206,226,227,228,229,230]
const V27_TERRAIN_TILES=[202,203,204,205,206,227,228,229,230]
const V26_TERRAIN_TILES=[202,203,227]
const V25_FOREST_TERRAIN_TILES=[204,205,228,229]
const V24_TERRAIN_TILES=[203,204,205,206,227,228,229,230]
const V23_TERRAIN_TILES=[202,203,204,205,206,226,227,228,229,230]
const PILOT_VILLAGE=Rect2(285,465,1405,835)
const PILOT_FOREST=Rect2(2050,400,2900,1500)
# V22-C small reversible woodland exemplar; world layout/collision and RNG untouched.
const FOREST_EXEMPLAR=Rect2(3160,620,1560,920)
func forest_exemplar_area(p):
 return FOREST_EXEMPLAR.has_point(p) and biome(p)==1

func forest_habitat(p):
 # Shared ecological bands: damp shadow ferns, dry sedge, flowers on open margins.
 return 0.62*sin(p.x/92.0+cos(p.y/127.0))+0.38*cos(p.y/67.0+sin(p.x/171.0))

func forest_decor_kind(p,seed):
 var habitat=forest_habitat(p)
 if lanes(p)<30:return "forestFlower" if seed%4==0 else "forestSedge"
 if habitat>0.35:return "forestFern" if seed%4!=0 else "forestFungi"
 if habitat<-0.42:return "forestRush" if seed%3!=0 else "forestSedge"
 return "forestSedge" if seed%5!=0 else "forestFungi"

func forest_materialize(items,floor_items):
 var foreground=0
 # Existing tree8 decorations have no collision/drop identity. Keep anchor and reduce
 # repeated blue stones by substituting habitat plants on a deterministic subset only.
 for a in items:
  if not forest_exemplar_area(a.p) or lanes(a.p)<14 or a.k!="tree8":continue
  var seed=posmod(int(a.p.x)*17+int(a.p.y)*29,11)
  if seed<8:
   a.k=forest_decor_kind(a.p,seed)
   a.h=forest_plant_height(a.k)
   foreground+=1
 # Replace, don't pile another carpet over the previous pilot's duplicated small tufts.
 # Patchy habitat bands retain some plain ground and short existing plants for readability.
 var ground_count=0
 for i in range(floor_items.size()-1,-1,-1):
  var a=floor_items[i]
  var p:Vector2=a[0]
  if not forest_exemplar_area(p) or lanes(p)<=13 or not a[1].begins_with("tuft"):continue
  var seed=posmod(int(p.x)*17+int(p.y)*29,17)
  if a[1].begins_with("tuftPilot"):
   floor_items.remove_at(i)
   continue
  var habitat=forest_habitat(p)
  if seed<4 and absf(habitat)<0.40:
   floor_items.remove_at(i)
   continue
  if ground_count>=48 or seed>11:continue
  var kind=forest_decor_kind(p,seed)
  var h=forest_plant_height(kind)
  if foreground<9 and seed in [2,5] and lanes(p)>32 and kind in ["forestSedge","forestRush","forestFern"]:
   # A few taller clumps are nonblocking Y-sorted foreground, allowing feet to disappear naturally.
   items.append({"p":p,"k":kind,"h":h})
   foreground+=1
   floor_items.remove_at(i)
  else:
   floor_items[i]=[p,kind,maxi(18,h-6)]
   ground_count+=1
   # A sparse companion tucked within a strong habitat patch, not uniform scatter.
   var companion=p+Vector2(9 if seed%2==0 else -11,5)
   if absf(habitat)>0.56 and seed in [1,6,10] and ground_count<48 and forest_exemplar_area(companion) and lanes(companion)>24:
    floor_items.append([companion,"forestSedge" if kind!="forestSedge" else "forestFlower",25])
    ground_count+=1

func pilot_terrain_key(n):
 if art_manual_v27 and n in V27_TERRAIN_TILES:return "landv27"+str(n)
 if art_manual_v26 and n in V26_TERRAIN_TILES:return "landv26"+str(n)
 if art_manual_v25 and n in V25_FOREST_TERRAIN_TILES:return "landv25"+str(n)
 if art_pipeline_v23 and art_manual_v24 and n in V24_TERRAIN_TILES:return "landv24"+str(n)
 if art_pipeline_v23 and n in V23_TERRAIN_TILES:return "landv23"+str(n)
 return "landpilot"+str(n) if n in PILOT_TILES else "land"+str(n)

func pilot_world_area(p):
 return (PILOT_VILLAGE.has_point(p) and biome(p)==0) or (PILOT_FOREST.has_point(p) and biome(p)==1)

func pilot_canopy_enemy_hidden(p,h):
 return pilot_world_area(p) and super.pilot_canopy_enemy_hidden(p,h)


func cell_color(p):
 return guide.get_pixel(clampi(floori((p.x+12000)/16),0,1799),clampi(floori((p.y+9600)/16),0,1199))

func biome(p):
 return cell_color(p).r8

func water(p):
 if abs(p.x-river_x(p.y))<96:return true
 for l in LAKES:
  if abs(l.x-p.x)<l.z+26 and abs(l.y-p.y)<l.w+26:
   if Vector2((p.x-l.x)/l.z,(p.y-l.y)/l.w).length_squared()<1.026:return true
 return false

func lanes(p):
 return 80-cell_color(p).g8

# The authored road network is corrected without perturbing the seeded biome,
# resource, encounter or prop generation. Existing world position IDs stay stable.
# Bilinear guide only for a visual exclusion margin. The original lanes(),
# generation_lanes() and collision sampling are untouched.
func art_v23_lane(p:Vector2)->float:
 var uv=(p+Vector2(11992,9592))/16.0
 var x=clampi(floori(uv.x),0,1798)
 var y=clampi(floori(uv.y),0,1198)
 var fx=clampf(uv.x-x,0.0,1.0)
 var fy=clampf(uv.y-y,0.0,1.0)
 var top=lerpf(float(guide.get_pixel(x,y).g8),float(guide.get_pixel(x+1,y).g8),fx)
 var bottom=lerpf(float(guide.get_pixel(x,y+1).g8),float(guide.get_pixel(x+1,y+1).g8),fx)
 return 80.0-lerpf(top,bottom,fy)

func art_v23_road_clear(p:Vector2,margin:float=0.0)->bool:
 if not art_v23_at(p):return true
 return art_v23_lane(p)>6 and art_v23_lane(p+Vector2(margin,0))>6 and art_v23_lane(p-Vector2(margin,0))>6 and art_v23_lane(p-Vector2(0,margin))>6

func generation_lanes(p):
 return 80-generation_guide.get_pixel(clampi(floori((p.x+12000)/16),0,1799),clampi(floori((p.y+9600)/16),0,1199)).g8

func setup_world():
 guide=load("res://art/guide.png").get_image()
 generation_guide=load("res://art/generationGuide.png").get_image()
 for y in CROSSINGS:bridges.append(Vector2(river_x(float(y)),y))

 for k in ResourceLoader.list_directory("res://art/"):
  if not k.begins_with("land") and k.ends_with(".png") and k not in ["guide.png","generationGuide.png"]:tex(k.trim_suffix(".png"))
 for j in 9:wind_frames("crown"+str(j))
 for k in ["crownPilot0","crownPilot2","crownPilot4","crownPilot8"]:wind_frames(k)
 for i in 9:
  for prefix in ["flora","fort","beast"]:tex(prefix+str(i))
  var key="fort"+str(i)
  var a=tex(key).get_image().duplicate()
  a.convert(Image.FORMAT_RGBA8)
  var d=a.get_data()
  for j in range(3,d.size(),4):d[j]=int(d[j]*0.32)
  cache[key+"fade"]=ImageTexture.create_from_image(Image.create_from_data(a.get_width(),a.get_height(),false,Image.FORMAT_RGBA8,d))
 for i in RAIDS.size():
  sites.append({"k":"war"+str(i%3),"h":163,"p":RAIDS[i]-Vector2(0,70),"station":-3,"outpost":i})
 base_props=props.duplicate()
 base_walls=walls.duplicate()
 build_cities()
 for i in CAMPS.size():
  var p=CAMPS[i]
  var b=biome(p)
  var kind=[2,5,0,5,2,6,7][b]
  sites.append({"k":"fort"+str(kind),"p":p-Vector2(123,94),"h":132,"station":-1,"entry":p})
  if i%3==0:sites.append({"k":"fort"+str([5,2,1,2,5,8,7][b]),"p":p+Vector2(151,195),"h":119,"station":-2})
 for i in LAKES.size():
  var l=LAKES[i]
  var pt=Vector2(l.x-l.z+21,l.y)
  sites.append({"k":"fort"+str(4 if i%2==0 else 3),"p":pt,"h":168,"station":-2})
  hydro.append(Vector2(l.x,l.y+l.w+30))

# Deterministic placement correction: no RNG draws, no UID changes, no collider
# bypass. A den member offset may step into a trunk even though its pack centre
# passed the original clearance test. Relocate only an invalid member.
func den_home_open(p:Vector2,footprints:Array,bounded:bool)->bool:
 if bounded and (p.x<MINIMUM.x or p.x>MAXIMUM.x or p.y<MINIMUM.y or p.y>MAXIMUM.y):return false
 if water(p) or planned_site(p):return false
 for box in footprints:
  if box.has_point(p):return false
 return true

func den_home(p:Vector2,footprints:Array,bounded=true)->Vector2:
 if den_home_open(p,footprints,bounded):return p
 for radius in [8,16,24,32,48,64,96]:
  for i in 16:
   var offset=Vector2.from_angle(i*TAU/16.0)*radius
   var q=p+offset.round()
   if den_home_open(q,footprints,bounded):return q
 return Vector2.INF

func sector_begin(c:Vector2i):
 var g=RandomNumberGenerator.new()
 g.seed=28477+(c.x+40)*1003+(c.y+40)*271697
 var items=[]
 var blocks=[]
 var floor_items=[]
 var drops=[]
 var start=Vector2(c)*TILE
 var nearby=[]
 for r in RAIDS:
  if r.distance_to(start+Vector2(300,300))<965:nearby.append(r)
 var amount=g.randi_range(12,38)
 # A conservative bounding box eliminates distant planned sites from the
 # 214 placement checks without changing any exact distance predicate.
 var near_cities=[]
 var near_landmarks=[]
 for i in 7:
  var d=(CITIES[i]-(start+Vector2(300,300))).abs()
  if d.x<=970 and d.y<=830:near_cities.append(CITIES[i])
  for a in LANDMARKS[i]:
   d=(a-(start+Vector2(300,300))).abs()
   if d.x<=595 and d.y<=595:near_landmarks.append(a)
 return {"near_cities":near_cities,"near_landmarks":near_landmarks,"c":c,"g":g,"items":items,"blocks":blocks,"floor_items":floor_items,"drops":drops,"start":start,"nearby":nearby,"amount":amount,"next":0}

func sector_items(state,limit):
 var g=state.g
 var items=state.items
 var blocks=state.blocks
 var floor_items=state.floor_items
 var drops=state.drops
 var start=state.start
 var nearby=state.nearby
 var amount=state.amount
 var stop=mini(214,state.next+limit)
 for i in range(state.next,stop):
  var p=start+Vector2(g.randi_range(0,599),g.randi_range(0,599))
  var village=p.x>285 and p.x<2850 and p.y>465 and p.y<1300
  if water(p):continue
  var dock=false
  for spot in hydro:
   if spot.distance_squared_to(p)<14000:
    dock=true
    break
  if dock:continue
  var planned=false
  for city in state.near_cities:
   var d=(p-city).abs()
   if d.x<670 and d.y<530:
    planned=true
    break
  if not planned:
   for site in state.near_landmarks:
    if p.distance_squared_to(site)<295*295:
     planned=true
     break
  if planned:continue
  var b=biome(p)
  var lane=generation_lanes(p)

  var edge=abs(p.x-river_x(p.y))
  var keep=false
  if i<amount:
   for a in RING:
    if p.distance_squared_to(a)<92000:keep=true
   if not keep:
    for a in CAMPS:
     if p.distance_squared_to(a)<50000:keep=true
  for r in nearby:
   if p.distance_squared_to(r)<55000:keep=true
  if abs(lane)<7:continue
  if village or keep:
   if i<76:continue
  if i<amount:
   if lane<38 or edge<140 or g.randf()<0.36+0.31*sin(p.x/172)*cos(p.y/159):continue
   var key=["crown0","crown2","crown3","crown5","crown4","crown6","crown7"][b]
   if b==1 and g.randf()<0.38:key="crown8"
   if b==4 and g.randf()<0.39:key="crown1"
   if b in [5,6] and g.randf()<0.49:continue
   var h=[118,145,165,180][g.randi_range(0,3)]
   if b==6 and i%2:key="flora7"
   items.append({"p":p,"h":h,"k":key})
   blocks.append(Rect2(p-Vector2(13,16),Vector2(26,18)))
  elif i<76:
   if lane<14:continue
   var key=["tree7","tree8","flora2","flora5","flora8","flora8","flora7"][b]
   if edge<136 and b not in [2,6]:key="flora5"
   if b==2 and i%5==0:key="flora1"
   if i in [48,49]:
    var mineral=b in [2,5,6] or i==49
    drops.append({"p":p,"h":23,"k":"rock" if mineral else "herb","uid":str(int(p.x))+"_"+str(int(p.y))})
   elif g.randf()<0.32:items.append({"p":p,"k":key,"h":g.randi_range(16,42)})
  elif b in [2,5,6]:
   floor_items.append([p,"flake"+str(b),g.randi_range(5,17)])
  elif lane<0:floor_items.append([p,"detail"+str(g.randi_range(3,5)),g.randi_range(7,14)])
  else:
   var kind=g.randi_range(0,2) if i%4 else g.randi_range(3,6)
   if b==4 and i%2:kind=7
   if b==3 and i%4:kind=6
   floor_items.append([p,"tuft"+str(kind),[9,12,15,18][i%4]])
 state.next=stop

func sector_finish(state):
 var c=state.c
 var g=state.g
 var items=state.items
 var blocks=state.blocks
 var floor_items=state.floor_items
 var drops=state.drops
 var start=state.start
 var nearby=state.nearby
 # Each wilderness cell gets at most two small groups. No camps in town, water or beside a shrine.
 for j in range(2 if g.randf()<0.46 else 1):
  for trial in 9:
   var den=start+Vector2(g.randi_range(68,531),g.randi_range(68,531))
   if planned_site(den,225) or water(den) or abs(den.x-river_x(den.y))<175:continue
   if den.distance_to(Vector2(1030,906))<1010 or den.distance_to(Vector2(2390,900))<548:continue
   var permit=true
   for r in nearby:
    if den.distance_to(r)<480:permit=false
   for loc in RING:
    if loc.distance_squared_to(den)<225000:permit=false
   for loc in CAMPS:
    if loc.distance_squared_to(den)<41200:permit=false
   for spot in hydro:
    if spot.distance_squared_to(den)<40000:permit=false
   for z in blocks:
    if z.grow(43).has_point(den):permit=false
   for a in drops:
    if a.k=="den" and a.p.distance_squared_to(den)<78000:permit=false
   if not permit:continue
   var b=biome(den)
   var ids=[[29,23],[32,29],[20,35],[32,23],[29,23],[26,29],[35,26]][b]
   var group=1+int(g.randf()<0.69)+int(g.randf()<0.26)
   var lane=generation_lanes(den)
   if lane<0:group=1
   for member in group:
    var home=den+Vector2(44*member,26*(member%2))
    if not water(home):
     drops.append({"k":"den","p":home,"id":ids[(j+member)%2],"uid":"pack"+str(c)+"."+str(j)+"."+str(member)})
   break
 # Apply after the entire seeded generation pass, so later den candidate
 # separation tests see exactly their original anchors. Canonical records
 # outside the playable bounds also retain their IDs; active loading guards them.
 for d in drops:
  if d.k=="den":
   var home=den_home(d.p,blocks,false)
   if home!=Vector2.INF:d.p=home
 # Ecological bands: dense evergreen groves, rounded broadleaf pockets and slimmer
 # birches by open paths; existing trunks/positions/heights, footprint and RNG stay intact.
 for item in items:
  if PILOT_FOREST.has_point(item.p) and biome(item.p)==1 and item.k in ["crown2","crown8"]:
   var p:Vector2=item.p
   var moisture=sin(p.x/218.0+sin(p.y/157.0))+cos(p.y/204.0)
   var mix_key=absi(int(p.x)*17+int(p.y)*29)%11
   if generation_lanes(p)<54 or moisture<-0.46:
    item.k="crownPilot4" if mix_key<5 else ("crownPilot2" if mix_key<8 else "crownPilot0")
   elif moisture>0.45:
    item.k="crownPilot8" if mix_key<6 else "crownPilot0"
   else:
    item.k="crownPilot2" if mix_key<7 else "crownPilot0"
 # Pilot-only floor art transformation: keep the generator's RNG, footprints,
 # drop IDs and enemies intact. Dense leaf clumps stay on non-road terrain.
 for f in floor_items.duplicate():
  var p:Vector2=f[0]
  if not pilot_world_area(p) or generation_lanes(p)<20 or not f[1].begins_with("tuft"):continue
  if PILOT_VILLAGE.has_point(p):
   var d=(p-Vector2(1100,915))/Vector2(340,160)
   if d.length_squared()<1.4:continue
  var key=absi(int(p.x)*17+int(p.y)*29)%7
  if key>=5:continue
  floor_items.append([p+Vector2(5+(key%3)*4,3), "tuftPilot"+str(key%3), [28,34,32,30,25][key]])
  if key==3 and PILOT_FOREST.has_point(p) and generation_lanes(p+Vector2(-14,8))>20:
   floor_items.append([p+Vector2(-14,8),"tuftPilot1",21])
 if FOREST_EXEMPLAR.intersects(Rect2(state.start,Vector2(TILE,TILE))):forest_materialize(items,floor_items)
 return [items,blocks,floor_items,drops]

func sector(c:Vector2i):
 var state=sector_begin(c)
 sector_items(state,214)
 return sector_finish(state)

func clear_pending():
 pending_cells.clear()
 pending_step.clear()
 pending_direction=Vector2i.ZERO

func prewarm_boundary(travel:Vector2):
 if travel.length_squared()<0.0001:return
 var offset=player-Vector2(center)*TILE
 var distance_x=offset.x if travel.x<0 else TILE-offset.x
 var distance_y=offset.y if travel.y<0 else TILE-offset.y
 var direction=Vector2i.ZERO
 # The movement vector selects the most imminent crossing; a diagonal tie uses X.
 var time_x=distance_x/absf(travel.x) if absf(travel.x)>0.01 and distance_x<PREWARM_DISTANCE else INF
 var time_y=distance_y/absf(travel.y) if absf(travel.y)>0.01 and distance_y<PREWARM_DISTANCE else INF
 if time_x<INF and time_x<=time_y:direction.x=1 if travel.x>0 else -1
 elif time_y<INF:direction.y=1 if travel.y>0 else -1
 if direction==Vector2i.ZERO:return
 if pending_direction!=direction:
  clear_pending()
  pending_direction=direction
 var timer=Time.get_ticks_usec()
 while Time.get_ticks_usec()-timer<PREWARM_BUDGET_USEC:
  if pending_step.is_empty():
   var found=false
   if direction.x!=0:
    for y in range(center.y-1,center.y+2):
     var key=Vector2i(center.x+3*direction.x,y)
     if not pending_cells.has(key):
      pending_step=sector_begin(key)
      found=true
      break
   else:
    for x in range(center.x-2,center.x+3):
     var key=Vector2i(x,center.y+2*direction.y)
     if not pending_cells.has(key):
      pending_step=sector_begin(key)
      found=true
      break
   if not found:return
  if pending_step.next<214:
   sector_items(pending_step,GENERATION_CHUNK)
  else:
   pending_cells[pending_step.c]=sector_finish(pending_step)
   pending_step={}

func activate_sector(key):
 if pending_cells.has(key):
  var data=pending_cells[key]
  pending_cells.erase(key)
  return data
 if not pending_step.is_empty() and pending_step.c==key:
  var state=pending_step
  pending_step={}
  sector_items(state,214)
  return sector_finish(state)
 # Initial load, teleport, dash or a diagonal border may need the original sync path.
 return sector(key)

func update_cells():
 var here=Vector2i((player/TILE).floor())
 var travel=Vector2.ZERO if last_stream_pos==Vector2.INF else player-last_stream_pos
 last_stream_pos=player
 if here==center:
  prewarm_boundary(travel)
  return
 var timer=Time.get_ticks_usec()
 center=here
 for key in cells.keys():
  if abs(key.x-here.x)>2 or abs(key.y-here.y)>1:cells.erase(key)
 props=[]
 walls=[]
 ground_things=[]
 active=[]
 if player.distance_to(Vector2(1480,900))<2600:
  props.append_array(base_props)
  walls.append_array(base_walls)
 for l in sites:
  if abs(l.p.x-player.x)<1560 and abs(l.p.y-player.y)<1220:
   props.append(l)
   if l.get("walk",false):continue
   if l.has("base"):
    walls.append(l.base)
    continue
   walls.append(Rect2(l.p-Vector2(l.h*0.39,l.h*0.32),Vector2(l.h*0.78,l.h*0.32)))
 for y in range(here.y-1,here.y+2):
  for x in range(here.x-2,here.x+3):
   var key=Vector2i(x,y)
   if not cells.has(key):
    cells[key]=activate_sector(key)
    visits+=1
   var a=cells[key]
   props.append_array(a[0])
   if abs(x-here.x)<=1:walls.append_array(a[1])
   ground_things.append_array(a[2])
   active.append_array(a[3])
 # Loaded outer columns can contribute neighbouring footprints. Resolve a member
 # against the complete loaded set before its normal explore() spawn, not by
 # mutating the canonical sector records or ignoring a wall.
 var den_walls=walls.duplicate()
 for key in cells:
  if abs(key.x-here.x)>1:den_walls.append_array(cells[key][1])
 for i in range(active.size()-1,-1,-1):
  var a=active[i]
  if a.k!="den":continue
  var home=den_home(a.p,den_walls)
  if home==Vector2.INF:active.remove_at(i)
  elif home!=a.p:
   active[i]=a.duplicate()
   active[i].p=home
 for spot in hydro:
  if abs(spot.x-player.x)<1300 and abs(spot.y-player.y)<1100:active.append({"k":"fish","p":spot,"h":26,"uid":"f"+str(int(spot.x))})
 clear_pending()
 worst=maxi(worst,Time.get_ticks_usec()-timer)

var vault=-1
var room_center=Vector2.ZERO
var room_stage=0

# Each chamber has independent cover positions. Central passage remains open.
func room_pillars():
 # Kök Labirenti: distinct cover plan for each existing stage. Gates stay centred.
 if vault==1:
  if room_stage==0:return [Vector2(-340,-72),Vector2(340,64)]
  if room_stage==1:return [Vector2(-288,-64),Vector2(278,-112),Vector2(-248,112),Vector2(310,50)]
  return [Vector2(-318,-26),Vector2(318,26)]
 if room_stage==0:return [Vector2(-350,-48),Vector2(350,-48)]
 if room_stage==1:return [Vector2(-292,-85),Vector2(292,-85),Vector2(-292,83),Vector2(292,83)]
 return [Vector2(-376,-132),Vector2(376,-132)]

func valid(p):
 if vault>=0:
  var offset=p-room_center
  if abs(offset.x)>=484 or abs(offset.y)>=214:return false
  for pillar in room_pillars():
   if Rect2(pillar-Vector2(40,13),Vector2(80,29)).has_point(offset):return false
  return true
 if p.x<MINIMUM.x or p.x>MAXIMUM.x or p.y<MINIMUM.y or p.y>MAXIMUM.y:return false
 if water(p):
  if abs(p.x-river_x(p.y))>102:return false
  var ok=false
  for b in bridges:
   if abs(p.y-b.y)<=16:ok=true
  if not ok:return false
 for wall in walls:
  if wall.has_point(p):return false
 # Actors may roam within the already-loaded outer columns. Check only the two
 # relevant fringe columns, including a tree's 13-world-pixel footprint spill.
 # Inner player movement and room branches retain their existing fast path.
 var row=floori(p.y/TILE)
 for x in [center.x-2,center.x+2]:
  if p.x<x*TILE-14 or p.x>(x+1)*TILE+14:continue
  for y in range(row-1,row+2):
   var cell_key=Vector2i(x,y)
   if not cells.has(cell_key):continue
   for wall in cells[cell_key][1]:
    if wall.has_point(p):return false
 return true

# Exact swept segment entry into the existing axis-aligned solid footprints.
# > 1 means no entry. Closed segments prevent thin-wall and corner tunnelling.
func projectile_rect_entry(from:Vector2,to:Vector2,rect:Rect2)->float:
 var delta=to-from
 var enter=0.0
 var leave=1.0
 for axis in 2:
  if absf(delta[axis])<0.000001:
   if from[axis]<rect.position[axis] or from[axis]>=rect.end[axis]:return 2.0
  else:
   var a=(rect.position[axis]-from[axis])/delta[axis]
   var b=(rect.end[axis]-from[axis])/delta[axis]
   enter=maxf(enter,minf(a,b))
   leave=minf(leave,maxf(a,b))
   if enter>leave:return 2.0
 # A point exactly on an exclusive right/bottom edge moving away is not entering.
 if leave<=0.0 and not rect.has_point(from):return 2.0
 return enter

func projectile_barrier(from:Vector2,to:Vector2)->float:
 var first=2.0
 if vault>=0:
  var a=from-room_center
  var b=to-room_center
  if absf(a.x)>=484.0 or absf(a.y)>=214.0:return 0.0
  var delta=b-a
  # Keep the room perimeter solid, even when a tick ends beyond the room.
  for axis in 2:
   var edge=484.0 if axis==0 else 214.0
   if absf(b[axis])>=edge and absf(delta[axis])>0.000001:
    first=minf(first,clampf((signf(b[axis])*edge-a[axis])/delta[axis],0.0,1.0))
  for pillar in room_pillars():
   first=minf(first,projectile_rect_entry(a,b,Rect2(pillar-Vector2(40,13),Vector2(80,29))))
  return first
 # Only actual solid footprints block projectiles in the overworld, not water.
 var swept=Rect2(from,to-from).abs()
 for wall in walls:
  if swept.intersects(wall,true):
   first=minf(first,projectile_rect_entry(from,to,wall))
   if first==0.0:return first
 # Tree footprints in the loaded outer columns are not in the actor collision list.
 for key in cells:
  if abs(key.x-center.x)<=1:continue
  var cell_rect=Rect2(Vector2(key)*TILE,Vector2(TILE,TILE)).grow(20.0)
  if not swept.intersects(cell_rect,true):continue
  for wall in cells[key][1]:
   if swept.intersects(wall,true):
    first=minf(first,projectile_rect_entry(from,to,wall))
 return first

var tile_center=Vector2i(-100,-100)
var tile_art_v23=false
var tile_art_v24=false
var tile_art_v25=false
var tile_art_v26=false
var tile_art_v27=false
func keep_tiles():
 var c=Vector2i(((player+Vector2(12000,9600))/1200).floor())
 if c==tile_center and tile_art_v23==art_pipeline_v23 and tile_art_v24==art_manual_v24 and tile_art_v25==art_manual_v25 and tile_art_v26==art_manual_v26 and tile_art_v27==art_manual_v27:return
 tile_center=c
 tile_art_v23=art_pipeline_v23
 tile_art_v24=art_manual_v24
 tile_art_v25=art_manual_v25
 tile_art_v26=art_manual_v26
 tile_art_v27=art_manual_v27
 for key in cache.keys():
  if not key.begins_with("land"):continue
  var n=int(key.substr(7 if (key.begins_with("landv23") or key.begins_with("landv24") or key.begins_with("landv25") or key.begins_with("landv26") or key.begins_with("landv27")) else (9 if key.begins_with("landpilot") else 4)))
  if abs(n%24-c.x)>1 or abs(int(n/24)-c.y)>1 or (n in V23_TERRAIN_TILES and key!=pilot_terrain_key(n)):
   cache.erase(key)
   if land_keys.has(key):
    cpu.erase(land_keys[key])
    land_keys.erase(key)
 for j in range(maxi(0,c.y-1),mini(16,c.y+2)):
  for i in range(maxi(0,c.x-1),mini(24,c.x+2)):
   tex(pilot_terrain_key(j*24+i))

# Front bridge support locations derived from actual 544x250 bridge source,
# scaled to the existing 268x120 render. Draw under deck; no reflection/shader.
func v23_bridge_foot_contacts(a:Vector2):
 if not art_pipeline_v23 or absf(a.y-900.0)>0.1:return
 for i in 5:
  var p=a+Vector2([-126,-60,0,60,126][i],60)
  if not water(p):continue
  bar(p-Vector2(7,1),14,2,"142e35" if art_manual_v27 else "2d4652")
  var phase=posmod(floori(t*5.0)+i,3)
  var radius=10+phase*4
  var rise=2+phase*2
  var tint="7eb7cc" if phase==0 else ("5b94ab" if phase==1 else "426d7c")
  if art_manual_v27:tint="537c83" if phase==0 else ("3b6571" if phase==1 else "2a515d")
  for q in [p+Vector2(-radius+2,2),p+Vector2(radius-4,2),p+Vector2(-radius*0.45,-rise),p+Vector2(radius*0.12,-rise),p+Vector2(-radius*0.40,rise+3),p+Vector2(radius*0.15,rise+3)]:
   if water(q) and water(q+Vector2(4,0)):bar(q,4,2,tint)

func ground():
 keep_tiles()
 var index=Vector2i(((origin+Vector2(12000,9600))/1200).floor())
 var last=Vector2i(((origin+Vector2(frame_size)-Vector2.ONE+Vector2(12000,9600))/1200).floor())
 for j in range(index.y,last.y+1):
  for i in range(index.x,last.x+1):
   if i>=0 and i<24 and j>=0 and j<16:put(pilot_terrain_key(i+j*24),Vector2(i*1200-11400,j*1200-8400),1200)
 for a in ground_things:
  if abs(camera.position.x-a[0].x)<view_size.x*0.5+26 and abs(camera.position.y-a[0].y)<view_size.y*0.5+25:
   # New walkable material should not have inherited grass/flake props painted above it.
   if a[1].begins_with("tuft") or a[1].begins_with("flake"):
    if lanes(a[0])<=0 and generation_lanes(a[0])>0:continue
    if art_v23_at(a[0]) and not art_v23_road_clear(a[0],maxf(6.0,a[2]*0.32) if art_manual_v27 else maxf(4.0,a[2]*0.22)):continue
   if a[1].begins_with("forest"):
    if art_manual_v27 and art_v23_at(a[0]) and not art_v23_road_clear(a[0],maxf(6.0,a[2]*0.32)):continue
    forest_plant_draw(a[1],a[0],a[2])
    continue
   var wind=sin(t*2.4-a[0].x*0.01+a[0].y*0.005)
   var tuft=a[1].begins_with("tuft")
   var h=a[2] if not tuft or a[0].distance_squared_to(player)>410 else int(a[2]*0.58)
   put(a[1],a[0]+Vector2(round(wind) if tuft else 0,0),h)
 if abs(player.x-1780)<877:
  for i in 102:
   var y=fposmod(i*51.2+t*(30+i%15)-origin.y,696)+origin.y-24
   var x=river_x(y)+sin(i*91.4)*80+cos(y/36+i)*4
   var local_water=art_pipeline_v23 and y>400 and y<1400 and x>1510 and x<2150
   if art_manual_v27 and local_water:
    # 34 of the 102 original phases retained; no large pale surface scratches.
    if i%3!=0:continue
    if not water(Vector2(x,y)):continue
    bar(Vector2(x,y),grid_size(3+i%4),GRID,"537c83" if i%9==0 else "3b6571")
    continue
   var tint=("7eb7cc" if i%4 else "5b94ab") if local_water else ("6ccdc9" if i%4 else "369da7")
   bar(Vector2(x,y),int(5+4*sin(t*3+i))+1,1,tint)
  for a in bridges:
   put("shade",a+Vector2(0,81),96,false,350)
   v23_bridge_foot_contacts(a)
   put("house3",a+Vector2(0,60),120,false,267)
 for l in LAKES:
  if abs(l.x-player.x)>1580 or abs(l.y-player.y)>1200:continue
  for j in 235:
   var a=Vector2(l.x,l.y)+Vector2(l.z*cos(j*4.64),l.w*sin(j*4.64))*(0.94*sqrt(fposmod(j*0.361,1.0)))
   a.x+=sin(t+j)*8
   if a.distance_squared_to(player)<510000:bar(a,9+int(8*sin(t*1.6+j)),2,"49babe" if j%3 else "438ca7")
 # Sparse, moving cloud shadows affect only the ground; let the terrain still read.
 for i in 3:
  var p=Vector2(fposmod(t*32+784*i-origin.x,2470)-470,418+225*sin(i*19+t*0.22))
  put("env_cloud",origin+p,420,false,680)
 for a in footprints:bar(a[0],5,3,"a1b5cc" if a[2]==2 else "b57a50")

func sky(dt):
 var b=biome(player)
 trail_time-=dt
 if b in [2,5] and trail_time<=0 and (footprints.is_empty() or footprints.back()[0].distance_to(player)>13):
  footprints.append([player+Vector2(-4 if footprints.size()%2 else 4,0),t,b])
  trail_time=0.084
 while footprints and t-footprints[0][1]>2.6:footprints.pop_front()

func weather():
 var b=biome(player)
 if b in [0,1,3,4]:
  atmosphere()
 else:
  for j in 118:
   var x=fposmod(j*151+t*(42 if b==2 else 132),frame_size.x+68)-34
   var y=fposmod(j*67+t*(58 if b==2 else -29)+12*cos(j+t*2),695)-30
   var p=origin+Vector2(x+14*sin(j+t*2.3),y)
   bar(p,2+j%3,2,"ffffff" if b==2 else ("ffab55" if b==6 else "ffda89"))

const CITY_NAMES=["Şafak Hisarı","Yeşilhisar","Buz Tacı","Sazliman","Kehribar","Güneşhan","Külkemer"]
const CITY_TRADES=["Sancak meydanı","Okçular korusu","Kristal avlusu","Kayıkçı çarşısı","Hasat pazarı","Tüccar divanı","Demir ocakları"]
const VAULT_NAMES=["Kırık Mahzen","Kök Labirenti","Ayaz Mezarı","Batık Mezar","Reçine Kuyusu","Kum Tapınağı","Köz Ocağı"]
const TINT=["eb7550","77df94","99dcff","e3aafa","ffba4e","54e5cf","ff7343"]
const TRAVEL_ORDER=[28,25,24,23,22,27,26]
const SPOTS=["Zindan","Kule","Mezarlık","Göl"]
const SHORE=["Çınar Gölü","Geyik Suyu","Buz Aynası","Sazgöl","Bal Gölü","Serap Gölü","Kara Göl"]

func planned_site(p,pad=0):
 for i in 7:
  var d=(p-CITIES[i]).abs()
  if d.x<670+pad and d.y<530+pad:return true
  for a in LANDMARKS[i]:
   if p.distance_squared_to(a)<(295+pad)*(295+pad):return true
 return false

func city_place(k,p,h,w=0,depth=0):
 var a={"p":p,"h":h,"k":k,"station":-4,"walk":w==0}
 if w>0:a.base=Rect2(p-Vector2(w*0.5,depth),Vector2(w,depth))
 sites.append(a)

func build_cities():
 for i in 7:
  var p=CITIES[i]
  var landmark=["fort8","war2","fort1","fort4","fort3","fort6","fort7"][i]
  var tree=["crown0","crown8","flora0","flora4","crown1","flora8","flora7"][i]
  var side=1 if i in [1,3,5] else -1
  var key="cityBlock"+str(i*3+1)
  city_place(key,p+Vector2([0,-97,0,93,-57,0,0][i],[-153,-156,-184,-144,-146,-160,-170][i]),221,171,56)
  city_place(landmark,p+Vector2([184,217,204,265,232,188,242][i]*side,[-90,-119,-109,-76,-79,-95,-116][i]),[132,145,162,166,155,152,141][i],93,39)
  city_place("cityBlock"+str(i*3+2),p+Vector2(-[190,283,204,159,171,188,242][i]*side,[-99,-66,-109,-112,-145,-95,-82][i]),154,125,44)
  for j in [-1,1]:
   for k in [-1,1]:
    var q=p+Vector2(j*[448,491,405,487,443,398,467][i],k*[135,198,177,123,144,153,186][i]+j*[0,44,0,29,-43,0,25][i])
    var variant=(i+(1 if j>0 else 0)+(2 if k>0 else 0))%3
    if variant==1:
     city_place(["fort2","fort5","fort0","fort3","house0","fort6","war1"][i],q,162,125,54)
    else:city_place("cityBlock"+str(i*3+variant),q,164,129,49)
    city_place(tree,q+Vector2(99*j,26),93 if i!=6 else 54,16,10)
    city_place("tree4",p+Vector2(j*[307,371,313,365,310,299,349][i],k*82),61,10,6)
   for k in [-2,-1,1,2]:
    var q=p+Vector2(221*k,j*413+((i*13+k*31)%46))
    city_place("cityBlock"+str(i*3+(2 if (i+k)%2 else 0)),q,154,125,52)
   var booth=p+Vector2(j*[201,252,215,240,172,166,259][i],[192,150,221,186,162,197,155][i]+j*[0,25,0,-26,31,0,21][i])
   if j==side:city_place("roadMarket"+str(i),booth,98,126,28)
   else:
    if i in [1,3,4]:
     for f in 3:city_place(tree,booth+Vector2(60*(f-1),f*15),124,18,10)
    else:city_place(["fort2","house1","fort0","fort4","house0","fort5","war1"][i],booth,151,111,44)
   for f in 3:
    city_place(["tree6","flora5","flora1","flora5","tree7","war4","flora7"][i],p+Vector2(j*(91+f*51),245),[28,38,35,32,26,29,39][i],0)
  var dungeon=LANDMARKS[i][0]
  city_place("cityVault"+str(i),dungeon-Vector2(0,38),138,152,57)
  var tower=LANDMARKS[i][1]
  city_place("cityTower"+str(i),tower-Vector2(0,36),234,82,52)
  var graves=LANDMARKS[i][2]
  for sign_x in [-1,1]:
   for r in range(3):
    for c in range(3):
     var g=graves+Vector2(sign_x*(76+c*61),r*85-85+sin(c*5+r)*11)
     city_place("cityStone"+str(i),g,47+((r*3+c+i)%3)*6,29,10)
   city_place("flora3",graves+Vector2(sign_x*213,-114),147,21,12)
   city_place("tree4",graves+Vector2(sign_x*42,74),55,12,7)
   city_place("flora7",dungeon+Vector2(sign_x*120,-22),83,34,15)
   city_place("tree4",tower+Vector2(sign_x*67,-14),63,10,6)
  city_place("fort7",graves-Vector2(0,87),124,103,35)
  city_place("war4",tower+Vector2(123,25),32)
  city_place("roadFlag0",tower-Vector2(107,22),87,9,5)
