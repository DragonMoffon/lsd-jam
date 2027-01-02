class_name DreamDoor
extends Area3D

@export_category("Link Details")
@export var link: DreamLink
@export var key: DreamKey
@export var is_touchable: bool = true
@export var is_interactable: bool = true
@export var weight_modifiers: WeightModifiers = preload(Util.DEFAULT_WEIGHT_MODIFIERS_LOCATION)

func _ready():
	if not body_entered.is_connected(touch):
		body_entered.connect(touch)

func interact():
	if is_interactable:
		navigate()
		
func touch(_body: Node3D): # The door has a mask of just the player layer so this should be fine
	if is_touchable:
		navigate()
		
func navigate(apply_weights: bool = true):
	if is_queued_for_deletion():
		return
	if apply_weights:
		DataManager.update_weights(link.weight_modifiers, weight_modifiers)
	get_tree().call_group("environment_loader", "navigate_dream", link)
 
