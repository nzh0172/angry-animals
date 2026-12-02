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
@onready var launch_sound: AudioStreamPlayer = $LaunchSound
@onready var kick_sound: AudioStreamPlayer = $KickSound
var _start: Vector2 = Vector2.ZERO
var _drag_start: Vector2 = Vector2.ZERO
var _dragged_vector: Vector2 = Vector2.ZERO
var _is_dragging: bool = false
var arrow_scale_x: float = 0.0

const DRAG_LIM_MAX: Vector2 = Vector2(0, 60)
const DRAG_LIM_MIN: Vector2 = Vector2(-60, 0)
const IMPULSE_MULT: float = 25.0
const IMPULSE_MAX: float = 2000.0


# do not use node2d's transform to scale collisionshape, use collisionshape's circle radius instead -- it will mess up the physicas calculation

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_start = position
	arrow_scale_x = arrow.scale.x


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	label.text = "Freeze: %s\nContactCount: %s\nSleeping: %s\nis_dragging: %s\n_drag_start: %s\n_dragged_vector: %s\nimpulse length: %0.1f\narrow scale x: %0.1f" % [
		freeze, get_contact_count(), sleeping, _is_dragging, _drag_start, _dragged_vector, calculate_impulse().length(), arrow.scale.x
	]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	if _is_dragging: handle_dragging()


func handle_dragging() -> void:
	var _new_dragged_vector = get_global_mouse_position() - _drag_start
	_new_dragged_vector = _new_dragged_vector.clamp(DRAG_LIM_MIN, DRAG_LIM_MAX) # normal clamp and vector clamp is different
	
	var diff: Vector2 = _new_dragged_vector - _dragged_vector
	if diff.length() > 0 and !stretch_sound.playing: # we don't want sound overlap each frame
		stretch_sound.play()
	
	_dragged_vector = _new_dragged_vector

	position = _start + _dragged_vector
	
	scale_arrow()

func start_dragging() -> void:
	arrow.show()
	_is_dragging = true
	_drag_start = get_global_mouse_position()


func start_release() -> void:
	launch_sound.play()
	arrow.hide()
	_is_dragging = false
	freeze = false
	apply_central_impulse(calculate_impulse())

'''
IMPULSE_MAX : max impulse vect length after drag limit is applied and calculate_impulse
so IMPULSE_MAX is 2121 (2000 ish)
Base arrow scale is 0.3 --> double arrow scale is 0.6. How to do this? Using lerp (linear interpolation)
Lerp: simple way to find a point between two points:
	lerp(point_a, point_b, progress)
	formula: A + (B - A) * t

(0.3, 0.6, 0.5) : halfway between 0.3 and 0.6 is 0.45

Lerp usually takes three inputs:
• Start (A): Where you begin.
• End (B): Where you want to go.
• Progress (t): A number from 0 to 1 (like 0% to 100%) showing how far along you are.
	• t = 0 gives you the start.
	• t = 1 gives you the end.
	• t = 0.5 gives you the exact middle.

Where People Use Lerp

In programming, animation, and game design, lerp helps smooth out transitions instead of making things snap instantly:
• Moving objects: Sliding a door open or moving a character smoothly across the screen.
• Changing colors: Fading from red to blue step by step.
• Adjusting volume or size: Gradually turning sound up or shrinking a button.


impulse_len/IMPULSE_MAX = 2121/2000 = 1.06 --> clamped to 1.0
(_start - position).angle() = refer to the pic in scripts folder

'''
	
func calculate_impulse() -> Vector2:
	return (_dragged_vector * IMPULSE_MULT) * -1 # - 1 is the opposite direction (push outward)


func scale_arrow() -> void:
	var impulse_len: float = calculate_impulse().length()
	var scale_percentage: float = clamp(impulse_len / IMPULSE_MAX, 0.0, 1.0)
	arrow.scale.x = lerpf(arrow_scale_x, arrow_scale_x * 2, scale_percentage) # 0.3 --> 0.6
	arrow.rotation = (_start - position).angle()
	
	
'''
input_event ONLY fires over the collision shape
- if mouse is off the collision shape when dragging, it won't detect the drag anymore
- _unhandled_input receives every input no matter where the mouse is, so the release is always caught

call_deferred(method_name)
- freeze when drag -> unfreeze when released: changing physics state 
- inputs are being processed in parallel with physics process. 
- if input processed at the wrong time while physics are doing its physics calculation might lead to problem.
  so we defer (postpone) the method call until idle time (at the end of current frame, where it is guaranteed no physics calculation happens, 
  or anything going on and there would be no conflict)
- also useful for reload current scene/load new scenes
'''

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event.is_action_pressed("drag"):
		input_event.disconnect(_on_input_event) # One-shot so that it doesnt fire alot of signals when dragging
		start_dragging()
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("drag") and _is_dragging:
		call_deferred("start_release")


func die() -> void:
	SignalHub.emit_animal_died()
	queue_free()


func _on_sleeping_state_changed() -> void:
	if sleeping:
		for body in get_colliding_bodies(): #Returns a list of the bodies colliding with this one. Requires contact_monitor to be set to true and max_contacts_reported to be set high enough to detect all the collisions.
			if body is Cup: 
				die()
				SignalHub.emit_cup_died(body)
				print(body)

# if body hit a static body, play sound
func _on_body_entered(_body: Node) -> void:
	if !kick_sound.playing: # no need body is Cup class_name Cup since Cup is a StaticBody and physic object always react to StaticBody
		kick_sound.pitch_scale = randf_range(1.0, 1.3)
		kick_sound.play()
