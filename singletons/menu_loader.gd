extends Node

var current_menu: Node

signal menu_loaded

func show_menu():
	pass
	
func hide_menu():
	if current_menu == null:
		return
