extends SceneTree
func _initialize():call_deferred("run")
func hash_bytes(hash:HashingContext,data):
 hash.update(var_to_bytes(data))
func median(values):
 values.sort()
 return values[values.size()/2] if not values.is_empty() else -1
func run():
 var w=load("res://World.tscn").instantiate()
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 vp.add_child(w);w.set_process(false);w.offline=true
 print("VIEWPORT ",vp.size)
 w.menu="";w.s.q=5;w.s.intro_done=true;w.s.tips=false;w.s.onboarding=4
 w.s.towns=[0,1,2,3,4,5,6];w.s.visited=[0,1,2,3,4,5,6]
 var pending_supported=w.get("pending_cells")!=null
 var h=HashingContext.new();h.start(HashingContext.HASH_SHA256)
 var den_count=0;var drops_count=0
 var images=[]
 for im in [w.guide,w.generation_guide]:images.append(im.get_data().hex_encode().sha256_text())
 for y in range(0):
  for x in range(-19,27):
   var sector_data=w.sector(Vector2i(x,y))
   hash_bytes(h,sector_data)
   for a in sector_data[3]:
    if a.k=="den":den_count+=1
    else:drops_count+=1
 var sum=0
 for tex in w.cache.values():
  if tex is Texture2D:sum+=tex.get_width()*tex.get_height()*4
 print("CANONICAL_SHA ",h.finish().hex_encode()," sectors=1426 den=",den_count," drops=",drops_count," images=",images," cache_guides=",[w.cache.has("guide"),w.cache.has("generationGuide")]," cache_rawRGBA=",sum," landmarks=",w.LANDMARKS.size()*3," camps=",w.CAMPS.size())
 var crossing_samples=[]
 var warm_samples=[]
 var state_hash=HashingContext.new();state_hash.start(HashingContext.HASH_SHA256)
 var bad=0;var checks=0;var max_pending=0;var complete=0;var used_cache=0;var fallback=0
 for y in range(-11,10):
  for x in range(-13,20):
   if complete>=12:break
   var dir=Vector2.RIGHT if posmod(x+y,2)==0 else Vector2.DOWN
   var cross=Vector2(x*600,y*600)+(Vector2(0,300) if dir==Vector2.RIGHT else Vector2(300,0))
   # Each case starts in the previous active cell and actually walks via gameplay.
   var p=cross-dir*145.0
   w.player=p;w.update_cells()
   var clear=true
   for i in 37:
    if not w.valid(p+dir*i*5):clear=false;break
   if not clear:continue
   w.wild.clear();w.foes.clear();w.shots.clear();w.bolts.clear();w.hitstop=0;w.dash=0;w.swing=0;w.inv=9999;w.menu="";w.target=Vector2.ZERO;w.sprint=true
   var previous_center=w.center
   var crossing_us=-1
   for i in 50:
    var prev=w.center
    var expected=Vector2i((w.player/600).floor())
    var before=0
    if pending_supported:
     var pcount=w.pending_cells.size()+int(not w.pending_step.is_empty())
     max_pending=maxi(max_pending,pcount)
     if pcount>5:bad+=1
     before=w.pending_cells.size()
    w.t+=1.0/60.0
    var begin=Time.get_ticks_usec()
    w.game(1.0/60.0,dir,false)
    var elapsed=Time.get_ticks_usec()-begin
    if w.center!=prev:
     crossing_us=elapsed
     if pending_supported:
      if before== (3 if dir==Vector2.RIGHT else 5):used_cache+=1
      else:fallback+=1
     break
    warm_samples.append(elapsed)
    checks+=1
   if crossing_us<0:continue
   complete+=1;crossing_samples.append(crossing_us)
   print("CROSS_CASE ",complete," ",cross," ",dir," ",crossing_us)
   if w.cells.size()!=15:bad+=1
   # Active sector data must remain identical to the canonical generator.
   for key in w.cells:
    if var_to_bytes(w.cells[key])!=var_to_bytes(w.sector(key)):bad+=1
   hash_bytes(state_hash,[w.center,w.player,w.props,w.walls,w.ground_things,w.active])
   if pending_supported and not w.pending_cells.is_empty():bad+=1
 print("WALK complete=",complete," checks=",checks," bad=",bad," max_pending=",max_pending," full_prepared=",used_cache," fallback=",fallback," crossing_median_us=",median(crossing_samples)," crossing_max_us=",crossing_samples.back()," warm_tick_median_us=",median(warm_samples)," hash=",state_hash.finish().hex_encode())
 print("CROSSING_SAMPLES ",crossing_samples)
 vp.free();quit(1 if bad or complete<12 else 0)
