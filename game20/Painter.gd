extends Node2D

# The game uses Sprite2D instances in world space. The optional offline recorder
# reuses the same textures, ordering, positions and regions in Godot Image.
const MID=Vector2(576,324)
const DESIGN_SIZE=Vector2(1152,648)
var view_size=DESIGN_SIZE
var frame_size=Vector2i(DESIGN_SIZE)
var frame_origin=Vector2.ZERO
var safe_rect=Rect2(Vector2.ZERO,DESIGN_SIZE)
var ui_scale=1.0
var drawing_ui=false
var control_alpha=1.0

func layout_safe_rect():
 var result=Rect2(Vector2.ZERO,view_size)
 # Android landscape safe area is screen pixels; map to expanded logical viewport.
 if OS.has_feature("android") or OS.has_feature("ios"):
  var window_size=Vector2(get_window().size)
  var safe=DisplayServer.get_display_safe_area()
  if window_size.x>0 and window_size.y>0 and safe.has_area():
   var pixels_to_scene=view_size/window_size
   var local=Rect2(Vector2(safe.position)*pixels_to_scene,Vector2(safe.size)*pixels_to_scene)
   var clipped=result.intersection(local)
   if clipped.size.x>0 and clipped.size.y>0:result=clipped
 return result

func refresh_layout():
 view_size=get_viewport().get_visible_rect().size
 # The null headless display reports a square dummy Window. Keep existing QA at 16:9; explicit SubViewport tests use their own exact logical size.
 if get_viewport()==get_tree().root and DisplayServer.get_name()=="headless":view_size=DESIGN_SIZE
 if view_size.x<=0 or view_size.y<=0:view_size=DESIGN_SIZE
 # Keep an even origin for the 2×2 world grid, including fractional desktop sizes.
 frame_size=Vector2i(ceili(view_size.x/4.0)*4,ceili(view_size.y/4.0)*4)
 set_safe_rect(layout_safe_rect())
 if offline and (frame==null or frame.get_size()!=frame_size):
  frame=Image.create_empty(frame_size.x,frame_size.y,false,Image.FORMAT_RGBA8)

func set_safe_rect(area:Rect2):
 safe_rect=area
 ui_scale=minf(1.0,minf(area.size.x/DESIGN_SIZE.x,area.size.y/DESIGN_SIZE.y))

func ui_offset(anchor="center"):
 var room=safe_rect.size-DESIGN_SIZE*ui_scale
 var x=room.x/2.0
 if anchor=="left":x=0.0
 if anchor=="right":x=room.x
 return safe_rect.position+Vector2(x,room.y/2.0)

func ui_local(pos,anchor="center"):
 return (pos-ui_offset(anchor))/ui_scale

func ui_screen(pos,anchor="center"):
 return ui_offset(anchor)+pos*ui_scale

func set_ui_anchor(anchor="center"):
 drawing_ui=true
 origin=frame_origin+ui_offset(anchor)

func end_ui():
 drawing_ui=false
 origin=frame_origin

func full_bar(y,h,color):
 var previous=drawing_ui
 drawing_ui=false
 bar(frame_origin+Vector2(0,y),frame_size.x,h,color)
 drawing_ui=previous
var cache={}
var pool=[]
var count=0
var offline=false
var frame:Image
var origin=Vector2.ZERO
var cpu={}
var letters={}
var widths={}
var camera:Camera2D

# Visual grid only. Gameplay coordinates and HUD remain full resolution.
const GRID=2
var in_world=false
var pixel_art={}
var art_pipeline_v23=true
var art_manual_v24=true
var art_manual_v25=true
var art_manual_v26=true
var art_manual_v27=true
var _art_pilot=preload("res://ArtPilot.gd").new()

# Subclass supplies the world-anchor scope. Default Painter never alters assets.
func art_v23_at(_p):
 return false

func art_v23_asset_at(_key:String,p:Vector2)->bool:
 return art_v23_at(p)

