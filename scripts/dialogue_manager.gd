extends CanvasLayer

signal dialogue_completed(dialogue_id: StringName, player: Node)

var _active := false
var _lines: Array[Dictionary] = []
var _visible_characters := 0
var _character_accumulator := 0.0
var _player: Node
var _speaker: Label
var _body: Label
var _hint: Label
var _prompt_panel: PanelContainer
var _active_dialogue_id: StringName = &""
var _await_interact_release := false
var _speaker_actor: Node2D
var _camera: Camera2D
var _camera_zoom := Vector2.ONE
var _portrait: TextureRect
var _shade: ColorRect
var _typewriter_sound_timer := 0.0
var _speaker_tween: Tween

func _ready() -> void:
	layer = 90
	_build_ui()

func _process(delta: float) -> void:
	if _await_interact_release and not Input.is_action_pressed("interact"):
		_await_interact_release = false
	if not _active or _visible_characters >= _body.text.length():
		return
	_character_accumulator += 48.0 * delta
	var characters_to_reveal := int(_character_accumulator)
	if characters_to_reveal <= 0:
		return
	_character_accumulator -= characters_to_reveal
	_visible_characters = mini(_visible_characters + characters_to_reveal, _body.text.length())
	_body.visible_characters = _visible_characters
	_typewriter_sound_timer += delta
	if _typewriter_sound_timer >= 0.08:
		_typewriter_sound_timer = 0.0
		UIAudio.play_ui("tick")
		_animate_speaker()
	if _visible_characters >= _body.text.length():
		_stop_speaker_animation()

func can_start_dialogue() -> bool:
	return not _active and not _await_interact_release

func _input(event: InputEvent) -> void:
	if not _active or get_tree().paused or _await_interact_release:
		return
	var advance_pressed := event.is_action_pressed("interact")
	if event is InputEventKey:
		advance_pressed = advance_pressed or (event.pressed and not event.is_echo() and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_E])
	elif event is InputEventMouseButton:
		advance_pressed = advance_pressed or (event.button_index == MOUSE_BUTTON_LEFT and event.pressed)
	if not advance_pressed:
		return
	get_viewport().set_input_as_handled()
	UIAudio.play_ui("click")
	_advance()

func is_active() -> bool:
	return _active

