extends "res://Painter.gd"
var props=[]
var details=[]
var walls=[]
var town=[]
var critters=[]
var t=0.0
var player=Vector2(1100,948)
var rng=RandomNumberGenerator.new()
var clouds=0.0
var pilot_occlusion_targets:Array=[]
var pilot_cover_masks={}
var v23_cover_originals={}
func pilot_world_area(_p):return false
# V23 road clearance is a visual predicate overridden by the terrain owner.
func art_v23_road_clear(_p:Vector2,_margin:float=0.0)->bool:return true

func art_v23_particle_clear(p:Vector2,w:float,h:float)->bool:
 if not art_pipeline_v23:return true
 var box=Rect2(p-Vector2(2,0),Vector2(w+4,h+2))
 if art_v23_at(player) and box.intersects(Rect2(player-Vector2(27,55),Vector2(54,62))):return false
 for target in pilot_occlusion_targets:
  if art_v23_at(target) and box.intersects(Rect2(target-Vector2(24,62),Vector2(48,68))):return false
 return true
# Leaf canopy cutout from existing authored tree: opaque roots and vertical bark survive.
# The cached image is warped using the same four-pixel strip wind as the original sprite.
func pilot_canopy_mask(k,im:Image,v23_missing=false):
 var w=im.get_width()
 var h=im.get_height()
 var bytes=im.get_data()
 var autumn=k=="crown1"
 for y in h:
  var fy=float(y)/h
  if fy>0.83:continue
  for x in w:
   var idx=(y*w+x)*4
   if bytes[idx+3]==0:continue
   var r=bytes[idx]
   var g=bytes[idx+1]
   var b=bytes[idx+2]
   var foliage=fy<0.43 or (g>r+5 and g>b*0.73) or (b>r+15 and g>r)
   # Red crown: lower branches can extend down at either side of central bark.
   if autumn and fy<0.72 and absf(float(x)/w-0.5)>0.14 and r>g+16 and g>48:foliage=true
   if v23_missing:
    # Preserve bark in broadleaf species; off-centre hanging foliage can
    # have a different hue, especially yellow birch and red maple.
    if fy>=0.43 and fy<0.76 and (k in ["crown4","crown6","crown7"]) and absf(float(x)/w-0.5)>0.15:
     if (r>95 and g>42 and r>g+12):foliage=true
    if k=="crown3" and fy<0.79 and b>r+8 and b>g-7:foliage=true
   if foliage:bytes[idx+3]=roundi(bytes[idx+3]*0.34)
 return Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,bytes)

func pilot_cover_hit(k,p,h,gust,target,v23_exact=false):
 if target.y>=p.y or target.y<p.y-h:return false
 var mask=pilot_cover_masks.get(k)
 if mask==null:return false
 var width=h*float(mask.get_width()+24)/mask.get_height()
 if abs(target.x-p.x)>width*0.5+8:return false
 var top=p-Vector2(width*0.5,h)
 # Approximate body samples in the same projected tree mask, not just bounding box.
 for offset in [Vector2(0,13),Vector2(0,26),Vector2(0,40),Vector2(-7,25),Vector2(7,25)]:
  var uv=(target-offset-top)/Vector2(width,h)
  if uv.x<0 or uv.x>=1 or uv.y<0 or uv.y>=1:continue
  var y=int(uv.y*mask.get_height())
  var strip=(y/4)*4
  var offset_x=int(3.0*gust*pow(1.0-float(strip)/mask.get_height(),1.7))
  var x=int(uv.x*(mask.get_width()+24))-12-offset_x
  if x<0 or x>=mask.get_width():continue
  var a=mask.get_pixel(x,y).a
  if a>0.07 and a<0.50:
   if not v23_exact:return true
   var source:Image=v23_cover_originals.get(k)
   if source!=null and source.get_pixel(x,y).a-a>0.15:return true
 return false
