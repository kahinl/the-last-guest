extends Node
## Code Yellow saha sozlesmeleri.
##
##  Sozlesme durum makinesi burada; terminal (Scripts/cy_terminal.gd) yalnizca
##  accept/file/buy/end_of_day cagirir. Dunya nesneleri (inspect_item.gd,
##  camcorder, veri noktasi) progress() ile ilerleme bildirir.
##
##  Durumlar: locked -> available -> active -> ready -> filed
##  "ready" = hedef doldu, terminalde teslim edilmeyi bekliyor.
##
##  Fotograf ve kayit girdileri de burada: oyuncu sahnesine dokunmadan
##  (player.tscn degismeden) kamera isinini kendimiz atiyoruz.

signal changed
signal contract_filed(id: String)
signal eod_filed

const ORANGE := Color(1.0, 0.55, 0.11, 1.0)

##  target: birim cinsinden hedef (data 100 birim = 10 x 10)
const CONTRACTS := [
	{"id": "cam", "target": 3, "reward": 500,
		"title": "cy_contract_cam", "done": "cy_done_cam", "short": "cy_ui_cam"},
	{"id": "photo_entity", "target": 1, "reward": 750,
		"title": "cy_contract_photo_entity", "done": "cy_done_photo_entity", "short": "cy_ui_photo"},
	{"id": "photo_objects", "target": 3, "reward": 500,
		"title": "cy_contract_photo_objects", "done": "cy_done_photo_objects", "short": "cy_ui_objects"},
	{"id": "data", "target": 100, "reward": 500,
		"title": "cy_contract_data", "done": "cy_done_data", "short": "cy_ui_data"},
	{"id": "record", "target": 1, "reward": 1000,
		"title": "cy_contract_record", "done": "cy_done_record", "short": "cy_ui_record"},
	{"id": "employee", "target": 1, "reward": 500,
		"title": "cy_contract_employee", "done": "cy_done_employee", "short": "cy_ui_recovery"},
]

##  Bir sozlesme ancak bagimliliklari TESLIM EDILDIYSE acilir.
const DEPENDS := {
	"cam": [],
	"data": [],
	"photo_entity": ["cam"],
	"photo_objects": ["cam"],
	"record": ["photo_entity"],
	"employee": ["photo_objects"],
}

const EQUIPMENT := {
	"lens": {"price": 600, "key": "cy_eq_lens"},
	"battery": {"price": 500, "key": "cy_eq_battery"},
	"rdf": {"price": 800, "key": "cy_eq_rdf"},
}

const PHOTO_RANGE := 35.0
const ENTITY_RANGE := 9.0
const ENTITY_ANGLE := 35.0
const RECORD_RANGE := 9.0
const RECORD_ANGLE := 35.0

var _saying := false
var _rec_time := 0.0
var _rec_target: Node3D = null
var _rec_announced := false
var _view_recording := false

var _hud_layer: CanvasLayer
var _hud_panel: PanelContainer
var _hud_funds: Label
var _hud_rows: Array[Label] = []
var _hud_scene: Node = null
var _hud_dirty := true
var _toast: Label
var _toast_tween: Tween
var _rec_label: Label
var _shutter: AudioStreamPlayer


func _ready() -> void:
	_init_state()
	_refresh_unlocks(false)
	_build_hud()
	changed.connect(_mark_dirty)
	process_mode = Node.PROCESS_MODE_ALWAYS


func _init_state() -> void:
	if GameState.cy_task_state.is_empty():
		for c in CONTRACTS:
			GameState.cy_task_state[c["id"]] = "locked"
	for c in CONTRACTS:
		var id: String = c["id"]
		if not GameState.cy_task_state.has(id):
			GameState.cy_task_state[id] = "locked"
		if not GameState.cy_task_progress.has(id):
			GameState.cy_task_progress[id] = 0
	if GameState.cy_task_progress.get("data", 0) < int(GameState.cy_data):
		GameState.cy_task_progress["data"] = int(GameState.cy_data)


# ============================================================
#  SOZLESME SORGULARI
# ============================================================
func contract(id: String) -> Dictionary:
	for c in CONTRACTS:
		if c["id"] == id:
			return c
	return {}