func art_v23_key(k:String)->bool:
 # Keep ground sectors/transitions, roads, UI, lighting and combat effects out.
 # Existing raw-native furnishings and keeper use palette without old alpha gates.
 return solid_art(k) or (k.begins_with("inn") and k!="innLight") or k.begins_with("rootKeeper") or k.begins_with("vaultHall1_") or k=="vaultPillar1" or k.begins_with("forest") or k.begins_with("guideMaster") or k.begins_with("cityRoadStarter") or k.begins_with("oathRug") or k.begins_with("roadMarket") or k.begins_with("cityBlock") or k.begins_with("cityHall") or k.begins_with("cityTower") or k.begins_with("cityVault") or k.begins_with("oathStone") or k.begins_with("roadCart") or k.begins_with("roadMill") or k.begins_with("roadSail") or k.begins_with("roadGrain") or k.begins_with("roadFlag") or k.begins_with("rootDebt")
var labels=[]
var land_keys={}
var grid_draws=0
# Separate menu time: no combat/world simulation advances behind a paused panel.
var ui_motion=false
var ui_age=0.0

func menu_bob(amplitude,frequency=3.0):
 return roundi(sin(ui_age*frequency)*amplitude) if ui_motion else 0

func panel_trim(x,y,w,h,style):
 if not ui_motion or in_world:return
 var top=origin+Vector2(x-w/2.0,y-h/2.0)
 if (h>=200 and w>=280) or (h>=110 and w>=600):
  # An opening flourish, followed by two slow opposite traveling highlights.
  var reveal=smoothstep(0.0,0.30,ui_age)
  var lane=w-48
  var length=roundi(44*reveal)
  var progress=fposmod(ui_age*0.38,1.0)
  var px=24+roundi((lane-length)*progress)
  var line=roundi(lane*reveal)
  if line>0:
   bar(top+Vector2((w-line)/2.0,10),line,2,"a27a4d")
   bar(top+Vector2((w-line)/2.0,h-12),line,2,"765638")
  if length>0:
   bar(top+Vector2(px,10),length,2,"ffe1a1")
   bar(top+Vector2(w-px-length,h-12),length,2,"d4ac76")
 elif style==1 and w>=95 and h>=35:
  # Highlight only enabled/active cards; text and touch rectangles remain static.
  var color=["52a698","78daca","b0f9df","78daca"][int(ui_age*5)%4]
  var length=mini(w-24,18+roundi(12*(1.0+sin(ui_age*3.0))))
  bar(top+Vector2((w-length)/2.0,5),length,2,color)


func grid_size(v):
 return maxi(GRID,roundi(float(v)/GRID)*GRID)

# All native variants are fixed-size, original-alpha artwork; no shared source is mutated.
const V26_NATIVE_KEYS=["house0_204x202","house1_212x206","housePilot0_180x178","housePilot2_190x190","house3_268x120","tree6_66x32"]
func v26_native_id(k:String,w:int,h:int)->String:
 var exact=k+"_"+str(w)+"x"+str(h)
 if exact in V26_NATIVE_KEYS:return exact
 var base=k.trim_suffix("fade")
 var id=base+"_"+str(w)+"x"+str(h)
 return id if id in V26_NATIVE_KEYS else ""

func v26_native_texture(id:String,base:Texture2D):
 var path="res://art/v26_manual/"+id+".png"
 if not ResourceLoader.exists(path):return base
 var alt=load(path)
 if alt==null or alt.get_size()!=base.get_size():return base
 var before=base.get_image().get_data()
 var after=alt.get_image().get_data()
 if before.size()!=after.size():return base
 for j in range(3,before.size(),4):
  if before[j]!=after[j]:return base
 return alt

# Copy into Painter.gd. Existing alpha is untouched; native RGB only.
const V27_AUTUMN_RED=["512929","853328","ad4429","d85d32","ed8550"]
const V27_AUTUMN_GOLD=["604127","92572a","c3782e","e39d3c","f0c365"]
const V27_AZURE=["244c68","246f9b","2b9fc7","60cce0","b8eee9"]
const V27_MOSS=["263e2d","385b3e","4f7d4c","6ca35f","a2cf73"]
func v27_nature_key(k:String)->bool:
 return k=="tree8" or k.begins_with("crown1_") or k.begins_with("crown1cover") or k.begins_with("crown1fade")

