extends TextureButton

@export var level_number: int
@export var level_scene: PackedScene

@onready var level: Label = $MarginContainer/VBoxContainer/Level
@onready var score: Label = $MarginContainer/VBoxContainer/Score

func _ready() -> void:
	level.text = str(level_number)
	ScoreManager.level_selected = level_number
	score.text = "%d" % ScoreManager.get_level_best(level_number)

func _on_mouse_entered() -> void:
	scale = Vector2(1.3,1.3)

func _on_mouse_exited() -> void:
	scale = Vector2.ONE

func _on_pressed() -> void:
	SceneManager.load_scene(level_scene)
	#get_tree().change_scene_to_file("res://scenes/level_%d.tscn" % level_number) -- this works too
