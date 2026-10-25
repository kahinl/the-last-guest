extends StaticBody3D
## Code Yellow saha terminali (Hub'daki kontrol masasinin ustunde).
##
##  Arayuz tamamen kodla kuruluyor: sahneler uretici (tools/gen_levels.py) ile
##  yazildigi icin .tscn icine UI gomulemez. Terminal mantigi Objectives
##  autoload'unda; burasi yalnizca sunum + tus girdisi.
##
##  W/S sec · A/D sekme · E onayla · Q kapat

const ORANGE := Color(1.0, 0.55, 0.11, 1.0)
const DIM := Color(0.78, 0.74, 0.62, 1.0)
const GREEN := Color(0.55, 0.9, 0.55, 1.0)
const RED := Color(1.0, 0.38, 0.28, 1.0)

const TAB_KEYS := ["cy_ui_contracts", "cy_ui_equipment", "cy_ui_eod", "cy_ui_exit"]

var _open := false
var _tab := 0
var _sel := 0
var _msg := ""
var _msg_color := DIM
var _eod_lines: Array = []

var _layer: CanvasLayer
var _panel: PanelContainer
var _role: Label
var _funds: Label
var _tab_labels: Array[Label] = []
var _list_box: VBoxContainer
var _detail_title: Label
var _detail_body: Label
var _detail_state: Label
var _msg_label: Label
var _prompt: Sprite2D
var _hum: AudioStreamPlayer
var _sfx: AudioStreamPlayer


func _ready() -> void:
	_ensure_prompt()
	_build_ui()
	_layer.visible = false


func interact() -> void:
	if _open or GameState.interaction_locked:
		return
	_open_ui()


func show_prompt() -> void:
	if not _open and _prompt:
		_prompt.visible = true


func hide_prompt() -> void:
	if _prompt:
		_prompt.visible = false


# ============================================================
#  AC / KAPAT
# ============================================================
func _open_ui() -> void:
	_open = true
	hide_prompt()
	GameState.interaction_locked = true
	var p := get_tree().current_scene.find_child("Player", true, false)
	if p and p.has_method("freeze"):
		p.freeze()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_layer.visible = true
	_tab = 0
	_sel = 0
	_play_sfx("CY_TerminalTurnOn.ogg.res")
	_start_hum()
	_animate_panel()

	if not GameState.cy_intro_seen:
		GameState.cy_intro_seen = true
		GameState.set_flag("cy_intro_seen", true)
		_msg = "%s\n\n%s\n\n%s" % [_t("cy_intro_1"), _t("cy_intro_2"), _t("cy_intro_3")]
		_msg_color = ORANGE
	else:
		_msg = _t("cy_ui_hint")
		_msg_color = DIM
	_eod_lines = []
	_refresh()


func _close() -> void:
	if not _open:
		return
	_open = false
	_layer.visible = false
	if _panel:
		_panel.modulate.a = 1.0
		_panel.scale = Vector2.ONE
	GameState.interaction_locked = false
	var p := get_tree().current_scene.find_child("Player", true, false)
	if p and p.has_method("unfreeze"):
		p.unfreeze()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	_stop_hum()


func _animate_panel() -> void:
	await get_tree().process_frame
	if not _open or _panel == null:
		return
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2(0.94, 0.94)
	_panel.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_panel, "scale", Vector2.ONE, 0.16) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_panel, "modulate:a", 0.8, 0.06)
	tw.tween_property(_panel, "modulate:a", 0.45, 0.05)
	tw.tween_property(_panel, "modulate:a", 1.0, 0.10)


func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_W, KEY_UP:
			_move_sel(-1)
		KEY_S, KEY_DOWN:
			_move_sel(1)
		KEY_A, KEY_LEFT:
			_change_tab(-1)
		KEY_D, KEY_RIGHT:
			_change_tab(1)
		KEY_E, KEY_ENTER, KEY_KP_ENTER:
			_confirm()
		KEY_Q, KEY_ESCAPE:
			_close()
		_:
			return
	get_viewport().set_input_as_handled()


func _move_sel(d: int) -> void:
	var n := _item_count()
	if n <= 0:
		return
	_sel = posmod(_sel + d, n)
	_play_sfx("CY_ButtonClick.ogg.res")
	_refresh()


func _change_tab(d: int) -> void:
	_tab = posmod(_tab + d, TAB_KEYS.size())
	_sel = 0
	_play_sfx("CY_ButtonClick.ogg.res")
	_refresh()