func v27_nature_restore(k:String,source:PackedByteArray,mapped:PackedByteArray,w:int,h:int)->PackedByteArray:
 # Palette additions are local focal material swatches; V23's global environment
 # ramp remains unchanged. No extra sprites, textures per frame or alpha changes.
 if source.size()!=mapped.size():return mapped
 var autumn=k!="tree8"
 var result=mapped
 for y in h:
  var fy=(float(y)+0.5)/h
  for x in w:
   var j=(y*w+x)*4
   if source[j+3]==0 or result[j+3]==0:continue
   var r=int(source[j]);var g=int(source[j+1]);var b=int(source[j+2])
   var fx=(float(x)+0.5)/w
   var col=""
   if autumn:
    # Warm leaf surfaces only; the trunk and roots retain identical V23 colors.
    # Outer lower red leaf lobes are allowed down to .74; central warm bark
    # below the fork is excluded. Source still drives volume and local shading.
    if (fy<0.51 or (fy<0.74 and absf(fx-0.5)>0.16)) and r>80 and r>b+35 and r>b*1.30 and r-g>-14 and maxi(r,g)-mini(r,mini(g,b))>62:
     var gold=(g*100>=r*58 and g>b+22)
     var lum=0.28*r+0.55*g+0.17*b
     var band=0 if lum<53 else (1 if lum<88 else (2 if lum<129 else (3 if lum<177 else 4)))
     col=(V27_AUTUMN_GOLD if gold else V27_AUTUMN_RED)[band]
   else:
    # Source azure caps and stalks are distinguishable from stone or ordinary
    # wet moss by color and the original group bounds. Keep bright cores small.
    if fx>0.20 and fx<0.78 and fy>0.27 and fy<0.88 and g>r+28 and b>r+34 and g>80 and b>100:
     var lum=0.45*g+0.55*b
     var band=0 if lum<111 else (1 if lum<150 else (2 if lum<198 else (3 if lum<234 else 4)))
     if band==4 and r<100:band=3
     col=V27_AZURE[band]
    # Existing chartreuse foliage remains living green rather than acid yellow;
    # actual darker stem/stone and alpha are never rewritten.
    elif g>=r*0.89 and g>b+49 and g>84 and maxi(r,g)-b>70:
     var lum=0.22*r+0.60*g+0.18*b
     var band=1 if lum<103 else (2 if lum<148 else (3 if lum<191 else 4))
     col=V27_MOSS[band]
   if col!="":
    var c=Color(col)
    result[j]=c.r8;result[j+1]=c.g8;result[j+2]=c.b8
 return result

