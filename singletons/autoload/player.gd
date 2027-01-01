class_name PlayerAutoload extends Node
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

enum GameState {MENU, PAUSED, WALKING, FOCUSED}

var player_body: PlayerBody
var cursor: Sprite2D
var state: GameState = GameState.MENU

func _input(event: InputEvent) -> void:
	if state == GameState.MENU or state == GameState.PAUSED:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		if event is InputEventMouseMotion:
			print(event.position)
			cursor.position = 0.25 * event.position - Vector2(160, 90)
