class_name Animal extends RigidBody2D

'''
How dragging works:
	Dragging feels jumpy:
	- 	When you click any part of bird that isnt the center, bird 'jumps' to that cursor location
	-	It's because the bird's position is at the center, since we were tryna update the position,
		it moved the bird's center to the cursor
	-	We need to account for the offset (the difference) to fix this (_drag_start and _dragged_vector)
	-	_start = bird's position (based on its center)
	Clamp the drag :
	-	to simulate the limited catapult range
	-	play the stretched sound if theres a difference between current dragged_vector and new_dragged_vector AT CURRENT FRAME
	
_drag_start = the mouse position at the moment you click.
_dragged_vector =  how far the mouse has moved since then (current mouse position minus _drag_start).
_start = where the bird started.
New position = _start + _dragged_vector. You move the bird by how far the mouse moved, not to where the mouse is, so it never snaps its centre to the cursor.

'''

@onready var label: Label = $Label
@onready var arrow: Sprite2D = $Arrow
@onready var stretch_sound: AudioStreamPlayer = $StretchSound
var _start: Vector2 = Vector2.ZERO
var _drag_start: Vector2 = Vector2.ZERO
var _dragged_vector: Vector2 = Vector2.ZERO
var _is_dragging: bool = false

const DRAG_LIM_MAX: Vector2 = Vector2(0, 60)
const DRAG_LIM_MIN: Vector2 = Vector2(-60, 0)


# do not use node2d's transform to scale collisionshape, use collisionshape's circle radius instead -- it will mess up the physicas calculation

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_start = position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	label.text = "Freeze: %s\nContactCount: %s\nSleeping: %s\nis_dragging: %s\n_drag_start: %s\n_dragged_vector: %s" % [
		freeze, get_contact_count(), sleeping, _is_dragging, _drag_start, _dragged_vector	
	]

func _physics_process(_delta: float) -> void:
	if _is_dragging: handle_dragging()


func handle_dragging() -> void:
	var _new_dragged_vector = get_global_mouse_position() - _drag_start
	_new_dragged_vector = _new_dragged_vector.clamp(DRAG_LIM_MIN, DRAG_LIM_MAX) # normal clamp and vector clamp is different
	
	var diff: Vector2 = _new_dragged_vector - _dragged_vector
	if diff.length() > 0 and !stretch_sound.playing:
		stretch_sound.play()
	
	_dragged_vector = _new_dragged_vector

	position = _start + _dragged_vector

func start_dragging() -> void:
	arrow.show()
	_is_dragging = true
	_drag_start = get_global_mouse_position()

	
func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event.is_action_pressed("drag"):
		input_event.disconnect(_on_input_event) # One-shot so that it doesnt fire alot of signals when dragging
		start_dragging()
