extends Area2D

@onready var splash_sound: AudioStreamPlayer = $SplashSound

func _on_body_entered(body: Node2D) -> void:
	if body is Animal:
		splash_sound.play()
		body.die()
		SignalHub.attempt_made.emit()

'''
Make repeating tile sprite
- Sprite2D > Region ON
	- Set rect height to sprite height, rect width to how long you want it to repeat (ie. width*10)
	- Filter clip enabled to remove artifact
- Sprite2D > CanvasItem > Texture > Repeat: Enabled

prior to this i actually use Parallax2D to achieve the same thing
'''