func _item_count() -> int:
	match _tab:
		0:
			return Objectives.CONTRACTS.size()
		1:
			return Objectives.EQUIPMENT.size()
		_:
			return 1


# ============================================================
#  ONAY
# ============================================================
func _confirm() -> void:
	match _tab:
		0:
			_confirm_contract()
		1:
			_confirm_equipment()
		2:
			_confirm_eod()
		3:
			_close()
			return
	_refresh()


func _confirm_contract() -> void:
	var c: Dictionary = Objectives.CONTRACTS[_sel]
	var id: String = c["id"]
	var s := Objectives.state(id)
	match s:
		"available":
			if Objectives.accept(id):
				_play_sfx("CY_TerminalTurnOn.ogg.res")
				_msg = "%s\n\n%s" % [_t("cy_ui_accept") + ": " + Objectives.title(id),
					_t("cy_ui_hint")]
				_msg_color = ORANGE
		"ready":
			var r := Objectives.file(id)
			if not r.is_empty():
				_play_sfx("CY_PurchaseLoading.ogg.res")
				_msg = "%s\n\n+ $%d" % [_t(String(r["done"])), int(r["reward"])]
				_msg_color = GREEN
				_eod_lines = []
		"active":
			_msg = "%s · %d/%d" % [_t("cy_ui_active"), Objectives.progress_value(id),
				Objectives.target_value(id)]
			_msg_color = DIM
		"filed":
			_msg = _t(String(c["done"]))
			_msg_color = GREEN
		_:
			_play_sfx("CY_ButtonError.ogg.res")
			_msg = _t("cy_ui_locked")
			_msg_color = RED


func _confirm_equipment() -> void:
	var ids := Objectives.EQUIPMENT.keys()
	if _sel < 0 or _sel >= ids.size():
		return
	var id: String = ids[_sel]
	var r := Objectives.buy(id)
	match r:
		"bought":
			_play_sfx("CY_PurchaseLoading.ogg.res")
			_msg = _t("cy_eq_bought")
			_msg_color = GREEN
		"owned":
			_msg = _t("cy_eq_owned")
			_msg_color = DIM
		_:
			_play_sfx("CY_ButtonError.ogg.res")
			_msg = _t("cy_funds_low")
			_msg_color = RED


func _confirm_eod() -> void:
	if GameState.cy_eod_done:
		_msg = _t("cy_epi")
		_msg_color = ORANGE
		return
	var lines := Objectives.end_of_day()
	if lines.is_empty():
		_play_sfx("CY_ButtonError.ogg.res")
		_msg = _t("cy_ui_eod_locked")
		_msg_color = RED
		return
	_play_sfx("CY_PurchaseLoading.ogg.res")
	_eod_lines = lines
	var parts: Array[String] = []
	for k in lines:
		parts.append(_t(String(k)))
	_msg = "\n\n".join(parts)
	_msg_color = ORANGE


# ============================================================
#  CEKME (refresh)
# ============================================================
func _refresh() -> void:
	_funds.text = "%s  $%d" % [_t("cy_ui_funds"), int(GameState.cy_funding)]
	_role.text = _t("cy_ui_operator") if Objectives.is_operator() else _t("cy_ui_guest")

	for i in range(_tab_labels.size()):
		_tab_labels[i].add_theme_color_override("font_color",
			ORANGE if i == _tab else Color(0.5, 0.47, 0.4, 1))
		_tab_labels[i].text = ("[ %s ]" if i == _tab else " %s ") % _t(TAB_KEYS[i])

	for ch in _list_box.get_children():
		ch.free()
	_sel = clampi(_sel, 0, maxi(0, _item_count() - 1))
	match _tab:
		0:
			_fill_contract_list()
		1:
			_fill_equipment_list()
		2:
			_fill_eod_list()
		_:
			_fill_exit_list()

	_fill_detail()
	_msg_label.text = _msg
	_msg_label.add_theme_color_override("font_color", _msg_color)


func _row(text: String, selected: bool, col: Color = Color(1, 1, 1, 1)) -> Label:
	var l := Label.new()
	l.text = ("» " if selected else "  ") + text
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color", ORANGE if selected else col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_list_box.add_child(l)
	return l


