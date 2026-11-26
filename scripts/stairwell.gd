extends Node2D
@export var caption="UP"
@export_file("*.tscn") var target_scene=""
@export var target_spawn_path:NodePath=NodePath("StairArrival")
var player:Node2D
var prompt:Label
var busy=false
var step_sound:AudioStreamPlayer
func _ready():
	prompt=Label.new(); prompt.text="E - "+caption; prompt.position=Vector2(-28,-54)
	prompt.add_theme_font_size_override("font_size",14); add_child(prompt)
	step_sound=AudioStreamPlayer.new()
	var wav=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS; wav.mix_rate=22050; wav.stereo=false
	var samples=PackedByteArray()
	for i in range(2205):
		var envelope=1.0-float(i)/2205.0
		var sample=int(sin(float(i)*0.19)*envelope*4200.0)
		samples.append(sample & 255); samples.append((sample >> 8) & 255)
	wav.data=samples; step_sound.stream=wav; add_child(step_sound)
	queue_redraw()
func _draw():
	draw_rect(Rect2(-16,-16,32,32),Color("#30252d"))
	draw_rect(Rect2(-14,8,28,6),Color("#986344")); draw_rect(Rect2(-10,2,24,6),Color("#b98251"))
	draw_rect(Rect2(-6,-4,20,6),Color("#d7aa69")); draw_rect(Rect2(-2,-10,16,6),Color("#f0ce83"))
func _process(_d):
	player=get_tree().get_first_node_in_group("player")
	prompt.visible=is_instance_valid(player) and global_position.distance_to(player.global_position)<72
func _input(e):
	if busy or not prompt.visible or e.is_echo() or DialogueManager.is_active(): return
	if e.is_action_pressed("interact") or (e is InputEventKey and e.pressed and e.keycode==KEY_E):
		var dest=get_tree().current_scene.get_node_or_null(target_spawn_path)
		if dest:
			busy=true
			step_sound.play()
			await step_sound.finished
			TransitionManager.transition_player(player,dest.global_position,target_scene,target_spawn_path)
		get_viewport().set_input_as_handled()