func baked(k,a,w,h,pilot=false,legacy_baked=true):
 # The old key stays exact for OFF; candidate keys cannot contaminate old/other regions.
 var manual_inn=pilot and art_manual_v24 and k in ["house2","house2fade"] and w==220 and h==220
 var manual26=v26_native_id(str(k),w,h) if art_manual_v26 and pilot else ""
 var nature27=pilot and art_manual_v27 and legacy_baked and v27_nature_key(str(k))
 var key=str(k)+"@"+str(w)+"x"+str(h)+("@v23" if pilot else "")+("@raw" if pilot and not legacy_baked else "")+("@v24" if manual_inn else "")+("@v26" if manual26!="" else "")+("@nature27" if nature27 else "")
 if pixel_art.has(key):return pixel_art[key]
 if pilot:
  var prepared=_art_pilot.prebaked(k,a,w,h,legacy_baked)
  if prepared!=null:
   if manual_inn and k=="house2":
    var manual=manual_inn_texture(prepared)
    if manual!=null:
     pixel_art[key]=manual
     return manual
   if manual26!="" and not str(k).ends_with("fade"):prepared=v26_native_texture(manual26,prepared)
   pixel_art[key]=prepared
   return prepared
 var im=a.get_image().duplicate()
 im.convert(Image.FORMAT_RGBA8)
 if pilot and not legacy_baked:
  im.resize(w/GRID,h/GRID,Image.INTERPOLATE_NEAREST)
  var native=_art_pilot.remap(im.get_data(),w/GRID,h/GRID,k,false)
  var mapped=ImageTexture.create_from_image(Image.create_from_data(w/GRID,h/GRID,false,Image.FORMAT_RGBA8,native))
  if manual26!="" and not str(k).ends_with("fade"):mapped=v26_native_texture(manual26,mapped)
  pixel_art[key]=mapped
  return mapped
 var detail=im.duplicate()
 detail.resize(w/GRID,h/GRID,Image.INTERPOLATE_NEAREST)
 var point=detail.get_data()
 im.resize(w/GRID,h/GRID,Image.INTERPOLATE_LANCZOS)
 var bytes=im.get_data()
 var faded=k.contains("fade")
 var canopy_only=k.begins_with("crown") and k.contains("cover")
 for j in range(0,bytes.size(),4):
  var opacity=bytes[j+3]
  if opacity<(38 if faded or canopy_only else 102):
   bytes[j+3]=0
   continue
  bytes[j+3]=87 if faded or (canopy_only and opacity<150) else 255
  for channel in 3:
   var v=bytes[j+channel]
   if point[j+3]>150:v=lerpf(float(v),float(point[j+channel]),0.33 if h>70 else 0.17)
   if pilot:bytes[j+channel]=clampi(roundi(v),0,255)
   else:bytes[j+channel]=clampi(roundi((v-100)*1.13+100)/8*8,0,255)
 var nature_source=bytes.duplicate() if nature27 else PackedByteArray()
 if pilot:bytes=_art_pilot.remap(bytes,w/GRID,h/GRID,k,h>70)
 if nature27:bytes=v27_nature_restore(str(k),nature_source,bytes,w/GRID,h/GRID)
 # Fade retains the exact V23 alpha mask. Only the native RGB artwork changes.
 if manual_inn and k=="house2fade":
  var base=_art_pilot.prebaked("house2",tex("house2"),220,220,true)
  if base!=null:
   var manual=manual_inn_texture(base)
   if manual!=null:
    var rgb=manual.get_image().get_data()
    for j in range(0,bytes.size(),4):
     if bytes[j+3]>0 and rgb[j+3]>0:
      bytes[j]=rgb[j];bytes[j+1]=rgb[j+1];bytes[j+2]=rgb[j+2]
 if manual26!="" and str(k).ends_with("fade"):
  var base_key=str(k).trim_suffix("fade")
  var normal=baked(base_key,tex(base_key),w,h,true,legacy_baked).get_image().get_data()
  if normal.size()==bytes.size():
   for j in range(0,bytes.size(),4):
    if bytes[j+3]>0 and normal[j+3]>0:
     bytes[j]=normal[j];bytes[j+1]=normal[j+1];bytes[j+2]=normal[j+2]
 var texture=ImageTexture.create_from_image(Image.create_from_data(w/GRID,h/GRID,false,Image.FORMAT_RGBA8,bytes))
 if manual26!="" and not str(k).ends_with("fade"):texture=v26_native_texture(manual26,texture)
 pixel_art[key]=texture
 return texture

# A single native-pixel adaptation of the locally approved inn. V23 source
# alpha is a hard guard; if either texture differs, keep the known baseline.
func manual_inn_texture(base:Texture2D):
 var key="v24_inn_manual_verified"
 if cache.has(key):return cache[key]
 var path="res://art/v24_manual/house2_220x220.png"
 if not ResourceLoader.exists(path):return null
 var candidate=load(path)
 if candidate==null or candidate.get_size()!=base.get_size():return null
 var before=base.get_image().get_data()
 var after=candidate.get_image().get_data()
 if before.size()!=after.size():return null
 for j in range(3,before.size(),4):
  if before[j]!=after[j]:return null
 cache[key]=candidate
 return candidate

func solid_art(k):
 return k.begins_with("house") or k.begins_with("crown") or k.begins_with("fort") or k.begins_with("war") or k.begins_with("tree") or k.begins_with("old") or k.begins_with("hero") or k.begins_with("mob") or k.begins_with("beast") or k.begins_with("life") or k.begins_with("flora") or k.begins_with("tuft") or k.begins_with("pet") or k=="rail" or (k.length()>1 and k[0] in ["w","a","i"] and k.substr(1).is_valid_int())

func end_world():
 if offline and has_method("_grid_check_qa"):call("_grid_check_qa")
 in_world=false
 for entry in labels:
  if entry.size()==2:label_at(entry[0],entry[1])
  else:
   var previous=control_alpha
   control_alpha=entry[2]
   label_at(entry[0],entry[1])
   control_alpha=previous
 labels.clear()