func state(id: String) -> String:
	return String(GameState.cy_task_state.get(id, "locked"))


func task_active(id: String) -> bool:
	return state(id) == "active"


func task_ready(id: String) -> bool:
	return state(id) == "ready"


func progress_value(id: String) -> int:
	return int(GameState.cy_task_progress.get(id, 0))


func target_value(id: String) -> int:
	return int(contract(id).get("target", 1))


func is_filed(id: String) -> bool:
	return state(id) == "filed"


func all_filed() -> bool:
	for c in CONTRACTS:
		if not is_filed(c["id"]):
			return false
	return true


func short_name(id: String) -> String:
	return _t(String(contract(id).get("short", "cy_ui_contracts")))


func title(id: String) -> String:
	return _t(String(contract(id).get("title", "")))


func done_key(id: String) -> String:
	return String(contract(id).get("done", ""))


func is_operator() -> bool:
	for c in CONTRACTS:
		var s := state(c["id"])
		if s == "active" or s == "ready" or s == "filed":
			return true
	return false


func _deps_met(id: String) -> bool:
	for d in DEPENDS.get(id, []):
		if not is_filed(String(d)):
			return false
	return true


func _refresh_unlocks(announce := true) -> void:
	var opened := false
	for c in CONTRACTS:
		var id: String = c["id"]
		if state(id) == "locked" and _deps_met(id):
			GameState.cy_task_state[id] = "available"
			opened = true
	if opened and announce:
		changed.emit()


# ============================================================
#  DURUM DEGISTIRME (terminal cagirir)
# ============================================================
func accept(id: String) -> bool:
	if state(id) != "available":
		return false
	GameState.cy_task_state[id] = "active"
	GameState.cy_task_progress[id] = 0
	changed.emit()
	return true


func progress(id: String, amount: int = 1, unique: String = "") -> bool:
	if state(id) != "active":
		return false
	if id == "photo_objects":
		if unique == "" or GameState.cy_photo_ids.has(unique):
			return false
		GameState.cy_photo_ids.append(unique)
	if id == "data":
		var gain := amount
		if has_equipment("rdf"):
			gain = int(round(float(amount) * 1.5))
		GameState.cy_data += gain
		GameState.cy_task_progress[id] = int(GameState.cy_data)
	else:
		GameState.cy_task_progress[id] = progress_value(id) + amount
	if id == "cam":
		GameState.cy_cameras = progress_value(id)
	if progress_value(id) >= target_value(id):
		GameState.cy_task_progress[id] = target_value(id)
		GameState.cy_task_state[id] = "ready"
		toast("%s · %s" % [_t("cy_ui_ready"), short_name(id)])
	changed.emit()
	return true


##  Teslim edilen sozlesmenin odulunu verir; {reward, done, title} dondurur.
func file(id: String) -> Dictionary:
	if state(id) != "ready":
		return {}
	var c := contract(id)
	GameState.cy_task_state[id] = "filed"
	GameState.cy_funding += int(c.get("reward", 0))
	_refresh_unlocks(false)
	changed.emit()
	contract_filed.emit(id)
	return {"reward": int(c.get("reward", 0)), "done": String(c.get("done", "")),
		"title": title(id)}


##  Altisi da teslim edildiyse EOD raporu icin metin anahtarlarini dondurur.
func end_of_day() -> Array:
	if GameState.cy_eod_done or not all_filed():
		return []
	GameState.cy_eod_done = true
	eod_filed.emit()
	changed.emit()
	return ["cy_eod_1", "cy_eod_2", "cy_eod_3", "cy_eod_4"]


# ============================================================
#  EKIPMAN
# ============================================================
func has_equipment(id: String) -> bool:
	return bool(GameState.cy_equipment.get(id, false))


func equipment_price(id: String) -> int:
	var e: Dictionary = EQUIPMENT.get(id, {})
	return int(e.get("price", 0))


func equipment_text(id: String) -> String:
	var e: Dictionary = EQUIPMENT.get(id, {})
	return _t(String(e.get("key", "")))


