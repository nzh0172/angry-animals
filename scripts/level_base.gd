extends Node

@onready var spawn_marker: Marker2D = $spawn
@export var a: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SignalHub.animal_died.connect(spawn_animal) # when animal died, respawn
	spawn_animal()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func spawn_animal() -> void:
	var new_animal: Animal = a.instantiate()
	new_animal.position = spawn_marker.position
	new_animal.freeze = true
	
	#add_child(new_animal) -- debugger will return warning (you are trying to change some physics properties while physics calculation is being done with that property
	#the game might work but the physics will not work properly
	call_deferred("add_child", new_animal)
