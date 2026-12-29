extends "res://QA/V23_pilot_capture.gd"
func run():
 dir=OS.get_environment("OUT")
 vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 vp.world_2d=World2D.new();root.add_child(vp);setup()
 reset_fixture(Vector2(1104,920))
 var p=Vector2(1100,859)
 var wall=Rect2(p-Vector2(47.5,45),Vector2(95,48))
 var found=false
 for r in w.walls:
  if r==wall:found=true;break
 check(found,"original fountain collider exactly 95x48")
 check(not w.valid(p-Vector2(0,20)),"solid pedestal blocks movement")
 var occupancy=PackedByteArray()
 for dy in range(-170,86,4):
  for dx in range(-88,89,4):occupancy.append(int(w.valid(p+Vector2(dx,dy))))
 var h=HashingContext.new();h.start(HashingContext.HASH_SHA256);h.update(occupancy)
 print("FOUNTAIN_GRID ",occupancy.size()," ",h.finish().hex_encode())
 var approach=[["south",Vector2(1100,922)],["west",Vector2(1014,850)],["east",Vector2(1184,850)],["behind",Vector2(1100,784)]]
 for row in approach:
  var q=row[1]
  check(w.valid(q),"walkable "+row[0])
  reset_fixture(q)
  capture(row[0])
 reset_fixture(Vector2(1104,920))
 for i in 6:
  w.t=4.0+i*0.16
  capture("water_%d"%i)
 print("FOUNTAIN_RESULT ",checks-failures,"/",checks," failures=",failures)
 w.game_audio.shutdown();await process_frame;await process_frame;vp.queue_free();await process_frame;quit(int(failures>0))