##  "bought" / "owned" / "low" dondurur.
func buy(id: String) -> String:
	if has_equipment(id):
		return "owned"
	var price := equipment_price(id)
	if GameState.cy_funding < price:
		return "low"
	GameState.cy_funding -= price
	GameState.cy_equipment[id] = true
	changed.emit()
	return "bought"


func add_funding(n: int) -> void:
	GameState.cy_funding = maxi(0, int(GameState.cy_funding) + n)
	changed.emit()


func record_seconds() -> float:
	return 6.0 if has_equipment("battery") else 10.0


# ============================================================
#  FOTOGRAF / KAYIT GIRDISI
# ============================================================
func _process(delta: float) -> void:
	if get_tree().paused:
		return
	var cs := get_tree().current_scene
	if cs != _hud_scene:
		_hud_scene = cs
		_hud_dirty = true
	if _hud_dirty:
		_update_hud()

	if not in_backrooms() or GameState.interaction_locked:
		if _rec_label and _rec_label.visible:
			_rec_label.visible = false
		return

	if Input.is_action_just_pressed("cy_photo"):
		_take_photo()
	_update_record(delta)


func in_backrooms() -> bool:
	var cs := get_tree().current_scene
	return cs != null and cs.scene_file_path.contains("Backrooms")


func _player() -> Node3D:
	var cs := get_tree().current_scene
	if cs == null:
		return null
	return cs.find_child("Player", true, false) as Node3D


func _camera() -> Camera3D:
	var p := _player()
	if p:
		return p.get_node_or_null("Head/Camera3D") as Camera3D
	return null


func _frozen() -> bool:
	var p := _player()
	return p != null and bool(p.get("frozen"))


func _hazmat_view() -> Node:
	var p := _player()
	return p.get_node_or_null("Head/Camera3D/HazmatView") if p else null


func _set_view_recording(on: bool) -> void:
	if _view_recording == on:
		return
	_view_recording = on
	var v := _hazmat_view()
	if v and v.has_method("set_recording"):
		v.set_recording(on)


func _take_photo() -> void:
	if _frozen():
		return
	var cam := _camera()
	if cam == null:
		return
	var v := _hazmat_view()
	if v and v.has_method("play_photo"):
		v.play_photo()
	GameState.cy_photos_taken += 1
	_play_shutter()

	var hit := _raycast_subject(cam)
	var obj: Node = null
	if not hit.is_empty():
		var col = hit.get("collider")
		if col is Node and (col as Node).is_in_group("photo_subject"):
			obj = col

	#  Once carpismali nesne: hedefe nisan aldiysan odur. Varliklarin govdesi
	#  carpismasiz oldugu icin ancak nesne yoksa yakinlik/acidan bulunur.
	if obj != null:
		var sid := String(obj.get_meta("subject_id", obj.name))
		var duplicate := GameState.cy_photo_ids.has(sid)
		_award_photo("object", cam.global_position.distance_to(obj.global_position), duplicate)
		if task_active("photo_objects"):
			progress("photo_objects", 1, sid)
			_say("cy_photo_object")
		elif task_ready("photo_objects") or is_filed("photo_objects"):
			_say("cy_photo_object")
		else:
			_say(_no_order_key())
		return

	var entity := _find_entity(cam, ENTITY_RANGE, ENTITY_ANGLE)
	if entity != null:
		_award_photo("entity", cam.global_position.distance_to(entity.global_position), false)
		if task_active("photo_entity"):
			progress("photo_entity", 1)
			_say("cy_photo_entity")
		elif task_ready("photo_entity") or is_filed("photo_entity"):
			_say("cy_photo_entity")
		else:
			_say(_no_order_key())
		return

	_say("cy_photo_none")


func _no_order_key() -> String:
	#  Aktif bir gorev varsa "bu is icin emir yok"; hicbiri yoksa "sozlesme imzala".
	for c in CONTRACTS:
		if state(c["id"]) == "active":
			return "cy_no_order"
	return "cy_need_contract"


