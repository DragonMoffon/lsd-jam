extends Node
## This is a bad way to handle this. I don't quite know what
## the "right" way to do this is. But to get everything feeling
## how I'd like I can't think of a better solution.[br][br]
##
## Basically, I want there to be one unified cursor. This cursor
## has three jobs. In normal gameplay it is a marker in the middle
## of the screen. While focusing it moves around the screen, and 
## changes shape when the player is looking at an interactable item.
## When there is a menu on screen the cursor acts like the normal mouse.
## I don't know how to do all three of these jobs properly.


## The player's physical body and camera
var player_body: PlayerBody
## The player's cursor used when raycasting for interactions and using GUI
var cursor: Sprite2D

func _input_paused(event: InputEvent):
	if event is InputEventMouseMotion:
		cursor.position = event.position - Vector2(160, 90)
	
func _input_focused(event: InputEvent):
	if event is InputEventMouseMotion:
		cursor.position = event.position - Vector2(160, 90)
	
func _input_walking(event: InputEvent):
	pass

func _input(event: InputEvent) -> void:
	if get_tree().paused:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		_input_paused(event)
	elif Input.is_action_pressed("focus"):
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		_input_focused(event)
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_input_walking(event)
