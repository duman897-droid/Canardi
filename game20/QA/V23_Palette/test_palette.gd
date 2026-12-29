extends SceneTree
func _initialize():
 call_deferred("run")
func run():
 var painter=preload("res://Painter.gd").new()
 var art=preload("res://ArtPilot.gd").new()
 var root_path=OS.get_environment("ASSET_DIR")
 var out_dir=OS.get_environment("OUT")
 var rows=[]
 var keys_ok=true
 for key in ["roadMarket0","roadMarket0fade","oathRug0","cityRoadStarterNorth","cityRoadStarterSouth","innApproach"]:
  if not painter.art_v23_key(key):keys_ok=false
 for key in ["cityRoad0","env_sun","env_mist","shade","innLight","target","blue","rune0","uiFont0","landpilot202"]:
  if painter.art_v23_key(key):keys_ok=false
 print("raw key eligibility and exclusions=",keys_ok)
 if not keys_ok:painter.free();quit(1);return
 for spec in [
  ["house2",219,220,true],["house3",120,268,true],
  ["crown0",154,152,true],["tree5",110,112,true],["tree6",32,66,true],
  ["heroAttack0_f0",52,66,true],["heroAttack2_f0",52,66,true],["crown1",154,152,true],["innSign",36,32,false],["rootKeeper0_idle",82,112,false],
  ["vaultHall1_2",704,1280,false],["forestFern0",44,64,false],["roadMarket0",98,148,false],["oathRug0",80,188,false],["cityRoadStarterNorth",232,300,false],["cityRoadStarterSouth",264,200,false],["innApproach",260,320,false]
 ]:
  var k=spec[0]
  var h=painter.grid_size(spec[1]);var w=painter.grid_size(spec[2])
  var im=Image.load_from_file(root_path+"/"+k+".png")
  var src=ImageTexture.create_from_image(im)
  var old_time=Time.get_ticks_usec()
  var before:Image
  if spec[3]:before=painter.baked(k,src,w,h).get_image()
  else:
   before=im.duplicate()
   before.convert(Image.FORMAT_RGBA8)
   before.resize(w/2,h/2,Image.INTERPOLATE_NEAREST)
  var old_us=Time.get_ticks_usec()-old_time
  var start=Time.get_ticks_usec()
  var candidate=painter.baked(k,src,w,h,true,spec[3]).get_image()
  var cold_us=Time.get_ticks_usec()-start
  start=Time.get_ticks_usec()
  var same=painter.baked(k,src,w,h,true,spec[3]).get_image()
  var cache_us=Time.get_ticks_usec()-start
  var alpha_ok=true
  var palette_ok=true
  var before_bytes=before.get_data()
  var candidate_bytes=candidate.get_data()
  var max_s=0.0
  var counts={}
  for i in range(0,before_bytes.size(),4):
   if before_bytes[i+3]!=candidate_bytes[i+3]:alpha_ok=false
   if candidate_bytes[i+3]==0:continue
   var col=Color8(candidate_bytes[i],candidate_bytes[i+1],candidate_bytes[i+2],255)
   var id=col.to_html(false)
   counts[id]=true
   if id not in art.COLORS:palette_ok=false
   max_s=maxf(max_s,col.s)
  var cached=(candidate.get_data()==same.get_data())
  print(k," alpha=",alpha_ok," palette=",palette_ok," cache=",cached," colors=",counts.size()," sat=",max_s," old_us=",old_us," v23_us=",cold_us," cache_us=",cache_us)
  if not alpha_ok or not palette_ok or not cached or (not art.actor_art(k) and max_s>0.48001):
   printerr("FAIL ",k)
   painter.free()
   quit(1)
   return
  before.save_png(out_dir+"/"+k+"_off.png")
  candidate.save_png(out_dir+"/"+k+"_on.png")
 print("PASS 17/17 asset alpha, palette membership, cache identity; no GPU/phone/FPS test")
 painter.free()
 quit()
