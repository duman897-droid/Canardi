extends SceneTree
var world
var viewport_wrap
var out=""
var passed=0
var failures=0
var stage=""
func _initialize():call_deferred("run")
func check(value,label):
 if not value:
  printerr("FAIL ",label)
  failures+=1
  return
 passed+=1
 print("PASS ",label)
func touch(p,id=0):
 var pos=world.ui_screen(p)
 for press in [true,false]:
  var e=InputEventScreenTouch.new()
  e.index=id
  e.position=pos
  e.pressed=press
  world._input(e)
func cap_pic(name):
 if out=="":return
 var was=world.offline
 world.offline=true
 world.frame.fill(Color(0,0,0,0))
 world.display()
 check(world.frame.save_png(out+"/"+name+".png")==OK,"capture "+name)
 world.offline=was
func run():
 var ratio=OS.get_environment("WIDE")
 out=OS.get_environment("OUT")
 viewport_wrap=SubViewport.new()
 viewport_wrap.size=Vector2i(1440,648) if ratio=="yes" else Vector2i(1152,648)
 viewport_wrap.world_2d=World2D.new()
 root.add_child(viewport_wrap)
 world=load("res://World.tscn").instantiate()
 viewport_wrap.add_child(world)
 var audio=world.game_audio
 check(audio!=null and audio.enabled,"audio setup actual World")
 if OS.get_environment("RELOAD")=="yes":
  check(audio.prefs.master==50,"master preference reloaded")
  check(audio.prefs.effects==0,"muted SFX reloaded")
  check(audio.prefs.vibration==false,"vibration preference reloaded")
  check(world.reduced_fx,"reduced_fx saved record reloaded")
  var store=load("res://SaveStore.gd")
  check(store.read_record(store.MANUAL_BACKUP,true)!=null,"manual backup remains valid")
  print("AUDIO_RELOAD_RESULT ",passed," failures=",failures)
  audio.shutdown()
  quit(1 if failures else 0)
  return
 check(world.menu=="origin","normal origin class flow")
 cap_pic("origin")
 touch(Vector2(218,232))
 touch(Vector2(918,557))
 check(world.menu=="intro","class selected by touch")
 touch(Vector2(1050,52))
 check(world.menu=="","intro skip by touch")
 for key in audio.CUES:
  var stream=audio.asset(key)
  check(stream!=null and stream.get_length()>0.05,"cue "+key)
  check(is_same(stream,audio.asset(key)),"cached "+key)
 for key in audio.MUSIC:
  var track=audio.asset("music_"+key)
  check(track is AudioStreamOggVorbis and track.loop and track.get_length()>15,"music loop "+key)
 for key in audio.AMBIENCE:
  var track=audio.asset("amb_"+key)
  check(track is AudioStreamOggVorbis and track.loop and track.get_length()>15,"ambience loop "+key)
 check(audio.voices.size()==4 and audio.layers.size()==2,"bounded voice pool")
 for i in 12:world.tick_audio(.1)
 check(audio.layers.music.key=="music_town" and audio.layers.ambient.key=="amb_valley","initial town and biome context")
 var cue_before=audio.sfx_played
 world.action(0)
 check(audio.sfx_played>cue_before and audio.last_cue.has("sword"),"actual sword action cue")
 cue_before=audio.sfx_played
 world.hurt(18)
 check(audio.sfx_played>cue_before and audio.last_cue.has("damage"),"actual hurt cue")
 # Walk a clear route using normal movement. Cue accumulator follows actual displacement.
 # The synchronous QA ticks do not wait for real-time sounds to finish. Let
 # the footsteps run with no competing active impact/UI voices.
 for voice in audio.voices:voice.stop()
 world.swing=0
 world.cooldown=0
 for i in 12:world.game(.04,Vector2.LEFT,false)
 check(audio.last_cue.has("step_grass0") or audio.last_cue.has("step_grass1"),"walk emits surface footstep")
 # Confirm a real item delivery triggers the reward cue.
 cue_before=audio.sfx_played
 world.reward_item(world.roll_item(1,0,1))
 check(audio.sfx_played>cue_before and audio.last_cue.has("loot"),"item reward cue")
 world.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 check(world.menu=="pause","back pause")
 world.tick_audio(.1)
 check(audio.suspended and audio.layers.music.player.stream_paused and audio.layers.ambient.player.stream_paused,"pause streaming loops")
 cap_pic("pause")
 touch(Vector2(576,476))
 check(world.menu=="settings","pause settings button")
 cap_pic("settings_full")
 # Equivalent to exact tap on the true slider, not direct state mutation.
 touch(Vector2(691,140))
 check(audio.prefs.master==50,"master slider 50 percent")
 touch(Vector2(590,293))
 check(audio.prefs.effects==0,"effects slider muted")
 touch(Vector2(720,344))
 check(not audio.prefs.vibration,"vibration toggle")
 touch(Vector2(720,395))
 check(world.reduced_fx,"reduced FX toggle")
 check(not audio.play_cue("impact",2),"muted effects ignored")
 cap_pic("settings_changed")
 var store=load("res://SaveStore.gd")
 touch(Vector2(765,545))
 check(store.read_record(store.MANUAL_BACKUP,true)!=null,"manual backup actual valid record")
 check(store.read_record(store.CURRENT,true)!=null and store.read_record(store.BACKUP,true)!=null,"automatic/current remain valid")
 check(store.read_record(store.CURRENT,true)==store.read_record(store.MANUAL_BACKUP,true),"manual exact active record")
 cap_pic("backup")
 touch(Vector2(382,545))
 check(world.menu=="pause","settings back")
 touch(Vector2(402,413))
 check(world.menu=="","pause resume")
 world.tick_audio(.1)
 check(not audio.suspended and not audio.layers.music.player.stream_paused,"loops resumed")
 # Real normal notification entry; application state must not be confused with game pause.
 world.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
 check(audio.suspended,"app background stops SFX")
 world.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
 check(not audio.suspended,"app resumed")
 # Use isolated ready-made progress fixture and original game routines to select boss.
 world.s.q=3
 world.reset_enemies()
 world.position_test(Vector2(2390,878))
 world.audio_poll=0
 for i in 20:world.tick_audio(.1)
 check(world.audio_track=="boss" and audio.layers.music.key=="music_boss","boss context")
 # Active old quest state remains valid; transition away from the boss.
 world.position_test(Vector2(1100,948))
 world.audio_poll=0
 for i in 20:world.tick_audio(.1)
 check(audio.layers.music.key=="music_town","town return after boss context")
 print("AUDIO_SETTINGS_RESULT ",passed," failures=",failures," view ",viewport_wrap.size)
 audio.shutdown()
 world.set_process(false)
 await process_frame
 await process_frame
 await create_timer(0.2).timeout
 viewport_wrap.free()
 await process_frame
 quit(1 if failures else 0)
