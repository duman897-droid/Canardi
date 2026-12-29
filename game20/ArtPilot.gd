extends RefCounted
# Original Çanardı V23 pilot material ramp. 8 × 5 background colors, one warm ink,
# three restrained actor accents. No reference art or colors sampled.
const COLORS=[
 "3a302a","55463a","78634e","a4896d","c4af90", # wood
 "433a32","695344","8c735a","b59b7b","d9c3a1", # earth
 "343941","515963","75808c","9ba3ab","c1c9cd", # stone
 "263e2d","385b3e","4f7d4c","6ca35f","a2cf73", # foliage
 "2d4652","426d7c","5b94ab","7eb7cc","b2d8df", # water
 "333245","4d5071","6979a0","91a2be","bbc8d7", # slate
 "412b29","6e413b","a65d57","ce7870","e4a795", # roof
 "594833","80694c","ae925f","d4b477","ede0a0", # gold
 "211d1c", # shared warm ink
 "d34945","4194c2","ffce60" # actor-only accents
]
const INK=40
const ENV_COUNT=41
const PREBAKED_SOURCE={
 "house0_204x202":"2cae6e98523778018f6fb3e02b2029ac7a4641f982dc44e503f2d1d1c82d1fe5",
 "house1_212x206":"67664c8b42146213efab46e615b6dfa3f46bcc4883aec51021732aab691aeefc",
 "house2_220x220":"31a9246f86b5d3ee6ab9953581e69a87f8074d997d8bafef26690c111d0223a1",
 "house3_268x120":"21fe86e948191d15be3e96d5f661ee9ec4161bc2476bd661a081b028416bb0dc",
 "housePilot0_180x178":"1e4c4cf41e50bf45915df9f0a566c555d3ff6b9d2ee34422a6eaa015970dd8ab",
 "housePilot2_190x190":"4e0df39a00a5c554d4503cf90e80ab633ee9facb148be43b038270bc77182cf5",
 "innFloor_1000x540@raw":"9723fce7908c0974838836f1014fb5ab8a97cf8f5342857811662ba344277934",
 "vaultHall1_0_1280x704@raw":"ae749cc714a86fc83decaa378d31e9ff573d19eabe29a58049d5d1ecf40f9f8d",
 "vaultHall1_1_1280x704@raw":"eb12c7db5405fab884e36df4ea9c5bb0a3b80a6a2c17d85ea63916157a7026d3",
 "vaultHall1_2_1280x704@raw":"c2e0c4f1db18e7cd6c494aecb7df4bd0529ea5ef4e4845559b8d52a8a6cd5aff",
}
var rgb:Array[Color]=[]
var labs:Array[Vector3]=[]
# Six disjoint 15-bit memo tables, representative-bin centers are deterministic.
# Output RGB is always a material swatch, never quantized channels.
var memo_env=PackedByteArray()
var memo_actor=PackedByteArray()
var memo_leaf=PackedByteArray()
var memo_wood=PackedByteArray()
var memo_hall=PackedByteArray()
var memo_torch=PackedByteArray()
var prebake_hits=0

func _init():
 for hex in COLORS:
  var col=Color(hex)
  rgb.append(col)
  labs.append(oklab(col))
 memo_env.resize(32768)
 memo_env.fill(255)
 memo_actor.resize(32768)
 memo_actor.fill(255)
 memo_leaf.resize(32768)
 memo_leaf.fill(255)
 memo_wood.resize(32768)
 memo_wood.fill(255)
 memo_hall.resize(32768)
 memo_hall.fill(255)
 memo_torch.resize(32768)
 memo_torch.fill(255)

func oklab(c:Color)->Vector3:
 var s=c.srgb_to_linear()
 var l=pow(maxf(0.0,0.4122214708*s.r+0.5363325363*s.g+0.0514459929*s.b),1.0/3.0)
 var m=pow(maxf(0.0,0.2119034982*s.r+0.6806995451*s.g+0.1073969566*s.b),1.0/3.0)
 var z=pow(maxf(0.0,0.0883024619*s.r+0.2817188376*s.g+0.6299787005*s.b),1.0/3.0)
 return Vector3(0.2104542553*l+0.7936177850*m-0.0040720468*z,
  1.9779984951*l-2.4285922050*m+0.4505937099*z,
  0.0259040371*l+0.7827717662*m-0.8086757660*z)