# V23 only: missing crown keys keep their source pixels and receive a lazy
# canopy mask; the lower trunk/root zone remains opaque. Legacy key set is unchanged.
func v23_ensure_canopy_mask(k):
 if not v23_cover_originals.has(k):
  var image=tex(k).get_image().duplicate()
  image.convert(Image.FORMAT_RGBA8)
  v23_cover_originals[k]=image
 if not pilot_cover_masks.has(k):pilot_cover_masks[k]=pilot_canopy_mask(k,v23_cover_originals[k],true)

func v23_canopy_key(k,gust):
 var key=k+"cover"+str(gust)
 if not cache.has(key):
  var im:Image=pilot_cover_masks[k]
  var w=im.get_width()
  var h=im.get_height()
  var res=Image.create_empty(w+24,h,false,Image.FORMAT_RGBA8)
  for y in range(0,h,4):
   var shift=int(3.0*gust*pow(1.0-float(y)/h,1.7))
   res.blit_rect(im,Rect2i(0,y,w,mini(4,h-y)),Vector2i(12+shift,y))
  cache[key]=ImageTexture.create_from_image(res)
 return key

func pilot_canopy_enemy_hidden(p,h):
 for target in pilot_occlusion_targets:
  if target.y<p.y and target.y>p.y-h and abs(target.x-p.x)<h*0.41:return true
 return false


func place(k,x,y,h,foot=Vector2.ZERO):
 props.append({"k":k,"p":Vector2(x,y),"h":h})
 if foot.x>0:walls.append(Rect2(Vector2(x-foot.x/2,y-foot.y+3),foot))

func wind_frames(k):
 var im=tex(k).get_image().duplicate()
 im.convert(Image.FORMAT_RGBA8)
 var w=im.get_width()
 var h=im.get_height()
 var cover=pilot_canopy_mask(k,im) if k in ["crown0","crown1","crown2","crownPilot0","crownPilot2","crownPilot4","crownPilot8","crown0_v25r2","crownPilot0_v25r2","crown2_v26","crownPilot2_v26"] else null
 if cover!=null:pilot_cover_masks[k]=cover
 for f in range(-4,5):
  var res=Image.create_empty(w+24,h,false,Image.FORMAT_RGBA8)
  var mixed=Image.create_empty(w+24,h,false,Image.FORMAT_RGBA8) if cover!=null else null
  for y in range(0,h,4):
   var offset=int(3.0*f*pow(1.0-float(y)/h,1.7))
   res.blit_rect(im,Rect2i(0,y,w,4),Vector2i(12+offset,y))
   if mixed!=null:mixed.blit_rect(cover,Rect2i(0,y,w,4),Vector2i(12+offset,y))
  if mixed!=null:
   cache[k+"cover"+str(f)]=ImageTexture.create_from_image(mixed)
  cache[k+"_"+str(f)]=ImageTexture.create_from_image(res)
  # Pilot crowns use normal or partial canopy cover; full fades are only needed
  # if a future placement (or QA fixture) takes one outside the pilot.
  if not k.begins_with("crownPilot") and not k.ends_with("_v25r2") and not k.ends_with("_v26"):cache[k+"fade"+str(f)]=wind_fade_texture(res)

func wind_fade_texture(res:Image):
 var faded=res.duplicate()
 faded.adjust_bcs(1,1,0.8)
 var bytes=faded.get_data()
 for idx in range(3,bytes.size(),4):bytes[idx]=int(bytes[idx]*0.34)
 return ImageTexture.create_from_image(Image.create_from_data(res.get_width(),res.get_height(),false,Image.FORMAT_RGBA8,bytes))

func wind_fade_key(k,gust):
 var key=k+"fade"+str(gust)
 if not cache.has(key):cache[key]=wind_fade_texture(tex(k+"_"+str(gust)).get_image())
 return key

