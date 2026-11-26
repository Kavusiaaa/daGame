extends Node2D

const NPC_SCENE: PackedScene = preload("res://npc.tscn")
const NOTE_SCENE: PackedScene = preload("res://note_pickup.tscn")

func _ready() -> void:
	if not TutorialState.has_shown_tutorial:
		var tutorial := preload("res://scripts/tutorial_ui.gd").new()
		add_child(tutorial)
		TutorialState.has_shown_tutorial = true
	_add_hallway_npcs()
	_add_note("math_cheatsheet", Vector2(-82, -126))
	_add_note("plan_lekcji", Vector2(-2010, 2390))
	_add_note("tajna_notatka", Vector2(350, -640))
	_install_floor_extension()

func _add_hallway_npcs() -> void:
	_add_npc("Woźny", Vector2(-65, -210), [
		{"speaker": "Woźny", "text": "Dzwonek zamilkł po dziwnej próbie. Ostatni plan lekcji powinien wyjaśnić, kto był wtedy w szkole."},
		{"speaker": "Gracz", "text": "A gdzie mogę znaleźć coś ciekawego?"},
		{"speaker": "Woźny", "text": "Znajdź plan lekcji i porozmawiaj z sekretarką. Na marginesie może być wskazówka o tej próbie."}],
		[{"speaker": "Woźny", "text": "Tylko nie biegaj po świeżo umytej podłodze. No dobrze, i tak pobiegniesz."}], &"janitor_intro")
	_add_npc("Kolega z klasy", Vector2(-270, -60), [
		{"speaker": "Kolega z klasy", "text": "Słyszałeś? Podobno plan lekcji znowu się zmienił."},
		{"speaker": "Gracz", "text": "Podobno?"},
		{"speaker": "Kolega z klasy", "text": "Czyli na pewno. Sprawdź korytarz przy sali 2, zanim ktoś zmieni zmianę."}],
		[{"speaker": "Kolega z klasy", "text": "Jeśli znajdziesz plan, daj znać. Mój zeszyt twierdzi, że dziś sobota."}], &"classmate_intro")
	_add_npc("Przewodniczący Samorządu", Vector2(-1770, 2390), [
		{"speaker": "Przewodniczący Samorządu", "text": "Samorząd ogłasza: automat z przekąskami nadal przyjmuje tylko obietnice."},
		{"speaker": "Gracz", "text": "A jakieś praktyczne wskazówki?"},
		{"speaker": "Przewodniczący Samorządu", "text": "Notatki są porozrzucane po szkole. Dziedziniec też warto sprawdzić."}],
		[{"speaker": "Przewodniczący Samorządu", "text": "Następne zebranie samorządu odbędzie się po zebraniu samorządu."}], &"student_council_intro")
	_add_npc("Sekretarka", Vector2(-2050, 2540), [
		{"speaker": "Sekretarka", "text": "Ten plan ma dopisek o archiwum na pierwszym piętrze. Bibliotekarka zna historię starego dzwonka."},
		{"speaker": "Gracz", "text": "Gdzie znajdę nową wersję?"},
		{"speaker": "Sekretarka", "text": "Sprawdź przy wejściu do korytarza. Przyczepiłam kopię, zanim ktoś znów ją zmieni."}],
		[{"speaker": "Sekretarka", "text": "Proszę nie gubić planu. Mamy już tylko siedem kopii."}], &"secretary_intro")
	_add_npc("Zestresowany Maturzysta", Vector2(375, -730), [
		{"speaker": "Zestresowany Maturzysta", "text": "Powtórzyłem wszystko. Chyba. Czy ktoś widział moje notatki?"},
		{"speaker": "Gracz", "text": "Jakieś konkretne?"},
		{"speaker": "Zestresowany Maturzysta", "text": "Matematyka! Zgubiłem ściągę i tajną notatkę. Bez nich ta kartkówka zadzwoni mi w głowie."}],
		[{"speaker": "Zestresowany Maturzysta", "text": "Oddycham. To chyba też było w wymaganiach."}], &"maturzysta_intro")

func _add_npc(npc_name: String, at: Vector2, first: Array[Dictionary], again: Array[Dictionary], id: StringName) -> void:
	var npc := NPC_SCENE.instantiate()
	npc.name = npc_name
	npc.position = at
	npc.set("npc_name", npc_name)
	npc.set("dialogue", first)
	npc.set("return_dialogue", again)
	npc.set("dialogue_id", id)
	add_child(npc)

func _add_note(id: StringName, at: Vector2) -> void:
	var note := NOTE_SCENE.instantiate()
	note.name = "Note_%s" % id
	note.position = at
	note.set("item_id", id)
	add_child(note)


func _install_floor_extension() -> void:
	var extension := Node.new()
	extension.set_script(preload("res://scripts/school_floor_extension.gd"))
	extension.name = "FloorExtension"
	add_child(extension)
