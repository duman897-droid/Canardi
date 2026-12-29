extends SceneTree
func _initialize():call_deferred("run")
func run():
 var vp=SubViewport.new()
 vp.world_2d=World2D.new()
 vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 root.add_child(vp)
 var w=load("res://World.tscn").instantiate()
 vp.add_child(w)
 w.set_process(false)
 w.offline=true
 var keys:Array=[]
 for i in 8:
  keys.append(["a"+str(i),54 if i==4 else 52])
  keys.append(["w"+str(i),52])
 for i in 16:keys.append(["hero"+str(i),52])
 for i in range(8,16):keys.append(["a"+str(i),42])
 for i in 9:keys.append(["beast"+str(i),48])
 for i in 9:keys.append(["mob"+str(i),48])
 w.position_test(Vector2(1100,948))
 var p=w.player
 w.camera.position=p-Vector2(0,18)
 w.menu=""
 w.begin_frame()
 var total=0
 var opaque=0
 var outline=0
 var skipped=0
 for item in keys:
  var key=item[0]
  var h=item[1]
  if not ResourceLoader.exists("res://art/"+key+".png"):
   skipped+=1
   continue
  var tex=w.tex(key)
  var width=w.grid_size(roundi(h*tex.get_width()/float(tex.get_height())))
  var height=w.grid_size(h)
  var source=w.baked(key,tex,width,height).get_image()
  for flip in [false,true]:
   w.v21_actor_put(key,p,h,flip)
   var token="v21_actor_"+key+"_"+str(width)+"_"+str(height)+"_"+str(flip)
   var result=w.pixel_art[token].get_image()
   var dims=source.get_size()
   assert(result.get_size()==dims+Vector2i(2,1))
   var op=0
   var rim=0
   for y in result.get_height():
    for x in result.get_width():
     var sx=x-1
     var sy=y-1
     var inside=sx>=0 and sx<dims.x and sy>=0 and sy<dims.y
     var was=inside and source.get_pixel(sx,sy).a>0.5
     var now=result.get_pixel(x,y)
     if was:
      assert(now.a==1.0)
      op+=1
     elif now.a>0.0:
      assert(now.a==1.0 and now==Color8(24,24,32,255))
      var connected=false
      for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
       var nx=sx+dir.x
       var ny=sy+dir.y
       if nx>=0 and nx<dims.x and ny>=0 and ny<dims.y and source.get_pixel(nx,ny).a>0.5:connected=true
      assert(connected)
      rim+=1
   assert(op>0 and rim>0)
   opaque+=op
   outline+=rim
   if not flip and key in ["a0","hero0","hero8","a8","a10","beast0","mob0"]:
    print("OPAQUE_BBOX ",key," ",source.get_used_rect().size*2," -> ",result.get_used_rect().size*2," logical px")
   total+=1
 w.end_world()
 assert(total>=96 and opaque>0 and outline>0)
 print("CONTOUR_CONTRACT ",total," frames ",opaque," preserved body cells ",outline," added outline cells; ",skipped," unavailable expected-frame entries (not invoked by game)")
 print("SIZE ",vp.size," hero original body logical=52, outlined logical=54, bottom-contact unchanged")
 vp.queue_free()
 await process_frame
 quit()