func landscape():
 rng.seed=7235

 for k in ["house0","house1","house2","housePilot0","housePilot2","old3","tree5"]:
  var a=tex(k).get_image().duplicate()
  a.convert(Image.FORMAT_RGBA8)
  var d=a.get_data()
  for i in range(3,d.size(),4):d[i]=int(d[i]*0.32)
  cache[k+"fade"]=ImageTexture.create_from_image(Image.create_from_data(a.get_width(),a.get_height(),false,Image.FORMAT_RGBA8,d))
 # Same baked pixels and same origin as the deck; mask only nearest posts/rope.
 # Reusing a deck crop here would redraw walkable planks over feet at y=0..16.
 var bridge=baked("house3",tex("house3"),grid_size(267),120).get_image()
 var mask=tex("house3Rail").get_image().duplicate()
 mask.convert(Image.FORMAT_RGBA8)
 mask.resize(bridge.get_width(),bridge.get_height(),Image.INTERPOLATE_NEAREST)
 var pixels=bridge.get_data()
 var alpha=mask.get_data()
 for i in range(3,pixels.size(),4):
  if alpha[i]<102:pixels[i]=0
 cache["rail"]=ImageTexture.create_from_image(Image.create_from_data(bridge.get_width(),bridge.get_height(),false,Image.FORMAT_RGBA8,pixels))
 if art_pipeline_v23:build_v23_rail()
 place("house0",804,768,201,Vector2(160,78))
 place("house1",1392,762,205,Vector2(175,79))
 place("house2",850,1186,219,Vector2(176,89))
 place("housePilot2",541,766,190,Vector2(151,72))
 place("housePilot0",1352,1210,178,Vector2(144,67))
 place("tree5",1100,859,109,Vector2(95,48))
 walls.append(Rect2(1039,618,114,42))
 walls.append(Rect2(1324,982,134,28))
 place("old3",2390,715,195,Vector2(162,53))
 for x in [721,963,1226,1470,1607,1972,2150,2586]:
  place("tree4",x,840 if x%2 else 979,66,Vector2(15,11))
 for x in [624,689,962,1242,1307,1415,1480,1545]:
  place("tree6",x,1034,32,Vector2(63,12))
 for xy in [Vector2(963,764),Vector2(1217,758),Vector2(1539,793),Vector2(654,1083),Vector2(1230,1128),Vector2(1592,1070),Vector2(2022,755),Vector2(2156,1111),Vector2(2687,885)]:
  place("crown"+str(rng.randi_range(0,2)),xy.x,xy.y,154,Vector2(32,23))
 for j in 142:
  var p=Vector2(rng.randi_range(362,2690),rng.randi_range(518,1245))
  if abs(p.x-river_x(p.y))<127 or abs(p.x-1100)<99 or abs(p.y-900)<84:continue
  if p.x>2050 and abs(p.y-900)<211:continue
  if p.y<620 or p.y>1210:
   place("crown"+str(j%3),p.x,p.y,156,Vector2(24,15))
  elif j%3==0:place("tree7" if p.x<1750 else "tree8",p.x,p.y,23)
 for i in 2:
  town.append({"p":Vector2(913+411*i,813),"i":i,"k":"npc","h":37,"side":false,"walk":false})
 for i in 8:critters.append({"p":Vector2.ZERO,"i":i,"k":"pet","h":18})
 
# Match the exact candidate deck image and rail mask; old rail kept separately.
func build_v23_rail():
 if cache.has("railV23"):return
 var bridge=baked("house3",tex("house3"),grid_size(267),120,true).get_image()
 var mask=tex("house3Rail").get_image().duplicate()
 mask.convert(Image.FORMAT_RGBA8)
 mask.resize(bridge.get_width(),bridge.get_height(),Image.INTERPOLATE_NEAREST)
 var pixels=bridge.get_data()
 var alpha=mask.get_data()
 for i in range(3,pixels.size(),4):
  if alpha[i]<102:pixels[i]=0
 cache["railV23"]=ImageTexture.create_from_image(Image.create_from_data(bridge.get_width(),bridge.get_height(),false,Image.FORMAT_RGBA8,pixels))

func river_x(y:float):
 return 1780+98*sin((y-900)/339)+26*sin((y-900)/92)

func valid(_p):return true

