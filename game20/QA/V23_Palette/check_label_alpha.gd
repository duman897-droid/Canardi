extends SceneTree
class Probe:
 extends "res://Painter.gd"
 var seen=[]
 func write_ui(message,p,tone,limit=2000):
  seen.append([message,p,tone,limit,control_alpha])
func _initialize():call_deferred("run")
func run():
 var painter=Probe.new()
 painter.control_alpha=0.75
 painter.in_world=true
 painter.label_at("plain",Vector2(5,9))
 painter.label_at("fade",Vector2(8,12),0.55)
 var queued=painter.labels[0].size()==2 and painter.labels[1].size()==3
 painter.end_world()
 var restored=painter.control_alpha==0.75
 var alpha_ok=is_equal_approx(painter.seen[0][4],0.75) and is_equal_approx(painter.seen[1][4],0.55)
 painter.label_at("direct",Vector2.ZERO,0.4)
 var direct_ok=is_equal_approx(painter.seen[2][4],0.4) and is_equal_approx(painter.control_alpha,0.75)
 print("legacy queue=",queued," restore=",restored," drawn alpha=",alpha_ok," direct=",direct_ok)
 painter.free()
 quit(0 if queued and restored and alpha_ok and direct_ok else 1)