func _fill_contract_list() -> void:
	for i in range(Objectives.CONTRACTS.size()):
		var c: Dictionary = Objectives.CONTRACTS[i]
		var id: String = c["id"]
		var s := Objectives.state(id)
		var tag := ""
		match s:
			"available":
				tag = _t("cy_ui_accept")
			"active":
				tag = "%s %d/%d" % [_t("cy_ui_active"), Objectives.progress_value(id),
					Objectives.target_value(id)]
			"ready":
				tag = _t("cy_ui_ready")
			"filed":
				tag = _t("cy_ui_filed")
			_:
				tag = _t("cy_ui_locked")
		var col := DIM
		if s == "ready":
			col = GREEN
		elif s == "filed":
			col = Color(0.45, 0.45, 0.4, 1)
		elif s == "locked":
			col = Color(0.4, 0.38, 0.33, 1)
		_row("%02d  %-14s  %s" % [i + 1, Objectives.short_name(id), tag], i == _sel, col)


func _fill_equipment_list() -> void:
	var ids := Objectives.EQUIPMENT.keys()
	for i in range(ids.size()):
		var id: String = ids[i]
		var owned := Objectives.has_equipment(id)
		var tag := _t("cy_ui_owned") if owned else "$%d" % Objectives.equipment_price(id)
		var name := _t(String(Objectives.EQUIPMENT[id]["key"])).split("—")[0].strip_edges()
		if name.length() > 26:
			name = name.substr(0, 26)
		_row("%s  ·  %s" % [name, tag], i == _sel, GREEN if owned else DIM)


func _fill_eod_list() -> void:
	var done := bool(GameState.cy_eod_done)
	var all := Objectives.all_filed()
	var tag := _t("cy_ui_filed") if done else (_t("cy_ui_close_prop") if all else _t("cy_ui_locked"))
	_row(tag, _sel == 0, GREEN if done or all else Color(0.4, 0.38, 0.33, 1))


func _fill_exit_list() -> void:
	_row(_t("cy_ui_exit"), _sel == 0, DIM)


func _fill_detail() -> void:
	match _tab:
		0:
			var c: Dictionary = Objectives.CONTRACTS[_sel]
			var id: String = c["id"]
			_detail_title.text = "%s  ·  %s" % [Objectives.short_name(id), Objectives.state(id)]
			_detail_body.text = Objectives.title(id)
			_detail_state.text = "%s: %d / %d\n%s: $%d" % [_t("cy_ui_active"),
				Objectives.progress_value(id), Objectives.target_value(id),
				_t("cy_ui_reward"), int(c["reward"])]
		1:
			var ids := Objectives.EQUIPMENT.keys()
			var id: String = ids[_sel]
			_detail_title.text = _t("cy_ui_equipment")
			_detail_body.text = Objectives.equipment_text(id)
			_detail_state.text = "%s: %s" % [_t("cy_ui_funds"),
				_t("cy_ui_owned") if Objectives.has_equipment(id)
				else "$%d" % Objectives.equipment_price(id)]
		2:
			_detail_title.text = _t("cy_ui_eod")
			_detail_body.text = _eod_text()
			_detail_state.text = ""
		_:
			_detail_title.text = _t("cy_ui_exit")
			_detail_body.text = _t("cy_ui_hint")
			_detail_state.text = ""


func _eod_text() -> String:
	var parts: Array[String] = []
	if GameState.cy_eod_done:
		for k in ["cy_eod_1", "cy_eod_2", "cy_eod_3", "cy_eod_4", "cy_epi"]:
			parts.append(_t(k))
		return "\n\n".join(parts)
	var missing: Array[String] = []
	for c in Objectives.CONTRACTS:
		if not Objectives.is_filed(c["id"]):
			missing.append(Objectives.short_name(c["id"]))
	if missing.is_empty():
		return _t("cy_ui_close_prop")
	return "%s\n\n%s" % [_t("cy_ui_eod_locked"), " · ".join(missing)]


