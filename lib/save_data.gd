class_name SaveData extends WeightData

@export_category("Details")
@export var play_time: float

@export_category("Dream")
@export var last_link: DreamLink

@export_category("Player")
@export var collected_keys: Dictionary[String, DreamKey]

var timer: Timer
