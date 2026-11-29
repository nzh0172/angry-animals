extends RigidBody2D

@onready var label: Label = $"../Label"


func _process(_delta: float) -> void:
	label.text = "Freeze: %s\nContactCount: %s\nSleeping: %s" % [
		freeze, get_contact_count(), sleeping
	]

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("unfreeze"):
		freeze = true if !freeze else false # freeze = not freeze
	if event.is_action_pressed("impulse"):
		apply_central_impulse(Vector2(200,-1000))
	if event.is_action_pressed("left_impulse"):
		apply_central_impulse(Vector2(-200,1000))

'''
Impulse forces (one-shot, only applies once)
- Linear
- Angular

Constant forces (applies all the times until cleared with vector2(0,0))
- Force on y-direction is applied according to gravity: if -980 kg/px's2 (9.8m/s2) it will float at a place and will move constantly if applied forces
if <= -980 then it will launch upwards like a rocket

Solver (the one that solve the physics calculation each frame)
- Contact monitor: turned on -->  will return signals, MUST set Max Contacts Reported > 0 for it tor return signals

Deactivation
- Sleeping: Object doesnt do any physics calculation until another object hits it
- Freeze: Cannot apply forces/gravity to object when frozen
- Lock rotation

Mass distribution
- Custom Center of mass: offset it then it will become punching bag balloon

Physics Material (is a type of Resource)
- Absorbent: an inverse of bounce (how much bounce it absorbed)
'''

'''
CollisionObject2D > Input > Pickable: On -- allows object to be picked with a mouse, have signal input_event

- Button input: what button you clicked
	0: hover
	1: LMB
	2: RMB
- Button mask: detect drag while clicking the button
	0: no drag
	1: drag

Object can be draggable if its freezed

'''
func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	print(event)
	if event is InputEventMouseMotion and event.button_mask == 1:
		position = get_global_mouse_position()
