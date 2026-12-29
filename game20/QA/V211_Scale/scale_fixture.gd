extends "res://World.gd"
var drawn_pose=""
var drawn_height=0
var drawn_pivot=Vector2.ZERO
func v21_actor_put(key,p:Vector2,h:int,flip=false):
 if p.is_equal_approx(player) and (key.begins_with("hero") or key.begins_with("a") or key.begins_with("w") or key.begins_with("run")):
  drawn_pose=key
  drawn_height=h
  drawn_pivot=p
 super.v21_actor_put(key,p,h,flip)
