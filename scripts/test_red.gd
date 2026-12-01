extends ColorRect


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("drag"):
		print("%s _input" % name)
		if name == "green": get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("drag"):
		print("%s _unhandled_input" % name)
		
func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("drag"):
		print("%s _gui_input" % name)
	
'''
1. Input handling sequence propagate top to bottom (each step runs before the next)
	_input											[Every node]
		└	_gui_input								[Control nodes only, under the mouse]
			└	_unhandled_key_input				[Keyboard input only]
				└	_unhandled_input				[Mouse click, etc]
						└	_input_event (signal)	[Collision shapes only/CollisionObject2D with Pickable on] -- demo in test_animal.gd

2. Input received from bottom to top of scene tree (regardless of canvasLayer order)
		_input
	▲		└	animal
	|		└	red
	|			└	green
	|		└	blue

3. Stopping the chain
	- In code: get_viewport().set_input_as_handled()
	- Control with Mouse Filter = Stop does this automatically in _gui_input (by default)
	- Input.is_action_pressed() is NOT affected by this
	
PROBLEM: Our newly added GameUI blocked clicks on the animal
	[]	When clicking on animal, no overlap with any gui
			blue _input
			green _input
			red _input
			animal _input
			blue _unhandled_input
			green _unhandled_input
			red _unhandled_input
			animal _unhandled_input
			animal _input_event		<<<<<<<<<<<<<< reached the last step ✅


	[]	When clicking on animal behind blue
			blue _input
			green _input
			red _input
			animal _input
			blue _gui_input <<<<<<< blue marked it handled, the animal never gets it ❌
			
	[] With get_viewport().set_input_as_handled()
			blue _input
			green _input <<<<<<< handled
		

- Input is given to all, going downward of input handling method until one blocks it
- TO FIX: Control > Mouse > Filter: Pass (Propagate Up) or Ignore
	- Ignore - (best for a display-only HUD)
	- Pass also works if no parent Control is set to Stop


'''
