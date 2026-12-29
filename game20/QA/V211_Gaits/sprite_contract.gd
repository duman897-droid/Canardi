extends SceneTree
func _initialize():call_deferred("run")
func component_sizes(im:Image)->Array:
 var width=im.get_width()
 var height=im.get_height()
 var seen={}
 var sizes=[]
 for y in height:
  for x in width:
   var p=Vector2i(x,y)
   if seen.has(p) or im.get_pixelv(p).a<0.5:continue
   var stack=[p]
   seen[p]=true
   var count=0
   while not stack.is_empty():
    var a=stack.pop_back()
    count+=1
    for yy in range(-1,2):
     for xx in range(-1,2):
      var b=a+Vector2i(xx,yy)
      if b.x<0 or b.y<0 or b.x>=width or b.y>=height or seen.has(b):continue
      if im.get_pixelv(b).a>=0.5:
       seen[b]=true
       stack.append(b)
   sizes.append(count)
 sizes.sort()
 sizes.reverse()
 return sizes
func run():
 var vp=SubViewport.new()
 vp.size=Vector2i(1152,648)
 root.add_child(vp)
 var w=load("res://World.tscn").instantiate()
 vp.add_child(w)
 w.set_process(false)
 w.offline=true
 var total=0
 var minimum_source_alpha=1000000
 var maximum_fragment=0
 for logical_h in [36,52]:
  for role in 3:
   for d in ["s","f","b"]:
    for kind in ["Run","Walk"]:
     var uniq={}
     var min_body_h=1000
     var max_body_h=0
     for frame_id in 8:
      var key="hero"+kind+str(role)+"_"+d+str(frame_id)
      var texture=w.tex(key)
      assert(texture!=null and texture.get_height()==128)
      assert(texture.get_width()==(144 if d=="s" else 112))
      var logical_w=w.grid_size(roundi(logical_h*float(texture.get_width())/texture.get_height()))
      var px=w.baked(key,texture,logical_w,logical_h).get_image()
      assert(px.get_height()==logical_h/2)
      assert(px.get_width()==logical_w/2)
      var source_rect=px.get_used_rect()
      min_body_h=mini(min_body_h,source_rect.size.y*2)
      max_body_h=maxi(max_body_h,source_rect.size.y*2)
      var alpha=component_sizes(px)
      assert(not alpha.is_empty())
      minimum_source_alpha=mini(minimum_source_alpha,alpha[0])
      if alpha.size()>1:
       maximum_fragment=maxi(maximum_fragment,alpha[1])
       assert(alpha[1]<=2)
      uniq[hash(px.get_data())]=true
      total+=1
     assert(uniq.size()==8)
     print("UNIQUE ",logical_h," ",role," ",d," ",kind," ",uniq.size(),"/8, opaque height ",min_body_h,"..",max_body_h)
 print("GAIT_TEXTURE_CONTRACT ",total," native grid variants, every cycle 8/8 unique; min largest alpha component ",minimum_source_alpha," cells; max detached microfragments ",maximum_fragment," cells")
 vp.queue_free()
 await process_frame
 quit()
