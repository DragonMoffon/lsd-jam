class_name SaveData extends WeightData

@export_category("Details")
@export var play_time: int

@export_category("Dream")
@export var last_link: DreamLink

@export_category("Player")
@export var collected_keys: Dictionary[String, DreamKey]

var _timer: Timer

func set_timer(timer: Timer):
	if timer == null:
		_unset_timer()
		return
	timer.stop()
	timer.timeout.connect(_timer_elapsed)
	_timer = timer
	timer.start()
		
func _unset_timer():
	if _timer == null:
		return
	_timer.timeout.disconnect(_timer_elapsed)
	_timer.stop()
	_timer = null

func _timer_elapsed():
	play_time += 1
	print("Now played for %s seconds" % play_time)

func _init(init_time: int = 0, init_link: DreamLink = null, init_keys: Dictionary[String, DreamKey] = {}):
	if init_link == null:
		init_link = preload("res://dreams/dream2/dream1_link.tres")
	play_time = init_time
	last_link = init_link
	collected_keys = init_keys
