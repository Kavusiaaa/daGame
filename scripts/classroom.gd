extends Node2D

const DoorScene: PackedScene = preload("res://door.tscn")

@onready var _spawn: Marker2D = $RoomSpawn

func _ready() -> void:
	MusicManager.play_game_music()
	var room_id := RoomManager.active_room_id
	var config := RoomManager.get_room(room_id)
	if not room_id.is_empty():
		AchievementManager.unlock_achievement("enter_classroom")
	if config.is_empty():
		push_warning("Unknown classroom ID '%s'; loading classroom_01." % room_id)
		room_id = &"classroom_01"
		RoomManager.select_room(room_id)
		config = RoomManager.get_room(room_id)
	_spawn.position = RoomManager.vector2_from(config.get("spawn", [0, 150]), Vector2(0, 150))
	_build_instances(config.get("furniture", []), false)
	_build_instances(config.get("npcs", []), true)
	_build_notes(config.get("notes", []))
	_build_exit(config)

func _build_notes(entries: Array) -> void:
	for entry_variant in entries:
		if not entry_variant is Dictionary:
			continue
		var entry: Dictionary = entry_variant
		var note := preload("res://note_pickup.tscn").instantiate()
		note.name = "Note_%s" % str(entry.get("id", "note"))
		note.position = RoomManager.vector2_from(entry.get("position", [0, 0]))
		note.set("item_id", StringName(str(entry.get("id", "math_cheatsheet"))))
		add_child(note)

func _build_instances(entries: Array, is_npc: bool) -> void:
	for entry_variant in entries:
		if not entry_variant is Dictionary:
			continue
		var entry: Dictionary = entry_variant
		var packed := load(str(entry.get("scene", ""))) as PackedScene
		if packed == null:
			push_warning("Missing room resource: %s" % entry.get("scene", ""))
			continue
		var instance := packed.instantiate() as Node2D
		instance.name = str(entry.get("name", "RoomObject"))
		instance.position = RoomManager.vector2_from(entry.get("position", [0, 0]))
		instance.rotation = float(entry.get("rotation", 0.0))
		instance.scale = RoomManager.vector2_from(entry.get("scale", [1, 1]), Vector2.ONE)
		if is_npc:
			instance.set("npc_name", str(entry.get("name", "Nauczyciel")))
			if entry.has("dialogue_id"):
				instance.set("dialogue_id", StringName(str(entry["dialogue_id"])))
			if entry.has("dialogue"):
				instance.set("dialogue", entry["dialogue"])
			if entry.has("return_dialogue"):
				instance.set("return_dialogue", entry["return_dialogue"])
			if not entry.has("dialogue"):
				var room_data := RoomManager.get_room()
				var room_title := str(room_data.get("name", "tej sali"))
				var npc_title := str(entry.get("name", "Nauczyciel"))
				instance.set("dialogue", [
					{"speaker": npc_title, "text": "Witaj w %s. Każda sala ma własną historię; poszukaj notatki przed lekcją." % room_title},
					{"speaker": "Gracz", "text": "Co wydarzyło się z dzwonkiem?"},
					{"speaker": npc_title, "text": "W dzienniku nie ma odpowiedzi. Zapytaj uczniów z korytarza."}
				])
				instance.set("return_dialogue", [{"speaker": npc_title, "text": "Pamiętaj o notatce. Przyda się na następnej lekcji w %s." % room_title}])
			if String(entry.get("dialogue_id", "")) == "classmate_room1":
				instance.set("dialogue", [
					{"speaker": "Kolega z klasy", "text": "Tu podobno jest spokojnie. Podobno, bo kartkówka czai się za każdym podręcznikiem."},
					{"speaker": "Gracz", "text": "Widziałeś może jakąś notatkę?"},
					{"speaker": "Kolega z klasy", "text": "Jedna leży przy ławkach. Uważaj, łatwo pomylić ją z pracą domową."}
				])
				instance.set("return_dialogue", [{"speaker": "Woźny", "text": "Ja tylko pilnuję ciszy. I tego, żeby ktoś w końcu oddał kredę."}])
			elif String(entry.get("dialogue_id", "")) == "council_room2":
				instance.set("dialogue", [
					{"speaker": "Przewodniczący Samorządu", "text": "W tej sali odbywa się zebranie. Frekwencja: ja i mój plakat."},
					{"speaker": "Gracz", "text": "Macie jakieś ogłoszenia?"},
					{"speaker": "Przewodniczący Samorządu", "text": "Tak! Znalazłem tajną notatkę koło biurka. Nie mówcie, że zdradziłem."}
				])
				instance.set("return_dialogue", [{"speaker": "Woźny", "text": "Zebranie zakończone. Plakat nadal ma głos decydujący."}])
		add_child(instance)

func _build_exit(config: Dictionary) -> void:
	var exit_door := DoorScene.instantiate() as Node2D
	exit_door.name = "ExitDoor"
	exit_door.position = RoomManager.vector2_from(config.get("exit_position", [240, 0]))
	exit_door.set("target_scene", str(config.get("return_scene", "res://school.tscn")))
	exit_door.set("target_spawn_point", NodePath(str(config.get("return_spawn", "RoomReturn01"))))
	exit_door.set("door_name", "Wyjście z sali")
	exit_door.set("interaction_text", "E - Wyjdź")
	add_child(exit_door)