func prepare():
 art_pipeline_v23=not OS.get_cmdline_user_args().has("--art-v23-off") and not OS.get_cmdline_args().has("--art-v23-off")
 art_manual_v24=art_pipeline_v23 and not OS.get_cmdline_user_args().has("--art-v24-off") and not OS.get_cmdline_args().has("--art-v24-off")
 art_manual_v25=art_manual_v24 and not OS.get_cmdline_user_args().has("--art-v25-off") and not OS.get_cmdline_args().has("--art-v25-off")
 art_manual_v26=art_manual_v25 and not OS.get_cmdline_user_args().has("--art-v26-off") and not OS.get_cmdline_args().has("--art-v26-off")
 art_manual_v27=art_manual_v26 and not OS.get_cmdline_user_args().has("--art-v27-off") and not OS.get_cmdline_args().has("--art-v27-off")
 camera=$Camera2D
 var advances=[6,7,10,13,12,18,15,6,8,8,11,12,7,7,7,9,12,12,12,12,12,12,12,12,12,12,7,7,12,12,12,10,18,14,14,13,15,12,11,15,15,8,7,13,12,18,16,16,13,16,13,11,12,15,13,19,14,13,12,7,9,7,12,9,8,12,13,11,13,12,8,13,13,7,7,13,7,19,13,13,13,13,10,10,9,13,12,17,12,12,10,9,11,9,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,6,7,12,12,12,12,11,10,12,16,8,13,12,1,16,10,9,12,8,8,8,13,13,7,5,8,8,13,16,17,17,10,14,14,14,14,14,14,19,13,12,12,12,12,8,8,8,8,15,16,16,16,16,16,16,12,16,15,15,15,15,13,13,14,12,12,12,12,12,12,18,11,12,12,12,12,7,7,7,7,13,13,13,13,13,13,13,12,13,13,13,13,11,13,7,13,10,13,13,15,8,16,11,15,8,8,17,17,17,17,17,12,10,12,5]
 for tone in 4:
  var glyph=load("res://art/uiFont"+str(tone)+".png").get_image()
  glyph.convert(Image.FORMAT_RGBA8)
  for j in advances.size():
   var key=char(j+32) if j<220 else "çğıöşüÇĞİÖŞÜ•›←→↑↓✦×–â’"[j-220]
   var g=glyph.get_region(Rect2i(j%32*32,int(j/32)*36,32,36))
   widths[key]=advances[j]
   if tone==0:letters[key]=[]
   letters[key].append(ImageTexture.create_from_image(g))
 frame=Image.create_empty(1152,648,false,Image.FORMAT_RGBA8)
 refresh_layout()

func begin_frame(bounds=Rect2()):
 refresh_layout()
 var half=Vector2(frame_size)*0.5
 var center=camera.position.snapped(Vector2(GRID,GRID))
 if bounds.has_area():
  center=center.clamp(bounds.position+half,bounds.end-half)
 frame_origin=center-half
 camera.position=frame_origin+view_size*0.5
 end_ui()
 in_world=true
 grid_draws=0
 count=0

func finish_frame():
 for i in range(count,pool.size()):
  pool[i].hide()

func tex(k):
 if k is Texture2D:return k
 if not cache.has(k):cache[k]=load("res://art/"+k+".png")
 return cache[k]

# Environment-only translucent masks. Combat VFX keep their original alpha.
func ambient_mask(source,key,strength):
 var im=tex(source).get_image().duplicate()
 im.convert(Image.FORMAT_RGBA8)
 var rgba=im.get_data()
 for j in range(3,rgba.size(),4):rgba[j]=roundi(rgba[j]*strength)
 cache[key]=ImageTexture.create_from_image(Image.create_from_data(im.get_width(),im.get_height(),false,Image.FORMAT_RGBA8,rgba))

