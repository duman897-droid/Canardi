extends SceneTree
var w
func _initialize():call_deferred("run")
func run():
 w=load("res://World.tscn").instantiate();root.add_child(w);w.set_process(false);w.offline=true;w.menu="";w.s.intro_done=true;w.s.q=5;w.s.rescued=true
 var areas=[]
 for i in 7:areas.append(["cityRoad"+str(i),w.CITIES[i]])
 areas.append(["cityRoadStarterNorth",Vector2(1134,644)])
 areas.append(["cityRoadStarterSouth",Vector2(1108,1328)])
 var tested=0;var bad=0
 for area in areas:
  var im=w.tex(area[0]).get_image()
  var top=area[1]-Vector2(im.get_size())
  var count=0;var fail=0
  # Real collision lookup at every fifth native paver pixel, sorted by scanline.
  for y in range(0,im.get_height(),5):
   for x in range(0,im.get_width(),5):
    if im.get_pixel(x,y).a<0.5:continue
    var p=top+Vector2(x*2+1,y*2+1)
    w.player=p;w.update_cells()
    count+=1
    if not w.valid(p):
     fail+=1;print("PAVER_SOLID ",area[0]," ",p)
  tested+=count;bad+=fail
  print("PAVER_MASK ",area[0]," ",count-fail,"/",count," conflicts ",fail)
 print("PAVER_MASK_TOTAL ",tested-bad,"/",tested," conflicts ",bad)
 w.free();quit(1 if bad else 0)
