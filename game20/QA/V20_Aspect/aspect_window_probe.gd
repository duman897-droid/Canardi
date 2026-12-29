extends SceneTree
func _initialize():
 call_deferred("run")
func run():
 root.gui_embed_subwindows=true
 for aspect in [Window.CONTENT_SCALE_ASPECT_KEEP,Window.CONTENT_SCALE_ASPECT_EXPAND]:
  var window=Window.new()
  window.size=Vector2i(1440,648)
  window.content_scale_size=Vector2i(1152,648)
  window.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
  window.content_scale_aspect=aspect
  root.add_child(window)
  await process_frame
  print("EMBEDDED ",aspect," physical=",window.size," logical=",window.get_visible_rect().size," stretch=",window.get_stretch_transform())
  window.queue_free()
 quit()