# V27 background material tier: selected native palette colors, not a frame filter.
const V27_MATTE={
 "3a302a":"282729","55463a":"4d3c32","78634e":"79553a","a4896d":"aa8255","c4af90":"d0b98a",
 "433a32":"2d2b2d","695344":"634a35","8c735a":"946a42","b59b7b":"bd955f","d9c3a1":"dac19a",
 "343941":"262d3c","515963":"414b60","75808c":"61758a","9ba3ab":"91a1b1","c1c9cd":"bccbd0",
 "263e2d":"1c342b","385b3e":"2e553b","4f7d4c":"4d7c43","6ca35f":"79a44d","a2cf73":"acd26e",
 "333245":"27263c","4d5071":"41476c","6979a0":"657da5","91a2be":"95acc4","bbc8d7":"c6d4db",
 "412b29":"3c292d","6e413b":"7f4232","a65d57":"b96343","ce7870":"d88752","e4a795":"e6ad77",
 "594833":"4c3b2b","80694c":"836039","ae925f":"c19351","d4b477":"edba61","ede0a0":"fff0b4"
}
var v27_matte_lookup={}
func v27_matte_texture(k:String,a:Texture2D):
 var token="v27mat:"+str(a.get_instance_id())
 if pixel_art.has(token):return pixel_art[token]
 if v27_matte_lookup.is_empty():
  for key in V27_MATTE:
   var c=Color(key)
   v27_matte_lookup[(c.r8<<16)|(c.g8<<8)|c.b8]=Color(V27_MATTE[key])
 var im=a.get_image()
 var rgba=im.get_data()
 for i in range(0,rgba.size(),4):
  if rgba[i+3]==0:continue
  var key=(int(rgba[i])<<16)|(int(rgba[i+1])<<8)|int(rgba[i+2])
  if v27_matte_lookup.has(key):
   var c:Color=v27_matte_lookup[key]
   rgba[i]=c.r8;rgba[i+1]=c.g8;rgba[i+2]=c.b8
 var result=ImageTexture.create_from_image(Image.create_from_data(im.get_width(),im.get_height(),false,Image.FORMAT_RGBA8,rgba))
 pixel_art[token]=result
 return result

# Three discrete pixel steps for creative local emission, no full-screen blur.
func v27_local_light(p:Vector2,size:int,strong=false):
 var key="v27_amber_"+str(strong)
 if not cache.has(key):
  var im=Image.create_empty(24,24,false,Image.FORMAT_RGBA8)
  for y in 24:
   for x in 24:
    var d=Vector2((x-11.5)/11.5,(y-12.5)/10.5).length()
    if d<0.96:
     var col=Color("b7582208") if d>0.65 else (Color("e1903213") if d>0.24 else Color("ffd56f28"))
     if strong:col.a=minf(0.20,col.a*1.20)
     im.set_pixel(x,y,col)
  cache[key]=ImageTexture.create_from_image(im)
 put(cache[key],p+Vector2(0,size/2.0),size,false,size)

# Exact five facade slots and authored village/bridge lamp posts; do not share
# native replacements with remote buildings, even if they have the same key.
const V27_FACADE_ANCHORS={"house0":Vector2(804,768),"house1":Vector2(1392,762),"house2":Vector2(850,1186),"housePilot0":Vector2(1352,1210),"housePilot2":Vector2(541,766)}
func v27_focal_texture(k:String,p:Vector2,w:int,h:int,a:Texture2D):
 var base=k.trim_suffix("fade")
 var is_facade=V27_FACADE_ANCHORS.get(base,Vector2.INF)==p
 var is_lamp=base=="tree4" and w==40 and h==66 and p.x in [721,963,1226,1470,1607,1972,2150] and int(p.y) in [840,979]
 var is_market=base=="roadMarket0" and p==Vector2(1390,1010)
 if not (is_facade or is_lamp or is_market):return a
 var token="v27focal:"+k+":"+str(a.get_instance_id())
 if pixel_art.has(token):return pixel_art[token]
 var id=(k if is_market else base)+"_"+str(w)+"x"+str(h)
 var path="res://art/v27_manual/"+id+".png"
 if not ResourceLoader.exists(path):return a
 var alt=load(path)
 if alt==null or alt.get_size()!=a.get_size():return a
 var old=a.get_image()
 var new=alt.get_image()
 old.convert(Image.FORMAT_RGBA8);new.convert(Image.FORMAT_RGBA8)
 var source=old.get_data();var candidate=new.get_data()
 # Maintain the exact old opacity, particularly the occlusion fade silhouette.
 if not k.ends_with("fade"):
  for j in range(3,source.size(),4):
   if source[j]!=candidate[j]:return a
  pixel_art[token]=alt
 else:
  for j in range(0,source.size(),4):
   if source[j+3]>0 and candidate[j+3]>0:
    source[j]=candidate[j];source[j+1]=candidate[j+1];source[j+2]=candidate[j+2]
  pixel_art[token]=ImageTexture.create_from_image(Image.create_from_data(old.get_width(),old.get_height(),false,Image.FORMAT_RGBA8,source))
 return pixel_art[token]

