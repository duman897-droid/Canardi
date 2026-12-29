extends "res://QA/V212_Perf/audit_world.gd"
# Isolated alternate implementation only, never shipped. Same generated RGB/alpha for all reachable frames.
func wind_frames(k):
 if not k.begins_with("crownPilot"):
  super.wind_frames(k)
  return
 var start=Time.get_ticks_usec()
 var im=tex(k).get_image().duplicate()
 im.convert(Image.FORMAT_RGBA8)
 var w=im.get_width()
 var h=im.get_height()
 var cover=pilot_canopy_mask(k,im)
 pilot_cover_masks[k]=cover
 for f in range(-4,5):
  var res=Image.create_empty(w+24,h,false,Image.FORMAT_RGBA8)
  var mixed=Image.create_empty(w+24,h,false,Image.FORMAT_RGBA8)
  for y in range(0,h,4):
   var offset=int(3.0*f*pow(1.0-float(y)/h,1.7))
   res.blit_rect(im,Rect2i(0,y,w,4),Vector2i(12+offset,y))
   mixed.blit_rect(cover,Rect2i(0,y,w,4),Vector2i(12+offset,y))
  cache[k+"cover"+str(f)]=ImageTexture.create_from_image(mixed)
  cache[k+"_"+str(f)]=ImageTexture.create_from_image(res)
 # All crownPilot trees are created inside PILOT_FOREST and use the mask path,
 # where normal and partial cover are the only feasible branches.
 wind_us+=Time.get_ticks_usec()-start
 wind_count+=1
