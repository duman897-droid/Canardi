extends SceneTree
var w
func _initialize():call_deferred("run")
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1440,648);vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w)
 w.set_process(false);w.offline=true;w.menu="";w.s.intro_done=true;w.s.q=5;w.s.rescued=true;w.s.tips=false;w.s.citadel=true;w.s.cleared=Array(range(21));w.s.marks=Array(range(6))
 w.role=0;w.s.role=0;w.s.equipped=[null,null,null];w.s.xp=w.threshold(9);w.hp=w.cap()
 var out=[]
 var locations=w.CITIES.duplicate()
 locations.append(Vector2(1100,900))
 for center in locations:
  w.position_test(center)
  var walls=[]
  var props=[]
  for r in w.walls:
   if r.intersects(Rect2(center-Vector2(780,680),Vector2(1560,1360))):
    walls.append([r.position.x-center.x,r.position.y-center.y,r.size.x,r.size.y])
  for p in w.props:
   if (p.p-center).abs().x<750 and (p.p-center).abs().y<650:
    var tex=w.tex(p.k)
    var width=roundi(float(p.h)*tex.get_width()/tex.get_height())
    props.append([p.k,p.p.x-center.x,p.p.y-center.y,width,p.h,p.get("station",0)])
  out.append({"center":[center.x,center.y],"walls":walls,"props":props})
 var f=FileAccess.open(OS.get_environment("GEOM_OUT"),FileAccess.WRITE)
 f.store_string(JSON.stringify(out))
 f.close()
 vp.free();quit(0)