func _raycast_subject(cam: Camera3D) -> Dictionary:
	var p := _player()
	var from := cam.global_position
	var fwd := -cam.global_transform.basis.z
	var exclude: Array[RID] = []
	if p:
		exclude.append(p.get_rid())
	var q := PhysicsRayQueryParameters3D.create(from, from + fwd * PHOTO_RANGE, 1, exclude)
	return cam.get_world_3d().direct_space_state.intersect_ray(q)


##  Varliklarin govdesi carpismasiz; gruptan en yakin/merkezdekini sec.
func _find_entity(cam: Camera3D, max_dist: float, max_angle_deg: float) -> Node3D:
	var fwd := -cam.global_transform.basis.z
	var best: Node3D = null
	var best_score := INF
	for n in get_tree().get_nodes_in_group("photo_subject"):
		if String(n.get_meta("subject_kind", "")) != "entity":
			continue
		if not (n is Node3D) or not (n as Node3D).is_visible_in_tree():
			continue
		var target: Vector3 = (n as Node3D).global_position + Vector3(0, 1.0, 0)
		var to := target - cam.global_position
		var dist := to.length()
		if dist > max_dist or dist < 0.05:
			continue
		var ang := rad_to_deg(fwd.angle_to(to.normalized()))
		if ang > max_angle_deg:
			continue
		var score := dist + ang * 0.15
		if score < best_score:
			best_score = score
			best = n as Node3D
	return best


func _award_photo(kind: String, dist: float, duplicate: bool) -> void:
	var value := photo_value(kind, dist, duplicate)
	if value > 0:
		GameState.cy_funding += value
		toast("%s +$%d" % [_t("cy_ui_photo"), value])
		changed.emit()


func photo_value(kind: String, dist: float, duplicate: bool) -> int:
	var base := 80.0 if kind == "entity" else 40.0
	var clarity := clampf(1.0 - dist / 14.0, 0.3, 1.0)
	var v := base * clarity
	if has_equipment("lens"):
		v *= 1.25
	if duplicate:
		v *= 0.25
	return maxi(5, int(round(v)))


func _update_record(delta: float) -> void:
	var held := Input.is_action_pressed("cy_record")
	var first := Input.is_action_just_pressed("cy_record")
	if not held:
		_reset_record()
		return

	if not task_active("record"):
		if first:
			_say(_no_order_key())
		_reset_record()
		return

	var cam := _camera()
	if cam == null or _frozen():
		_reset_record()
		return

	var target := _find_entity(cam, RECORD_RANGE, RECORD_ANGLE)
	if target == null:
		if first or not _rec_announced:
			_rec_announced = true
			_say("cy_photo_none")
		_rec_time = 0.0
		_show_rec(0.0)
		return

	_rec_target = target
	_set_view_recording(true)
	_rec_time += delta
	var total := record_seconds()
	_show_rec(minf(_rec_time, total))
	if _rec_time >= total:
		progress("record", 1)
		_say("cy_record_done")
		_reset_record()


func _reset_record() -> void:
	_set_view_recording(false)
	_rec_time = 0.0
	_rec_target = null
	_rec_announced = false
	if _rec_label:
		_rec_label.visible = false


func _show_rec(t: float) -> void:
	if _rec_label == null:
		return
	_rec_label.visible = true
	_rec_label.text = "● %s  %.1f / %.1f s" % [_t("cy_ui_record"), t, record_seconds()]


func _play_shutter() -> void:
	if _shutter == null:
		_shutter = AudioStreamPlayer.new()
		_shutter.stream = load("res://assets/backrooms/audio/CY_CameraTakePicture.ogg.res")
		_shutter.volume_db = -6.0
		add_child(_shutter)
	if _shutter and _shutter.stream:
		_shutter.play()


func _say(key: String) -> void:
	if key == "" or _saying:
		return
	var cs := get_tree().current_scene
	var label: Label = null
	if cs:
		label = cs.get_node_or_null("extraSpeech/line") as Label
	if label == null:
		toast(_t(key))
		return
	_saying = true
	await Speech.say(label, key)
	_saying = false


