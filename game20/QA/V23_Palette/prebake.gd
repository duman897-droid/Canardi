extends SceneTree
# Recompute intentionally, never reuse a previous generated PNG during refresh.
class NoPre:
 extends "res://ArtPilot.gd"
 func prebaked(_k:String,_a:Texture2D,_w:int,_h:int,_legacy_baked:bool):
  return null
func _initialize():call_deferred("run")
func digest(src:Image):
 var im=src.duplicate()
 im.convert(Image.FORMAT_RGBA8)
 var ctx=HashingContext.new();ctx.start(HashingContext.HASH_SHA256);ctx.update(im.get_data())
 return ctx.finish().hex_encode()
func run():
 var painter=preload("res://Painter.gd").new()
 painter._art_pilot=NoPre.new()
 var out=OS.get_environment("OUT")
 var manifest={}
 for spec in [
  ["vaultHall1_0",704,1280,false],["vaultHall1_1",704,1280,false],["vaultHall1_2",704,1280,false],["innFloor",540,1000,false],
  ["house0",201,0,true],["house1",205,0,true],["house2",219,0,true],["house3",120,267,true],["housePilot0",178,0,true],["housePilot2",190,0,true]
 ]:
  var k=spec[0]
  var src=load("res://art/"+k+".png")
  var h=painter.grid_size(spec[1])
  var w=painter.grid_size(spec[2] if spec[2] else roundi(spec[1]*src.get_width()/float(src.get_height())))
  var mode="@raw" if not spec[3] else ""
  var key=k+"_"+str(w)+"x"+str(h)+mode
  var t=Time.get_ticks_usec()
  var im=painter.baked(k,src,w,h,true,spec[3]).get_image()
  var elapsed=Time.get_ticks_usec()-t
  var file=key.replace("@","_")+".png"
  im.save_png(out+"/"+file)
  manifest[key]={"file":file,"src":digest(src.get_image()),"pixels":digest(im),"bake_us":elapsed}
  print("BAKED ",key," ",im.get_size()," us=",elapsed," source=",manifest[key].src)
 var f=FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
 f.store_string(JSON.stringify(manifest,"  ",true))
 f.close()
 painter.free()
 quit()
