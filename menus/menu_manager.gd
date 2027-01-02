extends ColorRect

@onready var main_menu: Menu = $MainMenu
@onready var saves_menu: Menu = $SavesMenu
@onready var settings_menu: Menu = $SettingsMenu
@onready var credits_menu: Menu = $CreditsMenu
var visible_menu: Menu

signal main_menu_shown
signal save_menu_shown
signal settings_menu_shown
signal credits_menu_shown

@onready var origin_transparency = color.a

func _ready():
	main_menu.position = credits_menu.origin_position

func quit_game():
	if DataManager.is_save_loaded():
		DataManager.unload_save()
	else:
		DataManager.write_state()
		get_tree().quit()
	
func play_game():
	if get_tree().paused:
		get_tree().paused = false
	if Player.state != Player.GameState.MENU:
		return
	
	DataManager.load_save(null)

func hide_menus():
	var tween = main_menu.move_menu(credits_menu.origin_position)
	saves_menu.hide_menu()
	settings_menu.hide_menu()
	credits_menu.hide_menu()
	if tween != null:
		tween.parallel().tween_property(self, "color:a", 0, Menu.MENU_SPEED).from_current()
	else:
		tween = create_tween().tween_property(self, "color:a", 0, Menu.MENU_SPEED).from_current()
	await tween.finished
	visible = false
	visible_menu = null
	
func show_menus():
	visible = true
	create_tween().tween_property(self, "color:a", origin_transparency, Menu.MENU_SPEED)
	show_main_menu()
	get_tree().paused = true
	
func show_main_menu():
	var tween = main_menu.show_menu()
	saves_menu.hide_menu()
	settings_menu.hide_menu()
	credits_menu.hide_menu()
	if tween != null:
		await tween.finished
	main_menu_shown.emit()
	visible_menu = main_menu
	
func show_saves_menu():
	main_menu.move_menu(credits_menu.origin_position)
	var tween = saves_menu.show_menu()
	if tween != null:
		await tween.finished
	save_menu_shown.emit()
	visible_menu = saves_menu
		
func show_settings_menu():
	main_menu.move_menu(credits_menu.origin_position)
	var tween = settings_menu.show_menu()
	if tween != null:
		await tween.finished
	settings_menu_shown.emit()
	visible_menu = settings_menu
	
func show_credits_menu():
	main_menu.move_menu(settings_menu.origin_position)
	var tween = credits_menu.show_menu()
	if tween != null:
		await tween.finished
	credits_menu_shown.emit()
	visible_menu = credits_menu

func _input(event):
	if not event.is_pressed():
		return
	if event.is_action("ui_pause"):
		if visible_menu == null:
			show_menus()
		elif visible_menu != main_menu:
			show_main_menu()
		elif Player.state == Player.GameState.PAUSED:
			hide_menus()
