extends Node

signal animal_died
signal cup_died
signal attempt_made

func emit_animal_died() -> void:
	animal_died.emit()

func emit_cup_died() -> void:
	cup_died.emit()

func emit_attempt_made() -> void:
	attempt_made.emit()