func put(k,p:Vector2,h:int=0,flip=false,w:int=0):
 var a=tex(k)
 if not h:h=a.get_height()
 if not w:w=roundi(h*a.get_width()/float(a.get_height()))
 if drawing_ui and not in_world:
  p=origin+(p-origin)*ui_scale
  w=maxi(1,roundi(w*ui_scale))
  h=maxi(1,roundi(h*ui_scale))
 if in_world:
  w=grid_size(w)
  h=grid_size(h)
 var top=(p-Vector2(w*0.5,h)).round()
 if in_world:top=top.snapped(Vector2(GRID,GRID))
 var q=Vector2i(top-frame_origin)
 if q.x>=frame_size.x or q.y>=frame_size.y or q.x+w<0 or q.y+h<0:return
 if in_world:
  grid_draws+=1
  if k is String:
   var legacy_baked=solid_art(k)
   var pilot=art_pipeline_v23 and (legacy_baked or art_v23_key(k)) and art_v23_asset_at(k,p)
   if legacy_baked or pilot:a=baked(k,a,w,h,pilot,legacy_baked)
   if art_manual_v27 and pilot:a=v27_focal_texture(k,p,w,h,a)
   if art_manual_v27 and pilot and not v27_nature_key(k) and (k.begins_with("crown") or k.begins_with("forest") or k.begins_with("tuft") or k.begins_with("cityBlock") or k.begins_with("cityTower") or k.begins_with("cityHall") or k.begins_with("cityRoadStarter") or k.begins_with("roadCart") or k.begins_with("roadFlag")):
    a=v27_matte_texture(k,a)
 if offline:
  var uid=str(a.get_instance_id())+"_"+str(w)+"_"+str(h)+str(flip)+("_a"+str(roundi(control_alpha*100)) if control_alpha<1.0 else "")
  if not cpu.has(uid):
   var im=a.get_image().duplicate()
   im.convert(Image.FORMAT_RGBA8)
   if in_world and im.get_size()!=Vector2i(w/GRID,h/GRID):im.resize(w/GRID,h/GRID,Image.INTERPOLATE_NEAREST)
   if im.get_width()!=w or im.get_height()!=h:im.resize(w,h,Image.INTERPOLATE_NEAREST)
   if flip:im.flip_x()
   if control_alpha<1.0:
    var bytes=im.get_data()
    for j in range(3,bytes.size(),4):bytes[j]=roundi(bytes[j]*control_alpha)
    im=Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,bytes)
   cpu[uid]=im
   if k is String and k.begins_with("land"):land_keys[k]=uid
  var pic=cpu[uid]
  frame.blend_rect(pic,Rect2i(0,0,w,h),q)
 else:
  if count>=pool.size():
   var s=Sprite2D.new()
   s.centered=false
   s.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
   add_child(s)
   pool.append(s)
  var obj=pool[count]
  count+=1
  obj.texture=a
  obj.modulate=Color(1,1,1,control_alpha)
  obj.position=top
  obj.flip_h=flip
  obj.scale=Vector2(w,h)/a.get_size()
  if in_world and a.get_width()>1 and (w!=a.get_width()*GRID or h!=a.get_height()*GRID):
   var token="grid_"+str(a.get_instance_id())+"_"+str(w)+"_"+str(h)
   if not pixel_art.has(token):
    var im=a.get_image().duplicate()
    im.resize(w/GRID,h/GRID,Image.INTERPOLATE_NEAREST)
    pixel_art[token]=ImageTexture.create_from_image(im)
   obj.texture=pixel_art[token]
   obj.scale=Vector2(GRID,GRID)
  obj.show()

func label_at(message,p:Vector2,alpha:float=1.0):
 if in_world:
  labels.append([message,p] if alpha==1.0 else [message,p,clampf(alpha,0.0,1.0)])
  return
 if alpha==1.0:write_ui(message,p,0)
 else:
  var previous=control_alpha
  control_alpha=clampf(alpha,0.0,1.0)
  write_ui(message,p,0)
  control_alpha=previous

func write_ui(message,p,tone,limit=2000):
 var width=0
 for ch in message:width+=widths.get(ch,6)
 var scale_ui=minf(1.0,float(limit)/maxi(1,width))
 var x=p.x-width*scale_ui*0.5
 for ch in message:
  var z=widths.get(ch,6)*scale_ui
  if letters.has(ch) and ch!=" ":put(letters[ch][tone],Vector2(x+z/2.0,p.y+18*scale_ui),roundi(36*scale_ui))
  x+=z

func ink(message,x,y,tone=0,limit=2000):
 write_ui(message,origin+Vector2(x,y),tone,limit)