func move_safe(p,v):
 var a=p+Vector2(v.x,0)
 if valid(a):p=a
 a=p+Vector2(0,v.y)
 if valid(a):p=a
 return p

func routines():
 for n in town:
  var i=n.i
  var phase=t*(0.73 if i==0 else 0.61)+i*2.3
  var offset=clampf(sin(phase)*1.21,-1,1)
  var x=(900 if i==0 else 1321)+offset*78
  var next=Vector2(x,808+14*cos(phase))
  n.walk=abs(offset)<1
  n.side=next.x<n.p.x if n.walk else player.x<n.p.x
  n.p=next
 for a in critters:
  var i=a.i
  var v=t*(0.85 if i<6 else 0.55)+i*3
  a.p=Vector2(795+i*112+sin(v)*55,966+sin(v*1.4)*28-i%3*80) if i<6 else Vector2(1060+245*sin(v),945+cos(v)*46)
  a.side=cos(v)<0
  if i==5:a.p.y+=68
  if i==4:a.p.y+=39
  if i==2:a.p.x-=62
 clouds=0.5+0.5*sin(t*0.22)

# Native authored-frame sways, same planted foot pivot in every state.
func forest_plant_height(k):
 return {"forestSedge":38,"forestFern":44,"forestFlower":40,"forestRush":50,"forestFungi":32}.get(k,32)

func forest_plant_pose(k,p):
 if k=="forestFungi":return 1
 if player.distance_squared_to(p)<32*32:return 3 if player.x>=p.x else 4
 var wind=2.6*sin(t*2.5-p.x*0.012)+1.4*sin(t*4-p.y*0.015)
 return clampi(roundi(wind/2.8)+1,0,2)

func forest_plant_draw(k,p,h):
 if art_v23_at(p):
  if not art_v23_road_clear(p,maxf(5.0,h*0.22)):return
  # Fixed contact point and two snapped SE shadow clusters under the rooted
  # plant. Never paint a shadow on an actor walking through foreground plants.
  if art_v23_particle_clear(p-Vector2(6,2),16,6):
   var span=grid_size(clampf(h*0.26,8,14))
   bar(p+Vector2(-span*0.5+4,-2),span,2,"263e2d70")
   bar(p+Vector2(2,0),maxi(6,span-4),2,"263e2d48")
 var frame_key=k+str(forest_plant_pose(k,p))
 if art_manual_v26 and art_v23_at(p) and k in ["forestSedge","forestFern","forestRush"] and ResourceLoader.exists("res://art/"+frame_key+"_v26.png"):frame_key+="_v26"
 put(frame_key,p,h)

# V25 uses the original position, wind strips and opacity predicate. No outside-scope allocation.
func v25_crown_key(k:String,p:Vector2)->String:
 if not art_v23_asset_at(k,p):return k
 var candidate=""
 if art_manual_v26 and k in ["crown2","crownPilot2"]:candidate=k+"_v26"
 elif art_manual_v25 and k in ["crown0","crownPilot0"]:candidate=k+"_v25r2"
 else:return k
 if cache.has(candidate+"_0"):return candidate
 if not ResourceLoader.exists("res://art/"+candidate+".png"):return k
 var original=tex(k).get_image().duplicate()
 var alt=tex(candidate).get_image().duplicate()
 original.convert(Image.FORMAT_RGBA8);alt.convert(Image.FORMAT_RGBA8)
 if original.get_size()!=alt.get_size():return k
 var a=original.get_data()
 var b=alt.get_data()
 var original_cover=pilot_canopy_mask(k,original).get_data()
 var alt_cover=pilot_canopy_mask(k,alt).get_data()
 for i in range(3,a.size(),4):
  if a[i]!=b[i] or original_cover[i]!=alt_cover[i]:return k
 v23_cover_originals[candidate]=alt
 wind_frames(candidate)
 return candidate

