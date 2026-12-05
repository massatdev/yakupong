extends Node

var sceneStack: Array[String] = []
var savedCamPosition := 1

func goTo(path: String):
	sceneStack.append(get_tree().current_scene.scene_file_path)
	get_tree().change_scene_to_file(path)

func goBack():
	if sceneStack.is_empty():
		return
	get_tree().change_scene_to_file(sceneStack.pop_back())