# ============================================================
#  UI KURULUMU
# ============================================================
func _build_ui() -> void:
	_layer = CanvasLayer.new()
	_layer.name = "CYTerminalUI"
	_layer.layer = 30
	add_child(_layer)

	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.01, 0.005, 0.88)
	dim.anchor_right = 1.0
	dim.anchor_bottom = 1.0
	_layer.add_child(dim)

	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -600.0
	_panel.offset_right = 600.0
	_panel.offset_top = -340.0
	_panel.offset_bottom = 340.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.035, 0.035, 0.025, 0.97)
	sb.border_color = ORANGE
	sb.border_width_left = 3
	sb.border_width_right = 3
	sb.border_width_top = 3
	sb.border_width_bottom = 3
	sb.content_margin_left = 26.0
	sb.content_margin_right = 26.0
	sb.content_margin_top = 18.0
	sb.content_margin_bottom = 16.0
	_panel.add_theme_stylebox_override("panel", sb)
	_layer.add_child(_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_panel.add_child(vb)

	# --- baslik ---
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 18)
	vb.add_child(head)

	var logo := TextureRect.new()
	logo.custom_minimum_size = Vector2(180, 74)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var logotex := load("res://assets/backrooms/textures/CY_CodeYellowLogo.res") as Texture2D
	if logotex:
		logo.texture = logotex
	logo.modulate = Color(1, 0.85, 0.65, 1)
	head.add_child(logo)

	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 1)
	head.add_child(hv)
	hv.add_child(_mk_label(_t("cy_ui_title"), 24, ORANGE))
	hv.add_child(_mk_label(_t("cy_ui_prop"), 15, DIM))

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(spacer)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 1)
	rv.alignment = BoxContainer.ALIGNMENT_END
	head.add_child(rv)
	_role = _mk_label(_t("cy_ui_guest"), 15, DIM)
	_role.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rv.add_child(_role)
	_funds = _mk_label("", 22, Color(1, 0.86, 0.55, 1))
	_funds.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rv.add_child(_funds)

	vb.add_child(HSeparator.new())

	# --- sekmeler ---
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	vb.add_child(tabs)
	for k in TAB_KEYS:
		var tl := _mk_label(_t(k), 18, DIM)
		tabs.add_child(tl)
		_tab_labels.append(tl)

	# --- govde ---
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 28)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(body)

	_list_box = VBoxContainer.new()
	_list_box.custom_minimum_size = Vector2(470, 0)
	_list_box.add_theme_constant_override("separation", 6)
	body.add_child(_list_box)

	var dv := VBoxContainer.new()
	dv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dv.add_theme_constant_override("separation", 8)
	body.add_child(dv)
	_detail_title = _mk_label("", 19, ORANGE)
	_detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dv.add_child(_detail_title)
	_detail_body = _mk_label("", 17, Color(0.86, 0.82, 0.7, 1))
	_detail_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dv.add_child(_detail_body)
	_detail_state = _mk_label("", 16, DIM)
	_detail_state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dv.add_child(_detail_state)

	vb.add_child(HSeparator.new())

	_msg_label = _mk_label("", 16, DIM)
	_msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg_label.custom_minimum_size = Vector2(0, 108)
	_msg_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	vb.add_child(_msg_label)

	var hint := _mk_label(_t("cy_ui_hint"), 14, Color(0.5, 0.47, 0.4, 1))
	vb.add_child(hint)


func _mk_label(text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


func _ensure_prompt() -> void:
	_prompt = get_node_or_null("play1/hover") as Sprite2D
	if _prompt:
		return
	var cl := CanvasLayer.new()
	cl.name = "play1"
	cl.layer = 3
	add_child(cl)
	var img := Sprite2D.new()
	img.name = "hover"
	img.visible = false
	img.position = Vector2(947, 494)
	img.scale = Vector2(0.06, 0.06)
	var tex := load("res://globalTools/Hover.png") as Texture2D
	if tex:
		img.texture = tex
	cl.add_child(img)
	_prompt = img


# ============================================================
#  SES
# ============================================================
func _start_hum() -> void:
	if _hum == null:
		_hum = AudioStreamPlayer.new()
		_hum.stream = load("res://assets/backrooms/audio/CY_TerminalHum.ogg.res")
		_hum.volume_db = -19.0
		add_child(_hum)
	if _hum and _hum.stream and not _hum.playing:
		_hum.play()


func _stop_hum() -> void:
	if _hum and _hum.playing:
		_hum.stop()


func _play_sfx(file: String) -> void:
	if _sfx == null:
		_sfx = AudioStreamPlayer.new()
		_sfx.volume_db = -6.0
		add_child(_sfx)
	_sfx.stream = load("res://assets/backrooms/audio/" + file)
	if _sfx.stream:
		_sfx.play()


func _t(key: String) -> String:
	if key == "":
		return ""
	var s := String(TranslationServer.translate(key))
	return s if not s.is_empty() else key
