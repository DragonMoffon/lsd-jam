extends Node

@export var fader: ColorRect
@export_range(0.0, 10.0) var fade_time: float = 0.5
var current_dream: Node3D
var current_scene: Node3D
var navigating: bool = false

var origin: Node3D

signal scene_navigated
signal dream_navigated

func navigate_dream(link: DreamLink) -> void:
	if link == null:
		unload()
	else:
		load_dream(link)
		
func navigate_scene(scene: String) -> void:
	if scene == null:
		unload()
	else:
		load_scene(scene)

func unload():
	if navigating or current_dream == null:
		return

	_unload_environment()
	await get_tree().process_frame
	current_dream = null

func load_dream(link: DreamLink, skip_fade_in: bool = false, skip_fade_out: bool = false) -> void:
	if _hold_nav():
		return
	var end_paused = _prep_load(link.dream)
	var tween = await _fade_in(link.fade_color, skip_fade_in)
	await _unload_environment()
	_spawn_player(link)
	await _instantiate_dream(link.dream)
	get_tree().paused = end_paused
	
	await _fade_out(tween, skip_fade_out)
	
	_release_nav()
	dream_navigated.emit()

func load_scene(scene: String, skip_fade_in: bool = false, skip_fade_out: bool = false) -> void:
	if _hold_nav():
		return
	var end_paused = _prep_load(scene)
	var tween = await _fade_in(Color.BLACK, skip_fade_in)
	
	await _unload_environment()
	_unload_player()
	
	await _instatiate_scene(scene)

	get_tree().paused = end_paused
	await _fade_out(tween, skip_fade_out)

	_release_nav()
	scene_navigated.emit()

## If we are already navigating ignore any requests to navigate again
func _hold_nav():
	if navigating:
		return true
	navigating = true
	return false

## Clear navigate as we are done changing scene/dream
func _release_nav():
	navigating = false

func _prep_load(path: String) -> bool:
	Engine.set_time_scale(1.0)
	var pause = get_tree().paused
	get_tree().paused = true
	ResourceLoader.load_threaded_request(path)
	return pause

func _fade_in(colour: Color, skip: bool) -> Tween:
	if skip:
		fader.color = Color(colour, 1.0)
	else:
		fader.color = Color(colour, 0.0)
	fader.visible = true
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale(true)
	var fade_in = tween.tween_property(fader, "color:a", 1.0, fade_time)
	tween.tween_property(fader, "color:a", 0.0,  fade_time)
	await fade_in.finished
	tween.pause()
	return tween
	
func _fade_out(tween: Tween, skip: bool):	
	if not skip:
		tween.play()
		await tween.finished
	fader.visible = false
	tween.kill()

func _unload_environment():
	if current_dream != null:
		current_dream.queue_free()
	if current_scene != null:
		current_scene.queue_free()

	# wait frame to ensure the node has been unloaded before loading next dream
	await get_tree().process_frame
	current_dream = null
	current_scene = null

func _spawn_player(link: DreamLink):
	# Update saves information about active link and active dream
	DataManager.save.last_link = link
	
	# Place Player
	if not is_ancestor_of(Player.player_body):
		add_child(Player.player_body)
	Player.player_body.spawn(link.location, link.pitch, link.yaw)
	# Unpause the phyiscs engine to actually move the player before we spawn the new scene in
	set_physics_process(true)

func _unload_player():
	if is_ancestor_of(Player.player_body):
		remove_child(Player.player_body)

func _instantiate_dream(path: String):
	# Get async loaded level and add to node tree
	var packed_dream: PackedScene = ResourceLoader.load_threaded_get(path)
	current_dream = packed_dream.instantiate()
	current_dream.position = Vector3(0.0, 0.0, 0.0)
	add_child(current_dream)

	# wait frame to ensure the node has been added to node tree
	await get_tree().process_frame

func _instatiate_scene(path: String):
	# Get async loaded level and add to node tree
	var packed_scene: PackedScene = ResourceLoader.load_threaded_get(path)
	current_scene = packed_scene.instantiate()
	current_scene.position = Vector3(0.0, 0.0, 0.0)
	add_child(current_scene)

	# wait frame to ensure the node has been added to node tree
	await get_tree().process_frame
	
