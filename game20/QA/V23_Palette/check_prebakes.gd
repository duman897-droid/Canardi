extends SceneTree
class NoPre:
 extends "res://ArtPilot.gd"
 func prebaked(_k:String,_a:Texture2D,_w:int,_h:int,_legacy_baked:bool):
  return null
func _initialize():call_deferred("run")
func rgba(im:Image)->PackedByteArray:
 im.convert(Image.FORMAT_RGBA8)
 var b=im.get_data()
 for i in range(0,b.size(),4):
  if b[i+3]==0:
   b[i]=0;b[i+1]=0;b[i+2]=0
 return b
func run():
 var painter=preload("res://Painter.gd").new()
 var dynamic=preload("res://Painter.gd").new()
 dynamic._art_pilot=NoPre.new()
 for spec in [
  ["vaultHall1_0",704,1280,false],["vaultHall1_1",704,1280,false],["vaultHall1_2",704,1280,false],["innFloor",540,1000,false],
  ["house0",201,0,true],["house1",205,0,true],["house2",219,0,true],["house3",120,267,true],["housePilot0",178,0,true],["housePilot2",190,0,true]
 ]:
  var k=spec[0]
  var src=load("res://art/"+k+".png")
  var h=painter.grid_size(spec[1])
  var w=painter.grid_size(spec[2] if spec[2] else roundi(spec[1]*src.get_width()/float(src.get_height())))
  var previous=painter._art_pilot.prebake_hits
  var t=Time.get_ticks_usec()
  var ready:Texture2D=painter.baked(k,src,w,h,true,spec[3])
  var ready_us=Time.get_ticks_usec()-t
  t=Time.get_ticks_usec()
  var calculated:Texture2D=dynamic.baked(k,src,w,h,true,spec[3])
  var calculated_us=Time.get_ticks_usec()-t
  var hit=painter._art_pilot.prebake_hits==previous+1
  var same=rgba(ready.get_image())==rgba(calculated.get_image())
  print(k," pre-bake hit=",hit," visible RGBA same=",same," prepared_us=",ready_us," dynamic_us=",calculated_us)
  if not hit or not same:
   painter.free();dynamic.free();quit(1);return
 # Intentionally changed source must not use a pre-bake.
 var src:Texture2D=load("res://art/house2.png")
 var changed=src.get_image().duplicate();changed.set_pixel(5,5,Color.RED)
 var wrong=painter._art_pilot.prebaked("house2",ImageTexture.create_from_image(changed),220,220,true)
 var stale_rejected=wrong==null
 print("stale source rejected=",stale_rejected)
 painter.free();dynamic.free()
 if not stale_rejected:quit(1);return
 print("PASS 10/10 exact visible pre-bake equality + stale source rejection")
 quit()