# The new landmark uses its original ground anchor and solid footprint; only
# the upper arch/bowl grew. Occluding art fades before it can conceal a player.
func v26_big_fountain(p:Vector2)->bool:
 return art_manual_v26 and p==Vector2(1100,859) and art_v23_at(p) and ResourceLoader.exists("res://art/v26_manual/tree5_144x152.png") and ResourceLoader.exists("res://art/v26_manual/tree5fade_144x152.png")

func v26_fountain_reduced()->bool:return false

func v26_fountain_flow(p:Vector2):
 # Three coherent moving water lanes from the actual bronze outlet to the
 # bowl, then expanding broken pixel rings entirely within the water surface.
 for j in (6 if v26_fountain_reduced() else 10):
  var f=fposmod(t*2.8+j/10.0,1.0)
  var x=roundi(sin(j*19.0+0.8)*f*5.0)
  var y=-73+f*f*30.0
  bar(p+Vector2(x,y),2,4,"b2d8df")
  if j%3==0:bar(p+Vector2(x+2,y+1),2,2,"d7f4ec")
 for i in (1 if v26_fountain_reduced() else 2):
  var f=fposmod(t*1.30+i*0.5,1.0)
  var rx=grid_size(4+24*f)
  var ry=grid_size(2+3*f)
  var col="b2d8df" if f<0.53 else "7eb7cc"
  bar(p+Vector2(-rx,-43),4,2,col)
  bar(p+Vector2(rx-2,-43),4,2,col)
  bar(p+Vector2(-rx*0.45,-43+ry),maxi(4,grid_size(rx*0.9)),2,col)
  bar(p+Vector2(-rx*0.29,-43-ry),maxi(2,grid_size(rx*0.58)),2,"b2d8df")

# Scoped V27 fountain artwork only. The V26 fallback and collision are exact.
func v27_fountain_ready(p:Vector2)->bool:
 if not art_manual_v27 or not v26_big_fountain(p):return false
 var normal="v27_manual/tree5_144x152"
 var faded="v27_manual/tree5fade_144x152"
 if not ResourceLoader.exists("res://art/"+normal+".png") or not ResourceLoader.exists("res://art/"+faded+".png"):return false
 return tex(normal).get_size()==Vector2(72,76) and tex(faded).get_size()==Vector2(72,76)

func v27_fountain_contact(p:Vector2):
 # One gentle directional toe shadow, on the existing foundation anchor.
 # Existing world contact/cast remains unchanged; avoid an opaque ground halo.
 var previous_alpha=control_alpha
 control_alpha=previous_alpha*0.32
 put("shade",p+Vector2(10,4),12,false,94)
 control_alpha=previous_alpha

func v27_fountain_flow(p:Vector2):
 # Mouth (+1,-73), live impact (+1,-43). 2px grid, deterministic moving lanes.
 var reduced=v26_fountain_reduced()
 for j in (6 if reduced else 10):
  var f=fposmod(t*2.85+float(j)*0.113,1.0)
  var x=roundi(sin(j*19.0+0.8)*f*5.0)
  var y=-73+f*f*30.0
  bar(p+Vector2(x,y),2,4,"b2d8df" if j%3 else "7eb7cc")
  if not reduced and j%4==0:bar(p+Vector2(x+2,y+1),2,2,"d7f4ec")
 # Broken impact foam: three tone steps, not a solid white disk.
 var peak=int(t*9.0)%3
 bar(p+Vector2(-2,-45),4,2,"d7f4ec" if peak!=0 else "b2d8df")
 bar(p+Vector2(-6,-43),4,2,"b2d8df")
 bar(p+Vector2(3,-43),4,2,"7eb7cc")
 if not reduced:bar(p+Vector2(-3,-41),6,2,"b2d8df")
 # Expanding broken elliptical ripple segments constrained to the blue bowl.
 for i in (1 if reduced else 2):
  var f=fposmod(t*1.45+float(i)*0.5,1.0)
  var rx=grid_size(4+24*f)
  var ry=grid_size(2+3*f)
  var tone="b2d8df" if f<0.50 else ("7eb7cc" if f<0.79 else "5b94ab")
  bar(p+Vector2(-rx,-43),4,2,tone)
  bar(p+Vector2(rx-2,-43),4,2,tone)
  bar(p+Vector2(-rx*0.45,-43+ry),maxi(4,grid_size(rx*0.9)),2,tone)
  if not reduced:bar(p+Vector2(-rx*0.29,-43-ry),maxi(2,grid_size(rx*0.58)),2,"7eb7cc" if f<0.5 else "5b94ab")

