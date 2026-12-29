extends Node
# Device-only preferences. Progress and A's validated save format remain separate.
const PREF_PATH="user://canardi_audio.cfg"
const DEFAULTS={"master":85,"music":70,"ambient":75,"effects":85,"vibration":true,"reduce_fx":false,"control_size":0,"control_opacity":0,"left_handed":false,"performance_overlay":false}
const EFFECT_HEADROOM=0.24
const MUSIC=["town","wild","boss"]
const AMBIENCE=["valley","grove","snow","marsh","amber","sand","ash","vault"]
const CUES=["sword","bow","frost","skill","impact","heavy","damage","death","fallen","loot","heal","dash","ui","confirm","step_grass0","step_grass1","step_snow0","step_snow1","step_sand0","step_sand1","step_stone0","step_stone1","step_marsh0","step_marsh1"]

var prefs=DEFAULTS.duplicate()
var enabled=false
var suspended=false
var app_suspended=false
var menu_suspended=false
var settings_open=false
var streams={}
var voices=[]
var voice_priorities=[]
var voice_stamp=[]
var sequence=0
var last_cue={}
var layers={}
var sfx_played=0
var sfx_skipped=0

func load_preferences():
 var cfg=ConfigFile.new()
 if cfg.load(PREF_PATH)!=OK:return
 for field in DEFAULTS:
  var value=cfg.get_value("audio",field,DEFAULTS[field])
  if typeof(DEFAULTS[field])==TYPE_BOOL:
   if typeof(value)==TYPE_BOOL:prefs[field]=value
  elif typeof(value)==TYPE_INT:prefs[field]=clampi(value,0,100)

func persist():
 var cfg=ConfigFile.new()
 for field in DEFAULTS:cfg.set_value("audio",field,prefs[field])
 if cfg.save(PREF_PATH+".tmp")!=OK:return false
 return DirAccess.rename_absolute(ProjectSettings.globalize_path(PREF_PATH+".tmp"),ProjectSettings.globalize_path(PREF_PATH))==OK

func make_player():
 var player=AudioStreamPlayer.new()
 player.volume_db=-80.0
 add_child(player)
 return player

func setup(playback,read_preferences=true):
 enabled=playback
 if read_preferences:load_preferences()
 if not enabled:return
 for i in 4:
  voices.append(make_player())
  voice_priorities.append(0)
  voice_stamp.append(0)
 for key in ["music","ambient"]:
  layers[key]={"player":make_player(),"key":"","requested":"","gain":0.0}

func asset(key):
 if streams.has(key):return streams[key]
 var loop=key.begins_with("music_") or key.begins_with("amb_")
 var path="res://audio/"+key+(".ogg" if loop else ".wav")
 if not ResourceLoader.exists(path):return null
 var stream=load(path) as AudioStream
 if stream is AudioStreamOggVorbis:stream.loop=true
 if stream:streams[key]=stream
 return stream

func set_preference(key,value):
 if not DEFAULTS.has(key):return false
 if typeof(DEFAULTS[key])==TYPE_BOOL:
  if typeof(value)!=TYPE_BOOL:return false
  prefs[key]=value
 else:
  if typeof(value)!=TYPE_INT:return false
  prefs[key]=clampi(value,0,100)
 refresh_volume()
 return persist()

func level(key):
 return float(prefs.master*prefs[key])/10000.0

func decibels(value):
 return linear_to_db(value) if value>0.0001 else -80.0

func refresh_volume():
 for p in voices:p.volume_db=decibels(level("effects")*EFFECT_HEADROOM)
 for key in layers:
  var layer=layers[key]
  layer.player.volume_db=decibels(level(key)*layer.gain)

func apply_suspend():
 var value=app_suspended or menu_suspended
 if value==suspended:return
 suspended=value
 for key in layers:layers[key].player.stream_paused=value
 if value:
  for p in voices:p.stop()
  if OS.has_feature("android") or OS.has_feature("ios"):Input.vibrate_handheld(0)

func suspend_app(value):
 app_suspended=value
 apply_suspend()

func update_context(music,ambience,paused,dt):
 if not enabled:return
 menu_suspended=paused
 apply_suspend()
 if suspended:return
 tick_layer("music","music_"+music,dt)
 tick_layer("ambient","amb_"+ambience,dt)

func tick_layer(group,wanted,dt):
 var layer=layers[group]
 var p=layer.player
 layer.requested=wanted
 # Sequential crossfade envelope: at most one stream per layer and no volume jump.
 if layer.key!=wanted:
  layer.gain=move_toward(layer.gain,0.0,dt*2.6)
  if layer.gain<=0.001:
   var stream=asset(wanted)
   if stream:
    p.stop()
    p.stream=stream
    p.volume_db=-80.0
    p.play()
    layer.key=wanted
 else:
  layer.gain=move_toward(layer.gain,1.0,dt*1.4)
 p.volume_db=decibels(level(group)*layer.gain)

func play_cue(key,priority=1,force_ui=false):
 if not enabled or app_suspended or (suspended and not force_ui) or level("effects")<=0.0001:return false
 var now=Time.get_ticks_msec()
 if not force_ui and now-int(last_cue.get(key,-10000))<(95 if key.begins_with("step_") else 45):
  sfx_skipped+=1
  return false
 var stream=asset(key)
 if stream==null:return false
 var selected=-1
 for i in voices.size():
  if not voices[i].playing:
   selected=i
   break
 if selected<0:
  # Footstep can't steal a hit or loot voice. A large hit may replace the oldest weaker cue.
  for i in voices.size():
   if voice_priorities[i]>priority:continue
   if selected<0 or voice_priorities[i]<voice_priorities[selected] or (voice_priorities[i]==voice_priorities[selected] and voice_stamp[i]<voice_stamp[selected]):selected=i
 if selected<0:
  sfx_skipped+=1
  return false
 var p=voices[selected]
 p.stop()
 p.stream=stream
 p.pitch_scale=1.0
 p.volume_db=decibels(level("effects")*EFFECT_HEADROOM)
 p.play()
 sequence+=1
 voice_stamp[selected]=sequence
 voice_priorities[selected]=priority
 last_cue[key]=now
 sfx_played+=1
 return true

func haptic(duration,amplitude):
 if enabled and not suspended and prefs.vibration and (OS.has_feature("android") or OS.has_feature("ios")):Input.vibrate_handheld(duration,amplitude)

func shutdown():
 enabled=false
 for p in voices:
  p.stop()
  p.stream=null
 for layer in layers.values():
  layer.player.stop()
  layer.player.stream=null
 streams.clear()
 # Player children are automatically destroyed with this node.

func _exit_tree():shutdown()
