extends Node

const MAIN = preload("uid://73utfo2eo4mr")

func load_scene(scene: PackedScene) -> void:
	get_tree().change_scene_to_packed(scene)
	
func load_main_scene() -> void:
	get_tree().change_scene_to_packed(MAIN)
