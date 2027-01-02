class_name Menu extends Control

const MENU_SPEED := 0.4
const MENU_LOCATION := Vector2(160.0, 90.0)

@onready var origin_position := position

func show_menu():
	return move_menu(MENU_LOCATION)
	
func hide_menu():
	return move_menu(origin_position)

func move_menu(new_position: Vector2) -> Tween:
	if new_position == position:
		return null
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(self, "position", new_position, MENU_SPEED).from_current().set_trans(Tween.TRANS_QUAD)
	return tween
