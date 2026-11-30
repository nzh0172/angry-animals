extends Node

signal animal_died
signal cup_died

func emit_animal_died() -> void:
	animal_died.emit()

func emit_cup_died() -> void:
	cup_died.emit()
