extends SceneTree
func _initialize():
 call_deferred("run")
func rss():
 var f=FileAccess.open("/proc/self/status",FileAccess.READ)
 if f==null:return -1
 while not f.eof_reached():
  var line=f.get_line()
  if line.begins_with("VmRSS:"):return int(line.replace("VmRSS:","").replace("kB","").strip_edges())
 return -1
func bytes_of(d):
 var sum=0
 var seen={}
 for tex in d.values():
  if tex is Texture2D and not seen.has(tex.get_instance_id()):
   seen[tex.get_instance_id()]=1
   sum+=tex.get_width()*tex.get_height()*4
 return sum
func stats(w,tag):
 var wind=0
 var wind_bytes=0
 var land=0
 for key in w.cache:
  if key.begins_with("crown") and (key.contains("_") or key.contains("cover") or key.contains("fade")):
   wind+=1
   wind_bytes+=w.cache[key].get_width()*w.cache[key].get_height()*4
  if key.begins_with("land"):land+=1
 print("CACHE ",tag," cache ",w.cache.size()," raw_RGBA ",bytes_of(w.cache)," wind ",wind," wind_bytes ",wind_bytes," land ",land," pixel_art ",w.pixel_art.size()," pixel_RGBA ",bytes_of(w.pixel_art)," pool ",w.pool.size()," used ",w.count," RSS_kB ",rss())
func run():
 print("ENV native Sprite2D headless/no GPU, disposable, audio disabled via CANARDI_TEST")
 var w=load("res://QA/V212_Perf/audit_world.gd").new()
 w.name="AuditWorld"
 var camera=Camera2D.new()
 camera.name="Camera2D"
 w.add_child(camera)
 var start=Time.get_ticks_usec()
 root.add_child(w)
 print("STARTUP ",Time.get_ticks_usec()-start," prepare ",w.prep_us," landscape ",w.landscape_us," setup_world ",w.setup_us," setup_cache ",w.setup_cache," setup_raw_RGBA ",w.setup_rgba)
 w.set_process(false)
 w.menu=""
 stats(w,"ready")
 w.s.q=5
 w.s.towns=[0,1,2,3,4,5,6]
 w.s.visited=[0,1,2,3,4,5,6]
 w.s.intro_done=true
 w.s.tips=false
 # Probe actual rendering path with deterministic region positions. This is not normal travel or device FPS.
 var locations=[Vector2(1100,948),Vector2(2400,900),Vector2(4200,1000),w.CITIES[0],w.CITIES[1],w.CITIES[2],w.CITIES[3],w.CITIES[4],w.CITIES[5],w.CITIES[6],Vector2(1100,948)]
 for i in locations.size():
  w.player=locations[i]
  w.camera.position=w.player-Vector2(0,18)
  var update_start=Time.get_ticks_usec()
  w.update_cells()
  var update=Time.get_ticks_usec()-update_start
  var bake_prior=w.bake_calls
  var bake_time=w.bake_us
  var display_start=Time.get_ticks_usec()
  w.display()
  var display_us=Time.get_ticks_usec()-display_start
  var samples=[]
  for n in 7:
   w.t+=0.175
   var a=Time.get_ticks_usec()
   w.display()
   samples.append(Time.get_ticks_usec()-a)
  print("ZONE ",i," p ",w.player," cells ",w.cells.size()," walls ",w.walls.size()," items ",w.props.size()," ground ",w.ground_things.size()," update_us ",update," cold_display_us ",display_us," next7_us ",samples," bake_misses ",w.bake_calls-bake_prior," bake_us ",w.bake_us-bake_time)
  stats(w,str(i))
 # Isolated collision stress: same actual barriers, measure with deterministic small segments, no gameplay changes.
 w.player=Vector2(2400,900)
 w.update_cells()
 var n=12000
 var t=Time.get_ticks_usec()
 var p=w.player
 var valid_count=0
 for i in n:
  if w.valid(p+Vector2(i%97-48,i%73-36)):valid_count+=1
 print("COLLISION valid_calls ",n," usec ",Time.get_ticks_usec()-t," valid ",valid_count," walls ",w.walls.size())
 t=Time.get_ticks_usec()
 var stopped=0
 for i in n:
  var a=p+Vector2(i%97-48,i%73-36)
  if w.projectile_barrier(a,a+Vector2(8,4))<=1.0:stopped+=1
 print("COLLISION projectile_calls ",n," usec ",Time.get_ticks_usec()-t," stopped ",stopped," walls ",w.walls.size()," cells ",w.cells.size())
 w.queue_free()
 await process_frame
 print("PERF_AUDIT_DONE")
 quit()
