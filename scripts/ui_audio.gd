extends Node

var _streams: Dictionary = {}
var _next_player := 0
var _players: Array[AudioStreamPlayer] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for index in 8:
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_players.append(player)
	for sound in {"hover": [880.0, 0.025], "click": [520.0, 0.055], "tick": [740.0, 0.018]}:
		_streams[sound] = _make_tone(float(sound[0]), float(sound[1]))

func play_ui(sound: String) -> void:
	if not _streams.has(sound) or _players.is_empty():
		return
	var player := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	player.stream = _streams[sound]
	player.play()

func _make_tone(frequency: float, duration: float) -> AudioStreamWAV:
	var sample_rate := 22050
	var count := int(sample_rate * duration)
	var samples := PackedByteArray()
	samples.resize(count * 2)
	for i in count:
		var envelope := 1.0 - float(i) / count
		var value := int(sin(TAU * frequency * i / sample_rate) * envelope * 5000.0)
		samples.encode_s16(i * 2, value)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = samples
	return stream
