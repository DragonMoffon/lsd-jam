extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# TODO: STINKYYYY
	get_tree().paused = true
	await $SubViewportContainer/SubViewport/DreamLoader.load_scene("res://menus/main_menu_scene.tscn", true, true)
	$SubViewportContainer/SubViewport/Overlay/Menus.show_menus()
