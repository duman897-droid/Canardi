extends SceneTree
func _initialize():call_deferred("run")
func run():
 var effect=AudioEffectCapture.new()
 effect.buffer_length=1.0
 AudioServer.add_bus_effect(0,effect,0)
 var audio=load("res://GameAudio.gd").new()
 root.add_child(audio)
 audio.setup(true,false)
 var captured=PackedVector2Array()
 # Let the real engine mix the exact shipped samples through its bounded players.
 # Synthetic cue timing, not a human gameplay recording.
 for step in 180:
  var sec=step*0.05
  audio.update_context("town" if sec<4.0 else "boss","grove" if sec<4.0 else "vault",false,0.05)
  if step in [29,37,61]:audio.play_cue("step_grass"+str(step%2),0)
  if step in [45,111,139]:audio.play_cue("sword",1)
  if step in [49,115]:audio.play_cue("impact",2)
  if step==123:audio.play_cue("damage",2)
  if step==145:audio.play_cue("heavy",2)
  if step==156:audio.play_cue("loot",2)
  if step==171:audio.play_cue("fallen",3)
  await create_timer(.05).timeout
  var available=effect.get_frames_available()
  if available>0:captured.append_array(effect.get_buffer(available))
 audio.shutdown()
 AudioServer.remove_bus_effect(0,0)
 var peak=0.0
 var bytes=PackedByteArray()
 bytes.resize(captured.size()*4)
 for i in captured.size():
  var a=captured[i]
  peak=maxf(peak,maxf(absf(a.x),absf(a.y)))
  bytes.encode_s16(i*4,roundi(clampf(a.x,-1,1)*32767))
  bytes.encode_s16(i*4+2,roundi(clampf(a.y,-1,1)*32767))
 var file=AudioStreamWAV.new()
 file.format=AudioStreamWAV.FORMAT_16_BITS
 file.mix_rate=int(AudioServer.get_mix_rate())
 file.stereo=true
 file.data=bytes
 var out=OS.get_environment("OUT")
 print("ENGINE_AUDIO_CAPTURE frames=",captured.size()," peak=",peak," rate=",file.mix_rate," discard=",effect.get_discarded_frames())
 if captured.is_empty() or peak<0.001:quit(2);return
 assert(peak<1)
 assert(file.save_to_wav(out)==OK)
 quit(0)
