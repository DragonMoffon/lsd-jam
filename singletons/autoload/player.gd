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

## The possible states the game can be in. [br]
enum GameState {
	## The game is paused and no save is loaded
	MENU,
	## The game is paused and there is a save loaded (therefore the game is visible on screen)
	PAUSED,
	## The game is paused with no menu
	SCENE,
	## The game is unpaused and the player can use the arrow-keys to walk around
	WALKING,
	## The game is unpaused the the player has the <focus> input held down
	FOCUSED
}

## The player's physical body and camera
var player_body: PlayerBody
## The player's cursor used when raycasting for interactions and using GUI
var cursor: Sprite2D
## The current state of the game see [GameState]
var state: GameState = GameState.MENU

func _input(event: InputEvent) -> void:
	if state != GameState.WALKING and state != GameState.FOCUSED:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		if event is InputEventMouseMotion:
			cursor.position = 0.25 * event.position - Vector2(160, 90)
