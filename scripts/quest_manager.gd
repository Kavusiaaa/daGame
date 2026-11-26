extends CanvasLayer
signal quest_updated
const SAVE_PATH="user://quests.cfg"
var _definitions={
	"silent_bell":{"title":"Dzwonek, który zamilkł","steps":[
		{"type":"item","id":"plan_lekcji","text":"Znajdź aktualny plan lekcji."},
		{"type":"dialogue","id":"secretary_intro","text":"Pokaż plan sekretarce."},
		{"type":"dialogue","id":"floor1_librarian","text":"Zapytaj bibliotekarkę o dopisek w archiwum."},
		{"type":"item","id":"f2_note","text":"Znajdź raport w pracowni na drugim pietrze."}],"achievement":"silent_bell_resolved"},
	"exam_cram":{"title":"Ostatnia powtorka","steps":[
		{"type":"item","id":"math_cheatsheet","text":"Znajdź ściągę z matematyki."},
		{"type":"item","id":"tajna_notatka","text":"Odnajdź tajna notatke."}],"achievement":"exam_cram"}
}
var _states={}
var _panel:PanelContainer
var _text:Label
var _toggle:Button
var _expanded=false
func _ready():
	layer=70
	process_mode=Node.PROCESS_MODE_ALWAYS
	_load_state()
	InventoryManager.item_added.connect(_on_item_added)
	_build_ui()
	_refresh()
func on_dialogue_completed(dialogue_id:StringName):
	var id=str(dialogue_id)
	if id=="janitor_intro": _start("silent_bell")
	elif id=="maturzysta_intro": _start("exam_cram")
	for qid in _definitions:
		var state=_states.get(qid,{})
		if state.is_empty() or state.get("completed",false): continue
		var steps=_definitions[qid].steps
		var index=int(state.get("step",0))
		if index<steps.size() and steps[index].type=="dialogue" and steps[index].id==id:
			_advance(qid)
func _on_item_added(item_id:StringName,_amount:int):
	for qid in _definitions:
		var state=_states.get(qid,{})
		if state.is_empty() or state.get("completed",false): continue
		var steps=_definitions[qid].steps
		var index=int(state.get("step",0))
		if index<steps.size() and steps[index].type=="item" and steps[index].id==str(item_id):
			_advance(qid)
func _start(qid:String):
	if _states.get(qid,{}).get("completed",false): return
	if not _states.has(qid): _states[qid]={"step":0,"completed":false}
	_skip_owned(qid)
	_save_state()
	_refresh()
func _skip_owned(qid:String):
	var steps=_definitions[qid].steps
	var state=_states[qid]
	while int(state.step)<steps.size():
		var step=steps[int(state.step)]
		if step.type!="item" or not InventoryManager.has_item(StringName(step.id)): break
		state.step=int(state.step)+1
	if int(state.step)>=steps.size(): _finish(qid)
func _advance(qid:String):
	_states[qid].step=int(_states[qid].step)+1
	_skip_owned(qid)
	_save_state()
	_refresh()
func _finish(qid:String):
	if _states[qid].get("completed",false): return
	_states[qid].completed=true
	AchievementManager.unlock_achievement(str(_definitions[qid].achievement))
func _build_ui():
	_toggle=Button.new()
	_toggle.text="Q - ZADANIA"
	_toggle.position=Vector2(18,74)
	_toggle.custom_minimum_size=Vector2(140,34)
	_toggle.pressed.connect(_toggle_details)
	add_child(_toggle)
	_panel=PanelContainer.new()
	_panel.position=Vector2(18,112)
	_panel.custom_minimum_size=Vector2(360,76)
	var style=StyleBoxFlat.new()
	style.bg_color=Color("#191a20")
	style.border_color=Color("#d4a968")
	style.set_border_width_all(2)
	style.set_corner_radius_all(0)
	_panel.add_theme_stylebox_override("panel",style)
	add_child(_panel)
	_text=Label.new()
	_text.position=Vector2(12,8)
	_text.size=Vector2(336,60)
	_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_font_size_override("font_size",15)
	_text.add_theme_color_override("font_color",Color("#f2e5c4"))
	_panel.add_child(_text)
	_panel.visible=false
	_toggle.visible=false
func _toggle_details():
	_expanded=not _expanded
	_refresh()
func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_Q and _toggle.visible:
		_toggle_details()
		get_viewport().set_input_as_handled()
func _refresh():
	if not is_instance_valid(_text): return
	var active=[]
	for qid in _definitions:
		var state=_states.get(qid,{})
		if not state.is_empty() and not state.get("completed",false): active.append(qid)
	_toggle.visible=not _states.is_empty()
	_panel.visible=not active.is_empty()
	if active.is_empty(): return
	var lines=[]
	for qid in active:
		var definition=_definitions[qid]
		var index=int(_states[qid].step)
		var step=definition.steps[index] if index<definition.steps.size() else {}
		if _expanded:
			lines.append(definition.title)
			lines.append("- "+str(step.get("text","Gotowe.")))
		else:
			lines.append(definition.title+"\\n"+str(step.get("text","Gotowe.")))
	_text.text="\\n".join(lines)
	_panel.custom_minimum_size.y=84 if not _expanded else min(220,60+active.size()*52)
	_text.size.y=_panel.custom_minimum_size.y-16
func _save_state():
	var cfg=ConfigFile.new()
	for qid in _states: cfg.set_value("quests",qid,_states[qid])
	cfg.save(SAVE_PATH)
func _load_state():
	var cfg=ConfigFile.new()
	if cfg.load(SAVE_PATH)!=OK: return
	for qid in _definitions:
		var state=cfg.get_value("quests",qid,{})
		if not state.is_empty(): _states[qid]=state
