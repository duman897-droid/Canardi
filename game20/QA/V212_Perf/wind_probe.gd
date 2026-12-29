extends SceneTree
func _initialize():call_deferred("run")
func digest(bytes:PackedByteArray):
 var h=HashingContext.new()
 h.start(HashingContext.HASH_SHA256)
 h.update(bytes)
 return h.finish().hex_encode()
func run():
 var mode=OS.get_environment("WIND_MODE")
 var path="res://QA/V212_Perf/pruned_world.gd" if mode=="pruned" else "res://QA/V212_Perf/audit_world.gd"
 var w=load(path).new()
 var camera=Camera2D.new()
 camera.name="Camera2D"
 w.add_child(camera)
 var start=Time.get_ticks_usec()
 root.add_child(w)
 var ready_us=Time.get_ticks_usec()-start
 w.set_process(false)
 var rows={}
 var total=0
 for key in w.cache:
  if key.begins_with("crown") and (key.contains("_") or key.contains("cover") or key.contains("fade")):
   var im=w.cache[key].get_image()
   im.convert(Image.FORMAT_RGBA8)
   total+=im.get_width()*im.get_height()*4
   rows[key]=digest(im.get_data())
 var masks={}
 for key in w.pilot_cover_masks:
  masks[key]=digest(w.pilot_cover_masks[key].get_data())
 print("WIND ",mode," ready_us ",ready_us," setup_us ",w.setup_us," wind_us ",w.wind_us," wind_count ",w.wind_count," asset_miss ",w.texture_miss_count," asset_miss_us ",w.texture_miss_us," generated ",rows.size()," generated_RGBA ",total)
 var folder=OS.get_environment("OUT")
 var f=FileAccess.open(folder+"/wind_hashes.json",FileAccess.WRITE)
 f.store_string(JSON.stringify({"rows":rows,"masks":masks},"\t"))
 f.close()
 # Scope predicate verified on all generated candidate pilot sector positions.
 var pilot=0
 var failures=0
 for x in range(3,9):
  for y in range(0,4):
   var cells=w.sector(Vector2i(x,y))
   for a in cells[0]:
    if a.k.begins_with("crownPilot"):
     pilot+=1
     if not w.pilot_world_area(a.p) or not w.pilot_cover_masks.has(a.k):failures+=1
 print("PILOT_GENERATED ",pilot," invalid ",failures)
 # Same actual software engine output at multiple crown gust phases.
 w.offline=true
 w.menu=""
 w.s.q=5
 w.s.tips=false
 w.s.intro_done=true
 for i in 3:
  w.player=[Vector2(2400,900),Vector2(3940,1230),Vector2(1100,948)][i]
  w.camera.position=w.player-Vector2(0,18)
  w.update_cells()
  w.clock=305.0
  w.light_time()
  for j in 3:
   w.t=2.0+j*0.72
   w.display()
   var result=w.frame.save_png(folder+"/frame_%d_%d.png"%[i,j])
   assert(result==OK)
 if w.has_method("wind_fade_key"):
  var lazy={}
  for family in ["crownPilot0","crownPilot2","crownPilot4","crownPilot8"]:
   for gust in range(-4,5):
    var key=w.wind_fade_key(family,gust)
    var im=w.cache[key].get_image()
    im.convert(Image.FORMAT_RGBA8)
    lazy[key]=digest(im.get_data())
  var lf=FileAccess.open(folder+"/lazy_hashes.json",FileAccess.WRITE)
  lf.store_string(JSON.stringify(lazy,"\t"))
  lf.close()
  print("LAZY_FALLBACK ",lazy.size())
 w.queue_free()
 await process_frame
 print("WIND_PROBE_DONE")
 quit()
