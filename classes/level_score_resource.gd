class_name LevelScoreResource extends Resource

const DEFAULT_SCORE: int = 9999

@export var level_scores: Dictionary[int, int] # [level number, score]

func get_level_best(level: int) -> int:
	return level_scores.get(level, DEFAULT_SCORE) # get(key, DEFAULT_VALUE if key doesnt exist)

func try_update_current_level_score(level:int, score: int) -> void:
	if get_level_best(level) > score:
		level_scores[level] = score
