extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# var link := preload("res://dreams/dream2/dream1_link.tres")
	# get_tree().call_group("dream_navigation", "navigate_dream", link)
	pass
	
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
