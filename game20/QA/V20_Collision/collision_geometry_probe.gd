extends SceneTree
func _initialize():
 var world=load("res://Frontier.gd").new()
 var box=Rect2(0,0,10,10)
 assert(world.projectile_rect_entry(Vector2(10,5),Vector2(20,5),box)>1.0)
 assert(is_equal_approx(world.projectile_rect_entry(Vector2(20,5),Vector2(-10,5),box),1.0/3.0))
 assert(is_equal_approx(world.projectile_rect_entry(Vector2(-1,-1),Vector2(1,1),box),0.5))
 assert(world.projectile_rect_entry(Vector2(-4,10),Vector2(14,10),box)>1.0)
 assert(world.projectile_rect_entry(Vector2(5,5),Vector2(5,5),box)==0.0)
 assert(world.projectile_rect_entry(Vector2(-4,-4),Vector2(-2,-2),box)>1.0)
 assert(world.projectile_rect_entry(Vector2(15,5),Vector2(10,5),box)==1.0)
 print("SWEEP_GEOMETRY_EDGE_CASES 7/7")
 world.free()
 quit()