func start_dialogue(default_speaker: String, lines: Array[Dictionary], player: Node, dialogue_id: StringName = &"", actor: Node2D = null) -> void:
	if _active or lines.is_empty() or not is_instance_valid(player):
		return
	_lines = lines.duplicate(true)
	_player = player
	_speaker_actor = actor
	_shade.visible = true
	_camera = player.get_node_or_null("Camera2D") as Camera2D
	if _camera != null:
		_camera_zoom = _camera.zoom
		var zoom_tween := create_tween()
		zoom_tween.tween_property(_camera, "zoom", _camera_zoom * 1.12, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_active_dialogue_id = dialogue_id
	_await_interact_release = false
	_active = true
	if player.has_method("acquire_movement_lock"):
		player.acquire_movement_lock(&"dialogue")
	elif player.has_method("set_movement_locked"):
		player.set_movement_locked(true)
	_show_next_line(default_speaker)

func cancel_dialogue(player: Node) -> void:
	if _active and player == _player:
		_end_dialogue()

func _advance() -> void:
	if _visible_characters < _body.text.length():
		_visible_characters = _body.text.length()
		_character_accumulator = 0.0
		_body.visible_characters = _visible_characters
		return
	if _lines.is_empty():
		_end_dialogue(true)
	else:
		_show_next_line()

func _show_next_line(default_speaker := "") -> void:
	_stop_speaker_animation()
	if _lines.is_empty():
		_end_dialogue(true)
		return
	var line: Dictionary = _lines.pop_front()
	default_speaker = str(line.get("speaker", default_speaker))
	_speaker.text = str(line.get("speaker", default_speaker))
	_body.text = str(line.get("text", ""))
	_visible_characters = 0
	_character_accumulator = 0.0
	_body.visible_characters = 0
	_hint.text = "E - dalej"
	_prompt_panel.visible = true
	_show_portrait()

func _end_dialogue(completed: bool = false) -> void:
	_stop_speaker_animation()
	var finished_id := _active_dialogue_id
	var finished_player := _player
	# Clear manager state before emitting. Listeners may query or start another
	# conversation from the completion signal.
	_active = false
	_await_interact_release = true
	_active_dialogue_id = &""
	_lines.clear()
	_shade.visible = false
	if is_instance_valid(_speaker_actor):
		var speaker_sprite := _speaker_actor.get_node_or_null("Stickman") as Sprite2D
		if speaker_sprite != null:
			speaker_sprite.modulate = Color.WHITE
	if is_instance_valid(_camera):
		var zoom_tween := create_tween()
		zoom_tween.tween_property(_camera, "zoom", _camera_zoom, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_camera = null
	_speaker_actor = null
	_prompt_panel.visible = false
	_speaker.text = ""
	_body.text = ""
	_hint.text = ""
	if is_instance_valid(_player):
		if _player.has_method("release_movement_lock"):
			_player.release_movement_lock(&"dialogue")
		elif _player.has_method("set_movement_locked"):
			_player.set_movement_locked(false)
	_player = null
	if completed:
		dialogue_completed.emit(finished_id, finished_player)

func _build_ui() -> void:
	_shade = ColorRect.new()
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade.color = Color(0.0, 0.0, 0.0, 0.24)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.visible = false
	add_child(_shade)
	_prompt_panel = PanelContainer.new()
	_prompt_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_prompt_panel.offset_left = 48.0
	_prompt_panel.offset_right = -48.0
	_prompt_panel.offset_top = -166.0
	_prompt_panel.offset_bottom = -24.0
	_prompt_panel.add_theme_stylebox_override("panel", _panel_style())
	_prompt_panel.visible = false
	add_child(_prompt_panel)
	_portrait = TextureRect.new()
	_portrait.position = Vector2(-152, -320)
	_portrait.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_portrait.position = Vector2(-152, -350)
	_portrait.size = Vector2(168, 168)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait.modulate = Color(1, 1, 1, 0)
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_portrait)
	var layout := VBoxContainer.new()
	_prompt_panel.add_child(layout)
	_speaker = Label.new()
	_speaker.add_theme_font_size_override("font_size", 22)
	layout.add_child(_speaker)
	_body = Label.new()
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_theme_font_size_override("font_size", 18)
	layout.add_child(_body)
	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.add_theme_font_size_override("font_size", 14)
	layout.add_child(_hint)

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.045, 0.04, 0.94)
	style.border_color = Color(0.8, 0.72, 0.53, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(0)
	style.content_margin_left = 22.0
	style.content_margin_right = 22.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 10.0
	return style

func _show_portrait() -> void:
	_portrait.visible = true
	if not is_instance_valid(_portrait) or not is_instance_valid(_speaker_actor):
		return
	var sprite := _speaker_actor.get_node_or_null("Stickman") as Sprite2D
	if sprite == null:
		return
	if _speaker.text == "Gracz":
		var animated := _player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if animated != null:
			_portrait.texture = animated.sprite_frames.get_frame_texture(animated.animation, animated.frame)
		sprite.modulate = Color(0.55, 0.55, 0.55, 1.0)
	else:
		_portrait.texture = sprite.texture
		sprite.modulate = Color.WHITE
	_portrait.position.x = -152.0
	_portrait.modulate = Color(1, 1, 1, 0)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_portrait, "position:x", 28.0, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_portrait, "modulate:a", 1.0, 0.25)

func _animate_speaker() -> void:
	if is_instance_valid(_speaker_tween) and _speaker_tween.is_running():
		return
	var sprite: Node2D
	if _speaker.text == "Gracz" and is_instance_valid(_player):
		sprite = _player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	elif is_instance_valid(_speaker_actor):
		sprite = _speaker_actor.get_node_or_null("Stickman") as Sprite2D
	if not is_instance_valid(sprite):
		return
	_speaker_tween = create_tween()
	_speaker_tween.tween_property(sprite, "scale", Vector2(1.06, 0.94), 0.07)
	_speaker_tween.tween_property(sprite, "scale", Vector2.ONE, 0.12)

func _stop_speaker_animation() -> void:
	if is_instance_valid(_speaker_tween):
		_speaker_tween.kill()
	_speaker_tween = null
	if _speaker.text == "Gracz" and is_instance_valid(_player):
		var player_sprite := _player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if player_sprite != null: player_sprite.scale = Vector2.ONE
	if is_instance_valid(_speaker_actor):
		var actor_sprite := _speaker_actor.get_node_or_null("Stickman") as Sprite2D
		if actor_sprite != null: actor_sprite.scale = Vector2.ONE
	if is_instance_valid(_portrait):
		_portrait.scale = Vector2.ONE
		_portrait.modulate.a = 0.0
		_portrait.visible = false
