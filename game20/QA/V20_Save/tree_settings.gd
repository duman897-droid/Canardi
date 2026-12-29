extends SceneTree
func _initialize():
 print("tree auto_accept_quit ",auto_accept_quit," quit_on_go_back ",quit_on_go_back)
 assert(not auto_accept_quit and not quit_on_go_back)
 quit()
