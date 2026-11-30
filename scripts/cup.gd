class_name Cup extends StaticBody2D

@onready var kick_sound: AudioStreamPlayer = $KickSound
@onready var vanish_anim: AnimationPlayer = $VanishAnim

func _ready() -> void:
	SignalHub.cup_died.connect(cup_die)

func cup_die() -> void:
	vanish_anim.play("vanish")
	#vanish_anim.connect("animation_finished", _on_vanish_anim_animation_finished)
	
func _on_vanish_anim_animation_finished(_anim_name: StringName) -> void:
	if _anim_name == "vanish":
		queue_free()
