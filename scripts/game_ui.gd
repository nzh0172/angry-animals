extends Control

var _total_cups: int = 0
var _current_cups: int = 0	
var _attempts: int = 0
@onready var VbComplete: VBoxContainer = $VBoxContainer2
@onready var AttemptLabel: Label = $MarginContainer/VBoxContainer/HBoxContainer/Attempt

# Called when the node enters the scene tree for the first time.
# Array[Node] get_nodes_in_group(group: StringName)
func _ready() -> void:
	get_tree().paused = false
	SignalHub.cup_died.connect(update_cup_count)
	SignalHub.attempt_made.connect(update_attempt_count)
	_total_cups = get_tree().get_nodes_in_group(Cup.GROUP_NAME).size() # get total cups in level_base's scene tree by checking the node type "Cup"
	update_attempt_count()

func update_cup_count(_body: StaticBody2D) -> void:
	_current_cups += 1
	if _total_cups == _current_cups:
		VbComplete.show()
		#get_tree().paused = true
		ScoreManager.set_current_level_score(_attempts)
	print(_total_cups," ", _current_cups)
	
func update_attempt_count() -> void:
	_attempts += 1
	AttemptLabel.text = "%03d" % _attempts
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back_to_main"):
		SceneManager.load_main_scene()
	
'''
GROUPS
- A tag/label on nodes, like a hashtag, used to find or act on many nodes at once 
	without knowing where they are in a tree
- It works like a hashtag: tag every cup with cup, then ask Godot for everything tagged cup.
- No node paths needed, works with any number of nodes
- Add in editor: select node > Node dock > Groups > Add
	- Added inside a scene (e.g. cup.tscn) = every instance gets it
- Add in code: add_to_group("cup")

Scene group vs Global group
- Scene group: only listed in that scene
- Global group: listed in every scene (Project Settings > Global Groups)
- Both work exactly the SAME in game; the difference is only how the editor lists them
- Convert: right-click group > Convert to Global Group (or back to Scene Group)
	- Nodes keep their group, because a group is just a name

Common code
	# All nodes in the group (Array[Node])
	var cups := get_tree().get_nodes_in_group("cup")
	
	# How many?
	print(cups.size())
	
	# The first one only
	var cup := get_tree().get_first_node_in_group("cup")
	
	# Is this node in the group?
	if body.is_in_group("cup"):
		print("hit a cup")
		
	# Call a method on every node in the group
	get_tree().call_group("cup", "wobble")
	
	# Remove a node from a group
	remove_from_group("cup")

Why groups are useful
- No hard-coded paths. You don't need $"../../Cups/Cup3". Cups can live anywhere in the tree.
- Works with any number of nodes. Add a fourth cup to a level and your code still finds it.
- Identifies what you hit. In body_entered, body.is_in_group("cup") tells you whether the animal hit a cup, the floor, or something else.

Careful
- queue_free() deletes at END of frame, so the node is still in the group until then
- Fix: remove_from_group("cup") before queue_free()

'''