func actor_art(k:String)->bool:
 return (k.begins_with("hero") or k.begins_with("rootKeeper") or k.begins_with("mob")
  or k.begins_with("beast") or k.begins_with("life") or k.begins_with("innKeeper")
  or k.begins_with("guideMaster") or (k.length()>1 and k[0] in ["a","w"] and k.substr(1).is_valid_int()))

func leaf_art(k:String)->bool:
 return k.begins_with("crown") or k.begins_with("tree") or k.begins_with("forest") or k.begins_with("flora") or k.begins_with("tuft")

# Hue/material masks guard distinct red roofs, live leaves and character accents.
# Uncertain near-neutral pixels retain whole-palette perceptual matching.
func material_mask(c:Color,profile:int)->int:
 var actor=profile==1
 var leaf=profile==2
 var wooden=profile==3
 var all=(1<<COLORS.size())-1 if actor else (1<<ENV_COUNT)-1
 var sat=c.s
 var hue=c.h
 var ink=1<<INK
 var foliage=31<<15
 var roof=31<<30
 var gold=31<<35
 var water=31<<20
 var slate=31<<25
 var wood=31
 var earth=31<<5
 var stone=31<<10
 # The authored hall is grey masonry, warm inlay/roots and four warm local
 # pools. Hue-preserving material masks prevent torch peach becoming pink roof
 # and cool stone becoming ocean teal. No extra light layer or geometry change.
 if profile>=4:
  if c.v<0.15:return ink | stone | slate | wood
  if sat<0.15:
   return stone | slate | ink | (gold if profile==5 else 0)
  if hue<0.17 or hue>=0.91:
   return (gold | ink) if profile==5 else (wood | earth | gold | ink)
  if hue>=0.17 and hue<0.49:return foliage | ink
  return stone | slate | ink
 # Use warm ink in near-black dark pixels only, not every material boundary.
 if c.v<0.15:return all
 if sat<0.18:return all
 # Leaf greens/yellow-green highlights may not leak into neutral stone.
 if (hue>=0.16 and hue<0.49) or (leaf and hue>=0.135 and hue<0.54):
  return foliage | ink
 if hue<0.065 or hue>=0.91:
  # Saturated red cloth/roof and warm reds cannot become dirty stone.
  if wooden:return wood | earth | gold | ink
  return roof | ink | ((1<<41) if actor else 0)
 if hue>=0.49 and hue<0.78:
  return water | slate | ink | ((1<<42) if actor else 0)
 if hue>=0.78:
  return slate | roof | ink | ((1<<42) if actor else 0)
 if hue>=0.10:
  return gold | earth | wood | ink | ((1<<43) if actor else 0)
 return (gold | wood | earth | ink) if wooden else (roof | gold | wood | earth | ink | ((1<<41)|(1<<43) if actor else 0))

func palette_index(r:int,g:int,b:int,profile:int)->int:
 # 5-bit bins only expedite lookups; representative center, not encounter order.
 var key=((r>>3)<<10)|((g>>3)<<5)|(b>>3)
 var hit=int(memo_actor[key] if profile==1 else (memo_leaf[key] if profile==2 else (memo_wood[key] if profile==3 else (memo_hall[key] if profile==4 else (memo_torch[key] if profile==5 else memo_env[key])))))
 if hit!=255:return hit
 var center=Color8(mini(255,(r&248)+4),mini(255,(g&248)+4),mini(255,(b&248)+4))
 var sample=oklab(center)
 var allowed=material_mask(center,profile)
 var best=0
 var dist=INF
 for i in (COLORS.size() if profile==1 else ENV_COUNT):
  if (allowed&(1<<i))==0:continue
  var q=sample-labs[i]
  # Luminance remains continuous within each material ramp; preserve chroma.
  var d=1.05*q.x*q.x+1.40*(q.y*q.y+q.z*q.z)
  if i>=ENV_COUNT and center.s>0.5:d*=0.85
  if d<dist:
   dist=d
   best=i
 if profile==1:memo_actor[key]=best
 elif profile==2:memo_leaf[key]=best
 elif profile==3:memo_wood[key]=best
 elif profile==4:memo_hall[key]=best
 elif profile==5:memo_torch[key]=best
 else:memo_env[key]=best
 return best

