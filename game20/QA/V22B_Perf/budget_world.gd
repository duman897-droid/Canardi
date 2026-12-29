extends "res://World.gd"
var warm_times=[]
var active_times=[]
func prewarm_boundary(travel:Vector2):
 var start=Time.get_ticks_usec()
 super.prewarm_boundary(travel)
 var dt=Time.get_ticks_usec()-start
 if dt>100:warm_times.append(dt)
func update_cells():
 var old=center
 var start=Time.get_ticks_usec()
 super.update_cells()
 if center!=old:active_times.append(Time.get_ticks_usec()-start)