func surroundings(a):
 var p=a.p
 var k=a.k
 var h=a.h
 if k=="npc":
  var id=8+a.i*4+(int(t*7)%4 if a.walk else 0)
  put("w"+str(id),p,h,a.side)
  if visible_tag(p):label_at("Mina" if not a.i else "Boran",p-Vector2(0,53))
 elif k=="pet":
  var cat=a.i>=6
  put("pet"+str((4 if cat else 0)+int(t*8+a.i)%4),p,22 if cat else [16,15,13,16][int(t*8+a.i)%4],a.side)
 elif k.begins_with("forest"):forest_plant_draw(k,p,h)
 elif k=="tree5" and v26_big_fountain(p):
  var hidden=player.y<p.y and player.y>p.y-152 and abs(player.x-p.x)<72
  var upgraded=v27_fountain_ready(p)
  var folder="v27_manual/" if upgraded else "v26_manual/"
  var path=folder+("tree5fade_144x152" if hidden else "tree5_144x152")
  if upgraded and not hidden:v27_fountain_contact(p)
  put(tex(path),p,152,false,144)
  if not hidden:
   if upgraded:v27_fountain_flow(p)
   else:v26_fountain_flow(p)
 elif k.begins_with("crown"):
  k=v25_crown_key(k,p)
  var gust=roundi(2.6*sin(t*2.5-p.x*0.012)+1.4*sin(t*4-p.y*0.015))
  if art_v23_asset_at(k,p):
   # Coarse candidate check before lazily allocating a missing mask.
   var could_hide=(player.y<p.y and player.y>p.y-h and abs(player.x-p.x)<h*0.70)
   if not could_hide:
    for target in pilot_occlusion_targets:
     if target.y<p.y and target.y>p.y-h and abs(target.x-p.x)<h*0.70:
      could_hide=true
      break
   if could_hide:
    v23_ensure_canopy_mask(k)
    var hides=pilot_cover_hit(k,p,h,gust,player,true)
    if not hides:
     for target in pilot_occlusion_targets:
      if pilot_cover_hit(k,p,h,gust,target,true):
       hides=true
       break
    put(v23_canopy_key(k,gust) if hides else k+"_"+str(gust),p,h)
   else:put(k+"_"+str(gust),p,h)
  elif pilot_world_area(p) and k in ["crown0","crown1","crown2","crownPilot0","crownPilot2","crownPilot4","crownPilot8"] and pilot_cover_masks.has(k):
   var hides=pilot_cover_hit(k,p,h,gust,player)
   if not hides:
    for target in pilot_occlusion_targets:
     if pilot_cover_hit(k,p,h,gust,target):
      hides=true
      break
   put(k+("cover" if hides else "_")+str(gust),p,h)
  elif (player.y<p.y and player.y>p.y-h and abs(player.x-p.x)<h*0.37) or pilot_canopy_enemy_hidden(p,h):
   put(wind_fade_key(k,gust),p,h)
  else:put(k+"_"+str(gust),p,h)
 else:
  if (k.begins_with("city") or k.begins_with("oathStone")) and player.y<p.y and player.y>p.y-h and abs(player.x-p.x)<h*0.48 and not cache.has(k+"fade"):ambient_mask(k,k+"fade",0.30)
  if cache.has(k+"fade") and player.y<p.y and player.y>p.y-h and abs(player.x-p.x)<h*0.45:
   put(k+"fade",p,h)
   return
  put(k,p,h)
  if k=="fort5":put("pet"+str(12+int(t*8)%4),p+Vector2(-h*0.1,-h*0.08),h/6)
  if k=="fort1":put("env_blue",p-Vector2(0,h/5),roundi(h*0.75))
  if k=="fort7":put("env_sun",p+Vector2(0,-12),int(h*0.52+sin(t*3)*6))
  if k=="fort4":put("env_sun",p+Vector2(-8,-h*0.54),int(80+19*sin(t*2)))
  if k=="tree4":
   if art_manual_v27 and art_v23_at(p):v27_local_light(p+Vector2(10,-34),58+grid_size(4*sin(t*6+p.x)),false)
   else:put("env_sun",p+Vector2(10,-8),62+int(4*sin(t*6+p.x)))
  if k=="old3":put("env_blue",p+Vector2(0,-14),110+int(9*sin(t*3)))
  if k=="tree5":
   for j in 10:
    var f=fposmod(t*1.9+j/10.0,1.0)
    bar(p+Vector2(sin(j*19)*f*9,-51+31*f*f),2,3,"b1ffff")
  if k=="house1" or k=="house2" or k=="house0" or k in ["housePilot0","housePilot2"]:
   var chimney=p+Vector2(h*(0.12 if k=="house1" else (-0.16 if k in ["house0","housePilot0"] else -0.24)),-h+6)
   for j in 6:
    var f=fposmod(t*0.36+j/6.0,1.0)
    put("mist",chimney+Vector2(f*36+5*sin(t*2+j),-f*49),14+int(f*26))
   if k=="house1":
    put("pet"+str(12+int(t*9)%4),p+Vector2(38,-49),36)
    if art_manual_v27 and art_v23_at(p):v27_local_light(p+Vector2(38,-50),66,false)
    else:put("env_sun",p+Vector2(38,-32),68+int(6*sin(t*7)))

