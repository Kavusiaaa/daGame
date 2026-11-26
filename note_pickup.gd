extends Area2D

@export var item_id: StringName = &"math_cheatsheet"
@export var note_title: String = "Notatka"
@export var pickup_prompt: String = "E - podnieś"
@export var interaction_distance := 64.0

var _player: Node2D
@onready var _prompt: Label = $Prompt

func _ready() -> void:
	_prompt.text = pickup_prompt
	_prompt.visible = false
	var definition := InventoryManager.get_definition(item_id)
	if definition != null and definition.icon != null:
		$Icon.texture = definition.icon
		$Icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var close := is_instance_valid(player) and global_position.distance_to(player.global_position) <= interaction_distance
	_prompt.visible = close
	if close:
		_player = player
	elif is_instance_valid(_player):
		_player = null

func _input(event: InputEvent) -> void:
	if not is_instance_valid(_player) or DialogueManager.is_active():
		return
	var pressed := event.is_action_pressed("interact")
	if event is InputEventKey:
		pressed = pressed or (event.pressed and not event.is_echo() and event.physical_keycode == KEY_E)
	if pressed:
		if InventoryManager.add_item(item_id) > 0:
			UIAudio.play_ui("click")
			queue_free()
		get_viewport().set_input_as_handled()