func bar(p:Vector2,w,h,color):
 if w<1:return
 if in_world:
  w=grid_size(w)
  h=grid_size(h)
  p=p.snapped(Vector2(GRID,GRID))
 if offline:
  if drawing_ui and not in_world:
   p=origin+(p-origin)*ui_scale
   w=maxi(1,roundi(w*ui_scale))
   h=maxi(1,roundi(h*ui_scale))
  frame.fill_rect(Rect2i(Vector2i(p-frame_origin),Vector2i(w,h)),Color(color))
 else:
  if not cache.has(color):
   var a=Image.create_empty(1,1,false,Image.FORMAT_RGBA8)
   a.fill(Color(color))
   cache[color]=ImageTexture.create_from_image(a)
  put(color,p+Vector2(w*0.5,h),h,false,w)

# Cached pixel frames, drawn at their final dimensions.
func bevel(im,w,h,inset,cut,color):
 im.fill_rect(Rect2i(inset,inset+cut,w-inset*2,h-inset*2-cut*2),Color(color))
 for i in range(0,cut,2):
  var dx=inset+cut-i
  for y in [inset+i,h-inset-i-2]:im.fill_rect(Rect2i(dx,y,w-2*dx,2),Color(color))

func box(x,y,w,h,style=0):
 var key="panel_%d_%d_%d"%[w,h,style]
 if not cache.has(key):
  var im=Image.create_empty(w,h,false,Image.FORMAT_RGBA8)
  var large=h>200
  var n=12 if large else 6
  var edge=["a27a4d","51d9c6","e8b459","657b8a"][style]
  bevel(im,w,h,0,n,"080e1b")
  bevel(im,w,h,2,n-2,edge)
  bevel(im,w,h,4,n-2,"101829")
  bevel(im,w,h,6,n-2,["17253a","145154","62412b","1d2f44"][style])
  im.fill_rect(Rect2i(n+3,6,w-2*n-6,2),Color(["354761","32837a","a2703a","3b5167"][style]))
  im.fill_rect(Rect2i(n+3,h-9,w-2*n-6,3),Color("0d1a2a"))
  if large:
   for i in range(0,h-38,2):
    im.fill_rect(Rect2i(14,18+i,w-28,2),Color("1b3047").lerp(Color("0c1424"),float(i)/h))
   for u in [0,1]:
    for v in [0,1]:
     for j in 6:
      var a=5+j*2
      var b=15-j*2
      im.fill_rect(Rect2i(w-a-4 if u else a,h-b-4 if v else b,4,4),Color("ffe1a1"))
    im.fill_rect(Rect2i(22,10 if u==0 else h-12,w-44,2),Color("916940"))
  cache[key]=ImageTexture.create_from_image(im)
 put(cache[key],origin+Vector2(x,y+h/2.0),h,false,w)
 panel_trim(x,y,w,h,style)

func text(s,x,y):ink(s,x,y)

func veil():
 if not cache.has("veil"):
  var im=Image.create_empty(1,1,false,Image.FORMAT_RGBA8)
  im.fill(Color("071223aa"))
  cache.veil=ImageTexture.create_from_image(im)
 var previous=drawing_ui
 drawing_ui=false
 put(cache.veil,frame_origin+Vector2(frame_size.x/2.0,frame_size.y),frame_size.y,false,frame_size.x)
 drawing_ui=previous

func jewel(x,y,c):
 for i in 5:bar(origin+Vector2(x-5+abs(i-2)*2,y-5+i*2),10-abs(i-2)*4,2,c)

func timer_ring(pos,size,fraction):
 var phase=clampi(roundi(48*fraction),1,48)
 var key="timer"+str(phase)
 if not cache.has(key):
  var im=Image.create_empty(100,100,false,Image.FORMAT_RGBA8)
  for y in 100:
   for x in 100:
    var d=Vector2(x-49.5,y-49.5)
    var length=d.length()
    if length>48:continue
    var filled=fposmod(d.angle()+PI*0.5,TAU)<TAU*phase/48.0
    if length>=42:im.set_pixel(x,y,Color("25374b" if filled else "64f9d6"))
    elif filled:im.set_pixel(x,y,Color("051022dc"))
  cache[key]=ImageTexture.create_from_image(im)
 put(cache[key],origin+pos+Vector2(0,size/2),size)