# ============================================================
#  HUD
# ============================================================
func _build_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "CYObjectives"
	_hud_layer.layer = 5
	add_child(_hud_layer)

	_hud_panel = PanelContainer.new()
	_hud_panel.name = "Tracker"
	_hud_panel.anchor_left = 1.0
	_hud_panel.anchor_right = 1.0
	_hud_panel.anchor_top = 0.0
	_hud_panel.anchor_bottom = 0.0
	_hud_panel.offset_left = -352.0
	_hud_panel.offset_right = -16.0
	_hud_panel.offset_top = 16.0
	_hud_panel.offset_bottom = 214.0
	_hud_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.03, 0.02, 0.82)
	sb.border_color = ORANGE
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.corner_radius_top_left = 3
	sb.corner_radius_top_right = 3
	sb.corner_radius_bottom_left = 3
	sb.corner_radius_bottom_right = 3
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	_hud_panel.add_theme_stylebox_override("panel", sb)
	_hud_layer.add_child(_hud_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	_hud_panel.add_child(vb)

	var head := Label.new()
	head.text = "CODE YELLOW"
	head.add_theme_color_override("font_color", ORANGE)
	head.add_theme_font_size_override("font_size", 17)
	vb.add_child(head)

	_hud_funds = Label.new()
	_hud_funds.add_theme_font_size_override("font_size", 14)
	vb.add_child(_hud_funds)

	for i in range(CONTRACTS.size()):
		var row := Label.new()
		row.add_theme_font_size_override("font_size", 14)
		row.add_theme_color_override("font_color", Color(0.92, 0.9, 0.82, 1))
		vb.add_child(row)
		_hud_rows.append(row)

	# REC gostergesi: ust orta
	var rec_layer := CanvasLayer.new()
	rec_layer.name = "CYRecorder"
	rec_layer.layer = 6
	add_child(rec_layer)
	_rec_label = Label.new()
	_rec_label.visible = false
	_rec_label.anchor_left = 0.5
	_rec_label.anchor_right = 0.5
	_rec_label.offset_left = -180.0
	_rec_label.offset_right = 180.0
	_rec_label.offset_top = 34.0
	_rec_label.offset_bottom = 64.0
	_rec_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rec_label.add_theme_color_override("font_color", Color(1, 0.25, 0.2, 1))
	_rec_label.add_theme_font_size_override("font_size", 18)
	rec_layer.add_child(_rec_label)

	# Kisa bildirim (fotograf degeri, "hazir" vb.)
	var toast_layer := CanvasLayer.new()
	toast_layer.name = "CYToast"
	toast_layer.layer = 6
	add_child(toast_layer)
	_toast = Label.new()
	_toast.anchor_left = 0.5
	_toast.anchor_right = 0.5
	_toast.offset_left = -420.0
	_toast.offset_right = 420.0
	_toast.offset_top = 706.0
	_toast.offset_bottom = 740.0
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_theme_color_override("font_color", ORANGE)
	_toast.add_theme_font_size_override("font_size", 17)
	_toast.modulate.a = 0.0
	toast_layer.add_child(_toast)


func _mark_dirty() -> void:
	_hud_dirty = true


func _update_hud() -> void:
	_hud_dirty = false
	var show := in_backrooms() and not GameState.interaction_locked
	var rows := 0
	for c in CONTRACTS:
		var id: String = c["id"]
		var s := state(id)
		var row := _hud_rows[rows]
		if s == "active" or s == "ready":
			var tag := _t("cy_ui_ready") if s == "ready" else _t("cy_ui_active")
			row.text = "%s  %d/%d  ·  %s" % [short_name(id), progress_value(id),
				target_value(id), tag]
			row.visible = true
			rows += 1
		else:
			row.visible = false
	for i in range(rows, _hud_rows.size()):
		_hud_rows[i].visible = false
	if rows == 0:
		show = false
	_hud_panel.visible = show
	if show:
		_hud_funds.text = "%s  $%d" % [_t("cy_ui_funds"), int(GameState.cy_funding)]


func toast(text: String) -> void:
	if _toast == null or text == "":
		return
	_toast.text = text
	_toast.modulate.a = 1.0
	if _toast_tween and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.8)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.5)


func _t(key: String) -> String:
	if key == "":
		return ""
	var s := String(TranslationServer.translate(key))
	return s if not s.is_empty() else key
