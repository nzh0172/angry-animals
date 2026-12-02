extends Node

var LEVEL_SCORES_DICT: LevelScoreResource = LevelScoreResource.new()
var level_selected: int = 1:
	get: return level_selected
	set (value): level_selected = value
const SCORES_PATH = "res://resources/level_score_dict.tres"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_scores_from_file()

func set_current_level_score(score: int) -> void:
	LEVEL_SCORES_DICT.try_update_current_level_score(level_selected, score)
	save_scores_to_file()
	
func get_level_best(level:int) -> int:
	return LEVEL_SCORES_DICT.get_level_best(level)

func load_scores_from_file() -> void:
	if ResourceLoader.exists(SCORES_PATH):
		LEVEL_SCORES_DICT = load(SCORES_PATH)
	
func save_scores_to_file() -> void:
	ResourceSaver.save(LEVEL_SCORES_DICT, SCORES_PATH)
