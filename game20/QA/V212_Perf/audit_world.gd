extends "res://World.gd"
var prep_us=0
var landscape_us=0
var setup_us=0
var setup_cache=0
var setup_rgba=0
var update_us=0
var update_calls=0
var bake_us=0
var bake_calls=0
var valid_us=0
var valid_calls=0
var projectile_us=0
var projectile_calls=0
func prepare():
 var start=Time.get_ticks_usec()
 super.prepare()
 prep_us=Time.get_ticks_usec()-start
func landscape():
 var start=Time.get_ticks_usec()
 super.landscape()
 landscape_us=Time.get_ticks_usec()-start
func setup_world():
 var start=Time.get_ticks_usec()
 super.setup_world()
 setup_us=Time.get_ticks_usec()-start
 setup_cache=cache.size()
 for key in cache:
  var tex=cache[key] as Texture2D
  if tex!=null:setup_rgba+=tex.get_width()*tex.get_height()*4
func update_cells():
 var start=Time.get_ticks_usec()
 super.update_cells()
 update_us+=Time.get_ticks_usec()-start
 update_calls+=1
func baked(k,a,w,h):
 var start=Time.get_ticks_usec()
 var prior=pixel_art.size()
 var tex=super.baked(k,a,w,h)
 if pixel_art.size()>prior:
  bake_us+=Time.get_ticks_usec()-start
  bake_calls+=1
 return tex
func valid(p):
 var start=Time.get_ticks_usec()
 var result=super.valid(p)
 valid_us+=Time.get_ticks_usec()-start
 valid_calls+=1
 return result
func projectile_barrier(from:Vector2,to:Vector2)->float:
 var start=Time.get_ticks_usec()
 var result=super.projectile_barrier(from,to)
 projectile_us+=Time.get_ticks_usec()-start
 projectile_calls+=1
 return result

var wind_us=0
var wind_count=0
var texture_miss_us=0
var texture_miss_count=0
func tex(k):
 var miss=not (k is Texture2D) and not cache.has(k)
 var begin=Time.get_ticks_usec()
 var result=super.tex(k)
 if miss:
  texture_miss_us+=Time.get_ticks_usec()-begin
  texture_miss_count+=1
 return result
func wind_frames(k):
 var start=Time.get_ticks_usec()
 super.wind_frames(k)
 wind_us+=Time.get_ticks_usec()-start
 wind_count+=1
