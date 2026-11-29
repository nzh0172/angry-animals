class_name Animal extends RigidBody2D

@onready var label: Label = $Label

# do not use node2d's transform to scale collisionshape, use collisionshape's circle radius instead -- it will mess up the physicas calculation

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	label.text = "Freeze: %s\nContactCount: %s\nSleeping: %s" % [
		freeze, get_contact_count(), sleeping
	]
