extends Node
const STAIR_SCRIPT = preload("res://scripts/stairwell.gd")
func _ready():
	var path = get_tree().current_scene.scene_file_path
	var f = 0
	if path.ends_with("school_floor1.tscn"): f = 1
	elif path.ends_with("school_floor2.tscn"): f = 2
	if f == 0:
		for no in [3,4]:
			var extra = preload("res://door.tscn").instantiate()
			extra.name = "DoorSala_%d" % no
			extra.position = Vector2(600 + (no-3)*180, -48)
			extra.set("target_scene", "res://classroom.tscn")
			extra.set("target_room_id", StringName("classroom_%03d" % no))
			extra.set("target_spawn_point", NodePath("RoomSpawn"))
			extra.set("door_name", "Sala %d" % no)
			extra.set("interaction_text", "E - Sala %d" % no)
			get_parent().add_child(extra)
	if f > 0:
		for n in get_parent().get_children():
			if n.name in ["Door","Door_01","Dziedziniec"]: n.queue_free()
		for i in range(4):
			var no = f*100+i+1
			var door = preload("res://door.tscn").instantiate()
			door.name="DoorSala_%d"%no
			door.position=Vector2(-560+i*360,-48)
			door.set("target_scene","res://classroom.tscn")
			door.set("target_room_id",StringName("classroom_%03d"%no))
			door.set("target_spawn_point",NodePath("RoomSpawn"))
			door.set("door_name","Sala %d"%no)
			door.set("interaction_text","E - Sala %d"%no)
			get_parent().add_child(door)
		_add_people(f)
	var sign=Label.new()
	sign.text="PARTER - SALE 001-004" if f==0 else "PIĘTRO %d - SALE %d01-%d04"%[f,f,f]
	sign.position=Vector2(-32,-360)
	sign.add_theme_font_size_override("font_size",24)
	get_parent().add_child(sign)
	if f<2: _stair("UP",Vector2(80,-64),"res://school_floor%d.tscn"%(f+1))
	if f>0: _stair("DOWN",Vector2(160,-64),"res://school.tscn" if f==1 else "res://school_floor1.tscn")
	var spawn=Marker2D.new()
	spawn.name="StairArrival"; spawn.position=Vector2(272,-64); get_parent().add_child(spawn)
func _stair(caption,at,target):
	var stair=Node2D.new(); stair.set_script(STAIR_SCRIPT); stair.position=at
	stair.set("caption",caption); stair.set("target_scene",target); stair.set("target_spawn_path",NodePath("StairArrival"))
	get_parent().add_child(stair)
func _add_people(f):
	var student=preload("res://npc.tscn").instantiate()
	student.name="FloorStudent"; student.position=Vector2(480,-210); student.set("npc_name","Uczeń piętra %d"%f)
	student.set("dialogue",[{"speaker":"Uczeń","text":"Na piętrze %d każda sala ma swoją tajemnicę. Sprawdź numer na drzwiach."%f}])
	student.set("return_dialogue",[{"speaker":"Uczeń","text":"Ja juz mam notatki. Teraz twoja kolej."}])
	student.set("dialogue_id",StringName("f%d_student"%f)); get_parent().add_child(student)
	var note=preload("res://note_pickup.tscn").instantiate()
	note.name="FloorNote"; note.position=Vector2(220,-320); note.set("item_id",StringName("f%d_note"%f)); get_parent().add_child(note)
	var quest_npc=preload("res://npc.tscn").instantiate()
	quest_npc.position=Vector2(-560,-236)
	if f==1:
		quest_npc.name="Bibliotekarka"; quest_npc.set("npc_name","Bibliotekarka")
		quest_npc.set("dialogue",[{"speaker":"Bibliotekarka","text":"Na starym planie ktos dopisal, ze dzwonek zamilkl po próbie w pracowni. Raport znajdziesz piętro wyżej."}])
		quest_npc.set("return_dialogue",[{"speaker":"Bibliotekarka","text":"Archiwum niczego nie gubi. Czasem tylko chowa sie miedzy stronami."}])
		quest_npc.set("dialogue_id",&"floor1_librarian")
	else:
		quest_npc.name="Laborant"; quest_npc.set("npc_name","Laborant")
		quest_npc.set("dialogue",[{"speaker":"Laborant","text":"Znalazłem raport z proby dzwonka. Kartka leży przy stole. Po naprawie powinien znów zadzwonić."}])
		quest_npc.set("return_dialogue",[{"speaker":"Laborant","text":"Doskonale. Eksperyment zakończony sukcesem."}])
		quest_npc.set("dialogue_id",&"floor2_lab_worker")
	get_parent().add_child(quest_npc)