func remap(data:PackedByteArray,w:int,h:int,k:String,cluster:bool)->PackedByteArray:
 var actor=actor_art(k)
 var leaf=leaf_art(k)
 var house=k.begins_with("house")
 var hall=k.begins_with("vaultHall1_")
 var indices=PackedByteArray()
 indices.resize(w*h)
 indices.fill(255)
 for y in h:
  # Reserve roof colors for upper roof forms; deck, lower woodwork and trunks
  # must remain timber even where the input painter used a reddish brown.
  var wooden=k=="house3" or (house and float(y)/h>=0.51) or (leaf and float(y)/h>=0.70)
  var row_profile=1 if actor else (3 if wooden else (2 if leaf else 0))
  # Source center positions match the actual room's +/-452 x +/-206 torch
  # anchors, represented in native 640x352. Restrict the special light profile
  # to their authored soft footprints; other stone remains profile 4.
  var dy=absf(minf(y,h-1-y)*352.0/h-73.0)
  for x in w:
   var profile=row_profile
   if hall:
    var dx=absf(minf(x,w-1-x)*640.0/w-94.0)
    profile=5 if dx*dx/3025.0+dy*dy/2500.0<1.0 else 4
   var n=y*w+x
   var i=n*4
   if data[i+3]==0:continue
   var idx=palette_index(data[i],data[i+1],data[i+2],profile)
   # Warm ink only at existing dark borders. Never grow silhouettes, erase
   # bright edges or replace semitransparent canopy alpha.
   if maxi(data[i],maxi(data[i+1],data[i+2]))<72:
    if x==0 or x==w-1 or y==0 or y==h-1 or data[(n-1)*4+3]==0 or data[(n+1)*4+3]==0 or data[(n-w)*4+3]==0 or data[(n+w)*4+3]==0:
     idx=INK
   indices[n]=idx
 var resolved=indices
 if cluster and not actor and w>=5 and h>=5:
  resolved=indices.duplicate()
  # Only fully opaque interior singleton specks with 3+ matching cardinal
  # neighbours from the same/adjacent perceptual band. Leave texture edges,
  # silhouette ink, authored actor marks and foliage alpha intact.
  for y in range(1,h-1):
   for x in range(1,w-1):
    var n=y*w+x
    var current=int(indices[n])
    if current>=INK or data[n*4+3]!=255:continue
    if data[(n-1)*4+3]!=255 or data[(n+1)*4+3]!=255 or data[(n-w)*4+3]!=255 or data[(n+w)*4+3]!=255:continue
    var a=int(indices[n-1])
    var b=int(indices[n+1])
    var c=int(indices[n-w])
    var d=int(indices[n+w])
    var target=-1
    if a==b and (a==c or a==d):target=a
    elif c==d and (c==a or c==b):target=c
    if target<0 or target>=INK or target==current:continue
    var all_four=a==b and a==c and a==d
    if int(target/5)!=int(current/5) and not all_four:continue
    var delta=labs[target]-labs[current]
    if absf(delta.x)>0.15 or delta.length_squared()>0.031:continue
    resolved[n]=target
 for n in w*h:
  var idx=int(resolved[n])
  if idx==255:continue
  var color=rgb[idx]
  var i=n*4
  data[i]=color.r8
  data[i+1]=color.g8
  data[i+2]=color.b8
 return data

# Precomputed only fixed, immutable native art at exact render dimensions.
# Verify source image bytes so future artwork edits never silently reuse stale color.
func image_sha(im:Image)->String:
 var rgba=im.duplicate()
 rgba.convert(Image.FORMAT_RGBA8)
 var ctx=HashingContext.new()
 ctx.start(HashingContext.HASH_SHA256)
 ctx.update(rgba.get_data())
 return ctx.finish().hex_encode()

func prebaked(k:String,a:Texture2D,w:int,h:int,legacy_baked:bool):
 var key=k+"_"+str(w)+"x"+str(h)+("" if legacy_baked else "@raw")
 if not PREBAKED_SOURCE.has(key):return null
 var directory="v23_palette_r2c_hall" if k.begins_with("vaultHall1_") else "v23_palette_r2b"
 var path="res://art/"+directory+"/"+key.replace("@","_")+".png"
 if not ResourceLoader.exists(path):return null
 if image_sha(a.get_image())!=PREBAKED_SOURCE[key]:return null
 var native=load(path)
 if native==null or native.get_width()!=w/2 or native.get_height()!=h/2:return null
 prebake_hits+=1
 return native
