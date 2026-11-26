extends CanvasLayer

var _rows: Dictionary = {}
var _finished: Dictionary = {}
var _panel: PanelContainer

func _ready() -> void:
	layer = 75
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_panel = PanelContainer.new()
	_panel.position = Vector2(18, 82)
	_panel.custom_minimum_size = Vector2(270, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.055, 0.07, 0.88)
	style.border_color = Color(0.74, 0.65, 0.43, 0.85)
	style.set_border_width_all(2)
	style.set_corner_radius_all(0)
	_panel.add_theme_stylebox_override("panel", style)
	root.add_child(_panel)
	var layout := VBoxContainer.new()
	_panel.add_child(layout)
	var title := Label.new()
	title.text = "PIERWSZE KROKI"
	title.add_theme_color_override("font_color", Color(0.96, 0.82, 0.53))
	layout.add_child(title)
	_add_row(layout, "move", "WASD / strzałki — ruch")
	_add_row(layout, "interact", "E — rozmowa / podnieś")
	_add_row(layout, "inventory", "I — ekwipunek")
	_add_row(layout, "achievements", "J — osiągnięcia")
	process_mode = Node.PROCESS_MODE_ALWAYS

func _add_row(layout: VBoxContainer, id: String, text: String) -> void:
	var row := Label.new()
	row.text = "□  " + text
	row.add_theme_color_override("font_color", Color(0.9, 0.9, 0.86))
	layout.add_child(row)
	_rows[id] = row

func _process(_delta: float) -> void:
	if _rows.is_empty():
		return
	if Input.get_vector("move_left", "move_right", "move_up", "move_down") != Vector2.ZERO:
		_complete("move")
	if Input.is_action_just_pressed("interact"):
		_complete("interact")
	if Input.is_action_just_pressed("inventory"):
		_complete("inventory")
	if Input.is_action_just_pressed("achievements"):
		_complete("achievements")

func _complete(id: String) -> void:
	if _finished.has(id) or not _rows.has(id):
		return
	_finished[id] = true
	var row: Label = _rows[id]
	row.text = row.text.replace("□", "✓")
	row.add_theme_color_override("font_color", Color(0.65, 0.85, 0.63))
	var tween := create_tween()
	tween.tween_interval(0.65)
	tween.tween_property(row, "modulate:a", 0.0, 0.45)
	tween.tween_callback(row.queue_free)
	if _finished.size() == _rows.size():
		var panel_tween := create_tween()
		panel_tween.tween_interval(1.0)
		panel_tween.tween_property(_panel, "modulate:a", 0.0, 0.6)
		panel_tween.tween_callback(_panel.queue_free)
