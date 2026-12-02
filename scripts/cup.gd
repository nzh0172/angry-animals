class_name Cup extends StaticBody2D

@onready var kick_sound: AudioStreamPlayer = $KickSound
@onready var vanish_anim: AnimationPlayer = $VanishAnim

const GROUP_NAME: String = "Cup"

func _ready() -> void:
	SignalHub.cup_died.connect(cup_die)

# The function parameter MUST match the signal's parameter (if signal use param)
# FIXME: when have many cups and first cup died, it died all the cups
func cup_die(body: StaticBody2D) -> void:
	body.vanish_anim.play("vanish")
	#vanish_anim.connect("animation_finished", _on_vanish_anim_animation_finished)
	
func _on_vanish_anim_animation_finished(_anim_name: StringName) -> void:
	if _anim_name == "vanish":
		queue_free()

# For scene group
func _enter_tree() -> void:
	add_to_group(GROUP_NAME)