func atmosphere():
 # A shower approaches over the eastern bank. Phase is continuous across the bridge.
 var wet=clampf((player.x-1770)/410.0,0,1)*clampf(0.35+0.9*sin(t*0.17),0,1)
 if wet>0:
  for i in int(wet*165):
   var x=fposmod(i*511-t*86,frame_size.x)
   var y=fposmod(i*331+t*384,648)
   var p=origin+Vector2(x,y)
   var local=art_v23_at(p)
   if local and not art_v23_road_clear(p+Vector2(0,4),3):continue
   if art_manual_v27 and local and i%3!=0:continue
   if not art_v23_particle_clear(p,2,8):continue
   bar(p,1,4,"7eb7cc" if local else "90b8bc")
   bar(p+Vector2(-1,4),1,3,"5b94ab" if local else "74959f")
  # Low-alpha distant shower haze; moving rain streaks remain fully visible.
  for i in 2:put("env_mist",origin+Vector2(fposmod(t*32+i*622,1800)-330,310+74*sin(t*0.4+i)),250,false,620)
 for j in 6:
  var p=Vector2(fposmod(t*122+639*j,3500),769+91*sin(t*1.3+j)+j*64)
  put("pet"+str(8+int(t*11+j)%4),p,[19,12,17,12][int(t*11+j)%4])
 for j in 75:
  var x=fposmod(j*151+t*38,frame_size.x+68)-34
  var y=fposmod(j*67+t*32+12*cos(j+t*2),695)-30
  var p=origin+Vector2(x+14*sin(j+t*2.3),y)
  if not art_v23_particle_clear(p,4,2):continue
  if art_v23_at(p):
   if j%3:bar(p,3,2,"ede0a0" if sin(t*3+j)>0 else "d4b477")
   else:bar(p,4,2,"6ca35f")
  elif j%3:bar(p,3,2,"ffe591" if sin(t*3+j)>0 else "c49244")
  else:bar(p,4,2,"b1cf57")

func visible_tag(p):
 var l=ui_local(p-frame_origin,"left")
 var r=ui_local(p-frame_origin,"right")
 return not ((r.x>905 and r.y<274) or (l.x<360 and l.y<245) or (r.x>740 and r.y<170))
