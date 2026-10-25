extends Node3D
## Servis kati (B1) dekoru. Basement.tscn'yi degistirmeden calisma aninda kurulur.
## Karsilasma ve ending akisi aynidir; yalnizca mekan ve abi izleri yeniden dagitilir.

const TEX_METAL := preload("res://assets/backrooms/textures/Metal_albedo.res")
const TEX_CONCRETE := preload("res://assets/backrooms/textures/esp_concrete_floor.res")
const TEX_PHOTO := preload("res://assets/House/Floor2/Bedrooms/room1/painting_0.jpg")
const AUD_HUM := preload("res://assets/backrooms/audio/CY_FluorescentHum.ogg.res")

const DOOR_AJAR := 0.07
const DOOR_OPEN := 0.3

# Fizik isinlariyla olculen gercek ic yuzler.
const WALL_W := -2.879
const WALL_E := 4.721
const WALL_S := 6.787
const WALL_N := -2.889
const PART_N := 4.704

var _host: Node
var _props: Node3D
var _colliders: Node3D
var _lights: Node3D
var _font: FontFile

var _m_metal: StandardMaterial3D
var _m_dark: StandardMaterial3D
var _m_panel: StandardMaterial3D
var _m_panel_light: StandardMaterial3D
var _m_white: StandardMaterial3D
var _m_offwhite: StandardMaterial3D
var _m_wood: StandardMaterial3D
var _m_wood_dark: StandardMaterial3D
var _m_cork: StandardMaterial3D
var _m_fabric: StandardMaterial3D
var _m_blanket: StandardMaterial3D
var _m_towel: StandardMaterial3D
var _m_mattress: StandardMaterial3D
var _m_paper: StandardMaterial3D
var _m_paper_old: StandardMaterial3D
var _m_rust: StandardMaterial3D
var _m_yellow: StandardMaterial3D
var _m_black: StandardMaterial3D
var _m_red: StandardMaterial3D
var _m_door: StandardMaterial3D
var _m_locker: StandardMaterial3D
var _m_locker_door: StandardMaterial3D
var _m_boiler: StandardMaterial3D
var _m_floor_patch: StandardMaterial3D
var _m_rubber: StandardMaterial3D
var _m_puddle: StandardMaterial3D
var _m_tube: StandardMaterial3D
var _m_bulb: StandardMaterial3D
var _m_orange: StandardMaterial3D
var _m_door_glow: StandardMaterial3D
var _m_photo: StandardMaterial3D
var _m_wall: StandardMaterial3D
var _m_strip: StandardMaterial3D

var _door_pivot: Node3D
var _door_glow: MeshInstance3D
var _door_light: OmniLight3D
var _door_unlocked := false
var _hazard_light: OmniLight3D
var _flicker_light: OmniLight3D
var _flicker_mat: StandardMaterial3D
var _flicker_base := 1.2
var _flicker_mat_base := 1.6
var _t := 0.0


func _ready() -> void:
	_host = get_parent()
	_props = Node3D.new()
	_props.name = "Props"
	add_child(_props)
	_colliders = Node3D.new()
	_colliders.name = "Colliders"
	add_child(_colliders)
	_lights = Node3D.new()
	_lights.name = "Lights"
	add_child(_lights)

	_load_font()
	_make_materials()
	_reposition_traces()

	_build_floor()
	_build_walls()
	_build_partition()
	_build_laundry()
	_build_boiler()
	_build_lockers()
	_build_alcove()
	_build_tea()
	_build_service_door()
	_build_lighting()
	_build_audio()

	if GameState.box_seen:
		_unlock_door(true)


func _process(delta: float) -> void:
	_t += delta
	if _flicker_light != null:
		var f := 1.0 + 0.035 * sin(_t * 13.0) + 0.02 * sin(_t * 27.3)
		if fmod(_t, 9.7) < 0.1:
			f *= 0.5
		_flicker_light.light_energy = _flicker_base * f
		if _flicker_mat != null:
			_flicker_mat.emission_energy_multiplier = _flicker_mat_base * f
	if _hazard_light != null:
		_hazard_light.light_energy = 0.42 + 0.12 * sin(_t * 2.1)
	if not _door_unlocked and GameState.box_seen:
		_unlock_door(false)
	if _door_unlocked and _door_light != null:
		_door_light.light_energy = 0.72 + 0.1 * sin(_t * 3.3)


func _unlock_door(instant: bool) -> void:
	if _door_unlocked:
		return
	_door_unlocked = true
	if _door_glow != null:
		_door_glow.visible = true
	if _door_light != null:
		_door_light.light_energy = 0.75
	if _door_pivot == null:
		return
	if instant:
		_door_pivot.rotation.y = DOOR_OPEN
	else:
		var tw := create_tween()
		tw.tween_property(_door_pivot, "rotation:y", DOOR_OPEN, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _load_font() -> void:
	_font = FontFile.new()
	if _font.load_dynamic_font("res://assets/fonts/NotoSans-Regular.ttf") != OK:
		_font = null


func _make_materials() -> void:
	_m_metal = _mat(Color(0.46, 0.49, 0.5), 0.4, 0.62, TEX_METAL)
	_m_dark = _mat(Color(0.06, 0.065, 0.068), 0.82, 0.28)
	_m_panel = _mat(Color(0.13, 0.19, 0.16), 0.74, 0.12)
	_m_panel_light = _mat(Color(0.2, 0.28, 0.23), 0.7, 0.1)
	_m_white = _mat(Color(0.7, 0.71, 0.68), 0.55, 0.05)
	_m_offwhite = _mat(Color(0.55, 0.54, 0.5), 0.9, 0.0)
	_m_wood = _mat(Color(0.55, 0.4, 0.26), 0.82, 0.0, _wood_texture())
	_m_wood_dark = _mat(Color(0.36, 0.25, 0.16), 0.86, 0.0, _wood_texture(Color(0.34, 0.23, 0.14), Color(0.18, 0.11, 0.06)))
	_m_cork = _mat(Color(0.46, 0.33, 0.2), 1.0, 0.0, _speckle_texture(Color(0.46, 0.33, 0.2), Color(0.27, 0.18, 0.1), 72))
	_m_fabric = _mat(Color(0.55, 0.53, 0.46), 1.0, 0.0, _speckle_texture(Color(0.58, 0.56, 0.49), Color(0.31, 0.29, 0.24), 80))
	_m_blanket = _mat(Color(0.19, 0.25, 0.32), 1.0, 0.0, _speckle_texture(Color(0.21, 0.28, 0.36), Color(0.1, 0.14, 0.19), 80))
	_m_towel = _mat(Color(0.63, 0.63, 0.58), 1.0, 0.0, _speckle_texture(Color(0.67, 0.67, 0.62), Color(0.44, 0.45, 0.42), 64))
	_m_mattress = _mat(Color(0.5, 0.47, 0.4), 1.0, 0.0, _speckle_texture(Color(0.53, 0.5, 0.43), Color(0.24, 0.21, 0.17), 96))
	_m_paper = _mat(Color(0.8, 0.77, 0.66), 0.95, 0.0)
	_m_paper_old = _mat(Color(0.7, 0.64, 0.5), 0.98, 0.0)
	_m_rust = _mat(Color(0.36, 0.18, 0.1), 0.95, 0.15)
	_m_yellow = _mat(Color(0.82, 0.61, 0.08), 0.62, 0.1)
	_m_black = _mat(Color(0.012, 0.012, 0.015), 1.0, 0.0)
	_m_red = _mat(Color(0.4, 0.07, 0.06), 0.62, 0.1)
	_m_door = _mat(Color(0.21, 0.27, 0.24), 0.56, 0.22)
	_m_locker = _mat(Color(0.24, 0.32, 0.33), 0.58, 0.32)
	_m_locker_door = _mat(Color(0.27, 0.36, 0.37), 0.54, 0.34)
	_m_boiler = _mat(Color(0.34, 0.39, 0.35), 0.55, 0.4, TEX_METAL)
	_m_floor_patch = _mat(Color(0.3, 0.31, 0.3), 0.96, 0.02, TEX_CONCRETE)
	_m_rubber = _mat(Color(0.075, 0.08, 0.08), 0.95, 0.0)
	_m_puddle = _mat(Color(0.045, 0.055, 0.065), 0.18, 0.45)
	_m_tube = _emissive(Color(0.86, 0.93, 1.0), 1.7, true)
	_m_bulb = _emissive(Color(1.0, 0.8, 0.48), 2.4, true)
	_m_orange = _emissive(Color(1.0, 0.42, 0.08), 2.6, true)
	_m_door_glow = _emissive(Color(1.0, 0.74, 0.22), 3.2, true)
	_m_photo = _mat(Color(1, 1, 1), 0.72, 0.0, TEX_PHOTO)
	_m_wall = _mat(Color(0.13, 0.16, 0.145), 0.88, 0.02)
	_m_strip = _mat(Color(0.68, 0.78, 0.7, 0.34), 0.35, 0.0)
	_m_strip.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_m_strip.cull_mode = BaseMaterial3D.CULL_DISABLED


func _mat(color: Color, roughness: float, metallic: float, tex: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	if tex != null:
		m.albedo_texture = tex
	m.roughness = roughness
	m.metallic = metallic
	return m


func _emissive(color: Color, energy: float, unshaded := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _wood_texture(base := Color(0.55, 0.4, 0.26), grain := Color(0.3, 0.2, 0.12)) -> ImageTexture:
	var cell := 64
	var img := Image.create(cell, cell, false, Image.FORMAT_RGB8)
	for y in cell:
		var wave := 0.5 + 0.5 * sin(float(y) * 0.55 + sin(float(y) * 0.17) * 2.6)
		var c := base.lerp(grain, 0.08 + 0.3 * wave)
		for x in cell:
			var j := 0.035 * sin(float(x) * 1.7 + float(y) * 0.4)
			var cc := c
			cc.r = clampf(cc.r + j, 0.0, 1.0)
			cc.g = clampf(cc.g + j, 0.0, 1.0)
			cc.b = clampf(cc.b + j, 0.0, 1.0)
			img.set_pixel(x, y, cc)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _speckle_texture(base: Color, spot: Color, cell := 64) -> ImageTexture:
	var img := Image.create(cell, cell, false, Image.FORMAT_RGB8)
	img.fill(base)
	var s := 1731
	for i in int(cell / 2):
		s = (s * 1103515245 + 12345) & 0x7fffffff
		var x := s % cell
		s = (s * 1103515245 + 12345) & 0x7fffffff
		var y := s % cell
		var r := 1 + (i % 4)
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if dx * dx + dy * dy > r * r:
					continue
				var c := base.lerp(spot, 0.18 + 0.1 * float((dx * dx + dy * dy) % 3))
				img.set_pixel(clampi(x + dx, 0, cell - 1), clampi(y + dy, 0, cell - 1), c)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _p(parent: Node3D) -> Node3D:
	return parent if parent != null else _props


func _box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node3D = null) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	_p(parent).add_child(mi)
	return mi


func _cyl(radius: float, height: float, pos: Vector3, mat: Material, rot := Vector3.ZERO, segments := 16, parent: Node3D = null) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = segments
	cm.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	_p(parent).add_child(mi)
	return mi


func _cone(top: float, bottom: float, height: float, pos: Vector3, mat: Material, rot := Vector3.ZERO, segments := 16, parent: Node3D = null) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = top
	cm.bottom_radius = bottom
	cm.height = height
	cm.radial_segments = segments
	cm.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	_p(parent).add_child(mi)
	return mi


func _cyl_between(a: Vector3, b: Vector3, radius: float, mat: Material, segments := 10, parent: Node3D = null) -> MeshInstance3D:
	var d := b - a
	var mi := _cyl(radius, d.length(), (a + b) * 0.5, mat, Vector3.ZERO, segments, parent)
	mi.quaternion = Quaternion(Vector3.UP, d.normalized())
	return mi


func _sphere(radius: float, pos: Vector3, mat: Material, scale_y := 1.0, segments := 12, parent: Node3D = null) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = segments
	sm.rings = maxi(4, segments / 2)
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	mi.scale = Vector3(1, scale_y, 1)
	_p(parent).add_child(mi)
	return mi


func _torus(inner: float, outer: float, pos: Vector3, mat: Material, rot := Vector3.ZERO, rings := 16, segments := 8, parent: Node3D = null) -> MeshInstance3D:
	var tm := TorusMesh.new()
	tm.inner_radius = inner
	tm.outer_radius = outer
	tm.rings = rings
	tm.ring_segments = segments
	var mi := MeshInstance3D.new()
	mi.mesh = tm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	_p(parent).add_child(mi)
	return mi


func _quad(size: Vector2, pos: Vector3, mat: Material, rot_x := 0.0, rot_y := 0.0, parent: Node3D = null) -> MeshInstance3D:
	var qm := QuadMesh.new()
	qm.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = qm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = Vector3(rot_x, rot_y, 0)
	_p(parent).add_child(mi)
	return mi


func _label(text: String, pos: Vector3, px: float, color: Color, rot_y: float, font_size := 64, outline := 6, parent: Node3D = null) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = font_size
	l.pixel_size = px
	l.modulate = color
	if _font != null:
		l.font = _font
	l.outline_size = outline
	l.outline_modulate = Color(0.02, 0.02, 0.02, 0.9)
	l.position = pos
	l.rotation.y = rot_y
	l.shaded = false
	l.double_sided = false
	_p(parent).add_child(l)
	return l


func _solid_box(size: Vector3, pos: Vector3, rot := Vector3.ZERO) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation = rot
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	_colliders.add_child(body)


func _solid_cyl(radius: float, height: float, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var cs := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	cs.shape = shape
	body.add_child(cs)
	_colliders.add_child(body)


func _trace(node_name: String, pos: Vector3, rot_y := 0.0) -> void:
	var n := _host.get_node_or_null(node_name)
	if n == null:
		push_warning("ServiceFloor: iz dugumu yok: %s" % node_name)
		return
	(n as Node3D).position = pos
	(n as Node3D).rotation.y = rot_y
	for c in n.get_children():
		if c is MeshInstance3D:
			(c as MeshInstance3D).visible = false


func _reposition_traces() -> void:
	_trace("baseChains", Vector3(3.5, 0.82, -0.85))
	_trace("baseApology", Vector3(-2.82, 2.32, 3.12))
	_trace("baseBed", Vector3(-1.5, 0.45, 6.0))
	_trace("baseBox", Vector3(1.25, 0.39, 6.18))
	_trace("wallWriting", Vector3(0.55, 1.38, 6.73))
	_trace("noClipDoor", Vector3(2.0, 1.3, 6.6))


func _build_floor() -> void:
	_box(Vector3(1.6, 0.02, 1.6), Vector3(3.95, 0.012, -0.85), _m_floor_patch)
	_box(Vector3(1.5, 0.02, 1.2), Vector3(1.0, 0.013, 4.9), _m_rubber)
	_box(Vector3(0.9, 0.02, 1.2), Vector3(-1.5, 0.012, 3.4), _m_rubber)
	_box(Vector3(1.1, 0.02, 0.6), Vector3(2.0, 0.012, 5.9), _m_rubber)

	for i in 7:
		_quad(Vector2(0.1, 0.34), Vector3(-1.35, 0.014, 2.3 + float(i) * 0.52), _m_yellow, -PI / 2.0)
	for i in 3:
		_quad(Vector2(0.34, 0.1), Vector3(-0.95 + float(i) * 0.5, 0.014, 6.0), _m_yellow, -PI / 2.0)

	_cyl(0.16, 0.02, Vector3(1.1, 0.016, 4.3), _m_dark, Vector3.ZERO, 14)
	for i in 4:
		_box(Vector3(0.22, 0.008, 0.03), Vector3(1.1, 0.028, 4.22 + float(i) * 0.05), _m_metal)

	_quad(Vector2(1.3, 0.8), Vector3(2.7, 0.011, 3.05), _m_puddle, -PI / 2.0)
	_quad(Vector2(0.9, 0.6), Vector3(2.0, 0.011, -1.3), _m_puddle, -PI / 2.0)
	_quad(Vector2(0.8, 0.5), Vector3(1.7, 0.011, 5.55), _m_puddle, -PI / 2.0)

	for i in 10:
		var a := TAU * float(i) / 10.0
		var p := Vector3(4.02 + cos(a) * 0.72, 0.015, -0.85 + sin(a) * 0.72)
		_quad(Vector2(0.11, 0.3), p, _m_yellow if i % 2 == 0 else _m_black, -PI / 2.0, -a)


func _build_walls() -> void:
	_box(Vector3(6.9, 1.22, 0.026), Vector3(0.9, 0.62, WALL_S - 0.013), _m_panel)
	_box(Vector3(6.9, 0.1, 0.03), Vector3(0.9, 0.055, WALL_S - 0.015), _m_black)
	_box(Vector3(6.9, 0.05, 0.04), Vector3(0.9, 1.255, WALL_S - 0.02), _m_dark)

	_box(Vector3(0.026, 1.22, 4.2), Vector3(WALL_W + 0.013, 0.62, 4.6), _m_panel)
	_box(Vector3(0.03, 0.1, 4.2), Vector3(WALL_W + 0.015, 0.055, 4.6), _m_black)
	_box(Vector3(0.04, 0.05, 4.2), Vector3(WALL_W + 0.02, 1.255, 4.6), _m_dark)

	_box(Vector3(0.026, 1.22, 6.2), Vector3(WALL_E - 0.013, 0.62, 3.1), _m_panel_light)
	_box(Vector3(0.03, 0.1, 6.2), Vector3(WALL_E - 0.015, 0.055, 3.1), _m_black)
	_box(Vector3(0.04, 0.05, 6.2), Vector3(WALL_E - 0.02, 1.255, 3.1), _m_dark)

	_box(Vector3(4.0, 1.22, 0.026), Vector3(1.0, 0.62, WALL_N + 0.013), _m_panel)
	_box(Vector3(4.0, 0.1, 0.03), Vector3(1.0, 0.055, WALL_N + 0.015), _m_black)
	_box(Vector3(4.0, 0.05, 0.04), Vector3(1.0, 1.255, WALL_N + 0.02), _m_dark)

	_box(Vector3(2.7, 0.62, 0.05), Vector3(0.9, 3.15, WALL_S - 0.025), _m_dark)
	_box(Vector3(2.55, 0.05, 0.06), Vector3(0.9, 3.43, WALL_S - 0.03), _m_yellow)
	_box(Vector3(2.55, 0.05, 0.06), Vector3(0.9, 2.87, WALL_S - 0.03), _m_yellow)
	_label("B1  -  SERVİS KATI", Vector3(0.9, 3.15, WALL_S - 0.052), 0.005, Color(0.95, 0.83, 0.45), PI, 64, 8)

	# kuzey duvari: camasirhane tabelasi, sigorta paneli, boru hatti
	_box(Vector3(1.6, 0.44, 0.04), Vector3(3.05, 2.52, WALL_N + 0.02), _m_dark)
	_label("ÇAMAŞIRHANE", Vector3(3.05, 2.52, WALL_N + 0.042), 0.0045, Color(0.85, 0.88, 0.82), 0.0, 48, 6)

	_box(Vector3(0.8, 0.9, 0.12), Vector3(0.4, 2.55, WALL_N + 0.06), _m_white)
	_box(Vector3(0.68, 0.76, 0.02), Vector3(0.4, 2.55, WALL_N + 0.13), _m_offwhite)
	for i in 6:
		var sx := 0.13 + float(i % 3) * 0.27
		var sy := 2.4 if i < 3 else 2.7
		_box(Vector3(0.06, 0.12, 0.03), Vector3(sx, sy, WALL_N + 0.15), _m_dark)
	_box(Vector3(0.1, 0.05, 0.02), Vector3(0.72, 2.36, WALL_N + 0.15), _m_red)
	_label("B1", Vector3(0.4, 2.87, WALL_N + 0.15), 0.0034, Color(0.9, 0.88, 0.8), 0.0, 32, 4)

	_cyl_between(Vector3(-1.4, 3.2, WALL_N + 0.075), Vector3(4.32, 3.2, WALL_N + 0.075), 0.055, _m_metal, 12)
	for x in [-0.6, 1.2, 3.0]:
		_box(Vector3(0.06, 0.1, 0.12), Vector3(x, 3.2, WALL_N + 0.06), _m_dark)
	_cyl_between(Vector3(3.05, 3.2, WALL_N + 0.075), Vector3(3.05, 1.95, WALL_N + 0.075), 0.045, _m_metal, 10)
	_torus(0.045, 0.085, Vector3(3.05, 2.78, WALL_N + 0.075), _m_metal, Vector3.ZERO, 14, 6)


func _build_partition() -> void:
	# Iki girisli servis kati bolmesi: bati koridoru + dogu servis gecisi.
	# Oyuncu govdesi ~1 m genis oldugu icin tek bati gecisi guney odadaki
	# cay kosesinden kapiya yurumeye yetmiyor.
	var x0 := 0.2
	var x1 := 3.97
	var dx0 := 2.65
	var dx1 := 3.97
	var ww := dx0 - x0
	var wcx := (x0 + dx0) * 0.5
	var ow := dx1 - dx0
	var ocx := (dx0 + dx1) * 0.5
	var h := 3.86
	var hy := 2.2
	_box(Vector3(ww, hy, 0.116), Vector3(wcx, hy * 0.5, 4.762), _m_wall)
	_solid_box(Vector3(ww, hy, 0.116), Vector3(wcx, hy * 0.5, 4.762))
	var hh := h - hy
	_box(Vector3(x1 - x0, hh, 0.116), Vector3((x0 + x1) * 0.5, hy + hh * 0.5, 4.762), _m_wall)
	_solid_box(Vector3(x1 - x0, hh, 0.116), Vector3((x0 + x1) * 0.5, hy + hh * 0.5, 4.762))
	_box(Vector3(x1 - x0 + 0.04, 0.14, 0.18), Vector3((x0 + x1) * 0.5, 3.79, 4.762), _m_metal)

	# dogu gecisi: celik cerceve + plastik serit perde
	_box(Vector3(0.1, hy, 0.16), Vector3(dx0, hy * 0.5, 4.762), _m_metal)
	_box(Vector3(0.1, hy, 0.16), Vector3(dx1 - 0.05, hy * 0.5, 4.762), _m_metal)
	_box(Vector3(ow + 0.1, 0.1, 0.16), Vector3(ocx, hy, 4.762), _m_metal)
	_box(Vector3(ow - 0.2, 0.05, 0.05), Vector3(ocx, 2.1, 4.79), _m_metal)
	for i in 7:
		var x := dx0 + 0.12 + float(i) * 0.18
		_box(Vector3(0.16, 1.9, 0.012), Vector3(x, 1.05, 4.79), _m_strip)

	# dogu gecisi ustunde kafesli bulkhead
	_box(Vector3(0.36, 0.1, 0.08), Vector3(3.3, 2.44, PART_N - 0.04), _m_metal)
	_box(Vector3(0.26, 0.06, 0.03), Vector3(3.3, 2.39, PART_N - 0.06), _m_door_glow)
	var bulk := OmniLight3D.new()
	bulk.position = Vector3(3.3, 2.2, PART_N - 0.3)
	bulk.light_color = Color(1.0, 0.82, 0.5)
	bulk.light_energy = 0.6
	bulk.omni_range = 3.2
	bulk.omni_attenuation = 1.4
	_lights.add_child(bulk)

	# kuzey yuzu: karsilasma odasindan gorunen servis duvari
	_box(Vector3(ww, 1.22, 0.026), Vector3(wcx, 0.62, PART_N - 0.013), _m_panel)
	_box(Vector3(ww, 0.1, 0.03), Vector3(wcx, 0.055, PART_N - 0.015), _m_black)
	_box(Vector3(ww, 0.05, 0.04), Vector3(wcx, 1.255, PART_N - 0.02), _m_dark)
	_box(Vector3(0.07, 2.5, 0.05), Vector3(0.225, 1.25, PART_N - 0.025), _m_black)
	_box(Vector3(0.02, 2.5, 0.012), Vector3(0.268, 1.25, PART_N - 0.032), _m_yellow)

	# gecis reklami: kuzey odadan gorunur, ok batiya
	_box(Vector3(1.6, 0.38, 0.03), Vector3(1.05, 1.6, PART_N - 0.015), _m_dark)
	_label("ÇAMAŞIRHANE  →", Vector3(1.05, 1.6, PART_N - 0.035), 0.0038, Color(0.9, 0.85, 0.62), PI, 42, 5)

	# buyuk stencil baslikta; >>> izleyicinin sagina (batiya) bakar
	_label("SERVİS ÇIKIŞI  >>>", Vector3(1.95, 2.75, PART_N - 0.05), 0.005, Color(0.82, 0.78, 0.64), PI, 72, 9)

	# saat 03:14 (alt duvar, dogu gecisinin bati yaninda)
	var cz := PART_N - 0.08
	_cyl(0.17, 0.04, Vector3(2.2, 1.85, PART_N - 0.04), _m_white, Vector3(PI / 2.0, 0, 0), 20)
	_torus(0.155, 0.19, Vector3(2.2, 1.85, PART_N - 0.055), _m_dark, Vector3(PI / 2.0, 0, 0), 24, 6)
	for i in 4:
		var a := TAU * float(i) / 4.0
		_box(Vector3(0.022, 0.022, 0.006), Vector3(2.2 + sin(a) * 0.135, 1.85 + cos(a) * 0.135, cz), _m_dark)
	var ha := deg_to_rad(97.0)
	var hb := _box(Vector3(0.016, 0.085, 0.006), Vector3(2.2 - sin(ha) * 0.035, 1.85 + cos(ha) * 0.035, cz), _m_dark)
	hb.rotation.z = ha
	var ma := deg_to_rad(84.0)
	var mb := _box(Vector3(0.012, 0.12, 0.006), Vector3(2.2 - sin(ma) * 0.05, 1.85 + cos(ma) * 0.05, cz), _m_dark)
	mb.rotation.z = ma
	_box(Vector3(0.024, 0.024, 0.008), Vector3(2.2, 1.85, cz), _m_red)

	# boru hatti + dirsekler; basligin uzerinde, duvardan 2 cm bosluk
	var pz := PART_N - 0.075
	_cyl_between(Vector3(0.36, 3.55, pz), Vector3(3.81, 3.55, pz), 0.055, _m_metal, 12)
	_cyl_between(Vector3(0.36, 3.55, pz), Vector3(0.36, 3.2, pz), 0.05, _m_metal, 10)
	_cyl_between(Vector3(3.81, 3.55, pz), Vector3(3.81, 3.2, pz), 0.05, _m_metal, 10)
	_torus(0.05, 0.095, Vector3(0.36, 3.55, pz), _m_metal, Vector3(0, PI / 2.0, 0), 14, 6)
	_torus(0.05, 0.095, Vector3(3.81, 3.55, pz), _m_metal, Vector3(0, PI / 2.0, 0), 14, 6)
	for x in [0.9, 1.9, 2.9, 3.55]:
		_box(Vector3(0.06, 0.1, 0.14), Vector3(x, 3.55, PART_N - 0.07), _m_dark)

	# guney yuzu: batı segmentinde yesil kaplama, dogu gecisinde perde
	_box(Vector3(ww, 1.22, 0.026), Vector3(wcx, 0.62, 4.833), _m_panel)
	_box(Vector3(ww, 0.1, 0.03), Vector3(wcx, 0.055, 4.835), _m_black)
	_box(Vector3(ww, 0.05, 0.04), Vector3(wcx, 1.255, 4.84), _m_dark)

	# gecis esiklerinde sari/siyah serit
	for i in 10:
		var x := -2.75 + float(i) * 0.3
		_quad(Vector2(0.26, 0.14), Vector3(x, 0.016, 4.76), _m_yellow if i % 2 == 0 else _m_black, -PI / 2.0)
	for i in 4:
		var x := dx0 + 0.18 + float(i) * 0.3
		_quad(Vector2(0.26, 0.14), Vector3(x, 0.016, 4.76), _m_yellow if i % 2 == 0 else _m_black, -PI / 2.0)


func _build_laundry() -> void:
	var bx := 2.2
	var bz := -2.12
	_cyl(0.23, 0.4, Vector3(bx, 0.2, bz), _m_fabric, Vector3.ZERO, 14)
	_torus(0.21, 0.245, Vector3(bx, 0.4, bz), _m_wood_dark, Vector3.ZERO, 16, 6)
	_sphere(0.13, Vector3(bx - 0.06, 0.44, bz + 0.03), _m_towel, 0.7, 10)
	_sphere(0.11, Vector3(bx + 0.09, 0.43, bz - 0.05), _m_blanket, 0.65, 10)


func _build_boiler() -> void:
	var bx := 4.02
	var bz := -0.85
	_cyl(0.42, 2.0, Vector3(bx, 1.0, bz), _m_boiler, Vector3.ZERO, 20)
	_cyl(0.45, 0.1, Vector3(bx, 0.05, bz), _m_dark, Vector3.ZERO, 20)
	_sphere(0.42, Vector3(bx, 2.04, bz), _m_boiler, 0.5, 16)
	_torus(0.4, 0.455, Vector3(bx, 0.5, bz), _m_dark, Vector3.ZERO, 24, 6)
	_torus(0.4, 0.455, Vector3(bx, 1.45, bz), _m_dark, Vector3.ZERO, 24, 6)
	_cyl(0.09, 0.05, Vector3(3.575, 1.55, bz), _m_white, Vector3(0, 0, PI / 2.0), 12)
	_box(Vector3(0.008, 0.07, 0.012), Vector3(3.545, 1.58, bz), _m_red)
	_box(Vector3(0.3, 0.36, 0.3), Vector3(3.64, 0.55, bz), _m_dark)
	_box(Vector3(0.012, 0.05, 0.18), Vector3(3.487, 0.48, bz), _m_orange)
	_box(Vector3(0.02, 0.08, 0.04), Vector3(3.46, 0.7, bz - 0.12), _m_metal)
	_box(Vector3(0.02, 0.08, 0.04), Vector3(3.46, 0.4, bz - 0.12), _m_metal)
	_label("SICAK", Vector3(3.545, 1.9, bz), 0.0038, Color(0.95, 0.8, 0.3), -PI / 2.0, 32, 4)

	_cyl_between(Vector3(4.02, 2.2, bz), Vector3(4.02, 3.9, bz), 0.05, _m_metal, 10)
	_cyl_between(Vector3(4.3, 2.1, bz - 0.2), Vector3(4.3, 3.9, bz - 0.2), 0.07, _m_metal, 10)
	_cyl_between(Vector3(4.3, 3.62, -2.6), Vector3(4.3, 3.62, 0.25), 0.055, _m_metal, 10)
	_cyl_between(Vector3(4.02, 3.62, bz), Vector3(4.3, 3.62, bz), 0.045, _m_metal, 8)
	_torus(0.045, 0.085, Vector3(4.02, 2.45, bz - 0.5), _m_metal, Vector3(PI / 2.0, 0, 0), 14, 6)
	_torus(0.04, 0.08, Vector3(3.57, 1.65, bz), _m_metal, Vector3(0, 0, PI / 2.0), 14, 6)

	var hook := Vector3(3.55, 1.75, bz - 0.05)
	_torus(0.035, 0.06, hook, _m_metal, Vector3(PI / 2.0, 0, 0), 12, 6)
	for i in 8:
		var y := 1.66 - float(i) * 0.105
		var r := Vector3(PI / 2.0, PI / 2.0 if i % 2 == 1 else 0.0, 0.0)
		_torus(0.03, 0.05, Vector3(3.55, y, bz - 0.05), _m_rust, r, 12, 5)
	for i in 3:
		_torus(0.1 + 0.035 * float(i), 0.155 + 0.04 * float(i), Vector3(3.66, 0.035, bz - 0.55), _m_rust, Vector3.ZERO, 14, 5)
	_torus(0.03, 0.05, Vector3(3.1, 0.03, bz - 0.42), _m_rust, Vector3(PI / 2.0, 0, 0.9), 12, 5)

	_solid_box(Vector3(0.85, 2.0, 0.85), Vector3(bx, 1.0, bz))


func _build_lockers() -> void:
	var zs := [2.82, 3.4, 3.98]
	var names := ["B1-05", "B1-06", "B1-07"]
	for i in 3:
		var z: float = zs[i]
		_box(Vector3(0.45, 1.5, 0.52), Vector3(-2.62, 0.75, z), _m_locker)
		_box(Vector3(0.46, 0.04, 0.54), Vector3(-2.62, 1.52, z), _m_dark)
		_box(Vector3(0.44, 0.04, 0.5), Vector3(-2.62, 0.04, z), _m_black)
		if i < 2:
			_box(Vector3(0.02, 1.36, 0.46), Vector3(-2.385, 0.78, z), _m_locker_door)
			for v in 3:
				_box(Vector3(0.008, 0.02, 0.2), Vector3(-2.372, 1.18 + float(v) * 0.08, z), _m_black)
			_box(Vector3(0.024, 0.1, 0.022), Vector3(-2.368, 0.92, z + 0.16), _m_metal)
			_label(names[i], Vector3(-2.368, 1.44, z), 0.0032, Color(0.88, 0.86, 0.78), PI / 2.0, 36, 4)
		else:
			_box(Vector3(0.02, 1.36, 0.46), Vector3(-2.395, 0.78, z), _m_black)
			_box(Vector3(0.2, 0.08, 0.34), Vector3(-2.33, 1.02, z), _m_blanket)
			_box(Vector3(0.2, 0.07, 0.32), Vector3(-2.33, 0.94, z), _m_offwhite)
			_sphere(0.06, Vector3(-2.31, 1.14, z - 0.1), _m_blanket, 0.8, 8)
			_box(Vector3(0.08, 0.1, 0.18), Vector3(-2.3, 0.1, z - 0.1), _m_dark)
			_box(Vector3(0.08, 0.1, 0.18), Vector3(-2.3, 0.1, z + 0.1), _m_dark)
			_quad(Vector2(0.2, 0.26), Vector3(-2.383, 1.17, z), _m_paper_old, 0, PI / 2.0)
			_label(names[i], Vector3(-2.37, 1.6, z), 0.0034, Color(0.92, 0.88, 0.74), PI / 2.0, 38, 4)

	_box(Vector3(0.5, 0.05, 1.78), Vector3(-2.6, 1.55, 3.4), _m_wood_dark)
	_box(Vector3(0.26, 0.2, 0.32), Vector3(-2.56, 1.67, 3.08), _m_wood)
	_sphere(0.12, Vector3(-2.56, 1.64, 3.68), _m_yellow, 0.55, 12)
	_cyl(0.16, 0.02, Vector3(-2.56, 1.62, 3.68), _m_yellow, Vector3.ZERO, 14)

	# bank
	_box(Vector3(0.38, 0.06, 1.3), Vector3(-2.03, 0.46, 3.4), _m_wood)
	_box(Vector3(0.34, 0.03, 1.1), Vector3(-2.03, 0.18, 3.4), _m_wood_dark)
	for sx in [-2.19, -1.87]:
		for sz in [2.82, 3.98]:
			_box(Vector3(0.05, 0.44, 0.05), Vector3(sx, 0.22, sz), _m_metal)
	_box(Vector3(0.09, 0.09, 0.27), Vector3(-2.03, 0.08, 3.16), _m_dark)
	_box(Vector3(0.09, 0.09, 0.27), Vector3(-2.03, 0.08, 3.64), _m_dark)
	_solid_box(Vector3(0.5, 1.5, 1.7), Vector3(-2.62, 0.75, 3.4))
	_solid_box(Vector3(0.42, 0.52, 1.36), Vector3(-2.03, 0.26, 3.4))

	# ilan panosu + ozur notu
	_box(Vector3(0.03, 0.95, 1.5), Vector3(WALL_W + 0.015, 2.3, 3.4), _m_cork)
	_box(Vector3(0.04, 0.04, 1.56), Vector3(WALL_W + 0.02, 2.795, 3.4), _m_wood_dark)
	_box(Vector3(0.04, 0.04, 1.56), Vector3(WALL_W + 0.02, 1.805, 3.4), _m_wood_dark)
	_box(Vector3(0.04, 0.99, 0.04), Vector3(WALL_W + 0.02, 2.3, 2.62), _m_wood_dark)
	_box(Vector3(0.04, 0.99, 0.04), Vector3(WALL_W + 0.02, 2.3, 4.18), _m_wood_dark)
	_quad(Vector2(0.34, 0.42), Vector3(WALL_W + 0.033, 2.32, 3.12), _m_paper_old, 0, PI / 2.0)
	for i in 5:
		_box(Vector3(0.004, 0.008, 0.24 - 0.02 * float(i)), Vector3(WALL_W + 0.035, 2.38 - float(i) * 0.035, 3.12), _m_black)
	_quad(Vector2(0.46, 0.32), Vector3(WALL_W + 0.033, 2.48, 3.66), _m_paper, 0, PI / 2.0)
	_label("VARDİYA", Vector3(WALL_W + 0.036, 2.56, 3.66), 0.0026, Color(0.14, 0.14, 0.13), PI / 2.0, 26, 2)
	for i in 3:
		_box(Vector3(0.004, 0.008, 0.3), Vector3(WALL_W + 0.035, 2.48 - float(i) * 0.04, 3.66), _m_black)
	_quad(Vector2(0.36, 0.3), Vector3(WALL_W + 0.033, 2.12, 3.92), _m_paper, 0, PI / 2.0)

	# saat 03:14
	_cyl(0.17, 0.04, Vector3(WALL_W + 0.03, 2.5, 4.45), _m_white, Vector3(0, 0, PI / 2.0), 20)
	_torus(0.155, 0.19, Vector3(WALL_W + 0.05, 2.5, 4.45), _m_dark, Vector3(0, 0, PI / 2.0), 24, 6)
	for i in 4:
		var a := TAU * float(i) / 4.0
		_box(Vector3(0.006, 0.022, 0.022), Vector3(WALL_W + 0.053, 2.5 + cos(a) * 0.135, 4.45 + sin(a) * 0.135), _m_dark)
	var hb := _box(Vector3(0.008, 0.1, 0.012), Vector3(WALL_W + 0.057, 2.5 + cos(-1.7) * 0.046, 4.45 + sin(-1.7) * 0.046), _m_dark)
	hb.rotation.x = -1.7
	var mb := _box(Vector3(0.006, 0.14, 0.009), Vector3(WALL_W + 0.059, 2.5 + cos(-1.45) * 0.066, 4.45 + sin(-1.45) * 0.066), _m_dark)
	mb.rotation.x = -1.45
	_box(Vector3(0.008, 0.03, 0.008), Vector3(WALL_W + 0.061, 2.5, 4.45), _m_red)


func _build_alcove() -> void:
	# palet + sile: guney duvari boyunca, gecisi kapatmaz
	for i in 5:
		_box(Vector3(1.9, 0.04, 0.12), Vector3(-1.5, 0.03, 5.56 + float(i) * 0.22), _m_wood_dark)
	_box(Vector3(0.1, 0.06, 1.0), Vector3(-2.3, 0.03, 6.0), _m_wood_dark)
	_box(Vector3(0.1, 0.06, 1.0), Vector3(-0.7, 0.03, 6.0), _m_wood_dark)
	_box(Vector3(1.9, 0.22, 1.0), Vector3(-1.5, 0.16, 6.0), _m_mattress)
	_box(Vector3(0.75, 0.12, 0.65), Vector3(-1.95, 0.33, 6.05), _m_blanket)
	_box(Vector3(0.7, 0.1, 0.6), Vector3(-1.95, 0.44, 6.05), _m_blanket)
	_box(Vector3(0.3, 0.1, 0.5), Vector3(-0.8, 0.33, 6.05), _m_fabric)
	_box(Vector3(0.3, 0.32, 0.3), Vector3(-2.66, 0.17, 5.75), _m_wood)
	_cyl(0.035, 0.1, Vector3(-2.66, 0.38, 5.72), _m_offwhite, Vector3.ZERO, 8)
	_sphere(0.02, Vector3(-2.66, 0.45, 5.72), _m_orange, 1.4, 6)

	# kurutma rafi bolmenin guney yuzunde
	var rz := 5.0
	for x in [0.95, 2.15]:
		_cyl(0.024, 1.8, Vector3(x, 0.9, rz), _m_metal, Vector3.ZERO, 8)
	_cyl_between(Vector3(0.95, 1.72, rz), Vector3(2.15, 1.72, rz), 0.02, _m_metal, 8)
	_cyl_between(Vector3(0.95, 0.55, rz), Vector3(2.15, 0.55, rz), 0.02, _m_metal, 8)
	for x in [1.25, 1.85]:
		_box(Vector3(0.42, 1.0, 0.02), Vector3(x, 1.2, rz + 0.03), _m_towel)
		_box(Vector3(0.03, 0.05, 0.04), Vector3(x, 1.68, rz + 0.03), _m_wood)
	_solid_box(Vector3(1.2, 1.75, 0.14), Vector3(1.55, 0.88, 4.95))

	# aile fotografi: bati duvarinda, yataga dogu yonunden bakar
	_box(Vector3(0.04, 0.55, 0.75), Vector3(WALL_W + 0.022, 1.30, 5.9), _m_wood_dark)
	_quad(Vector2(0.65, 0.45), Vector3(WALL_W + 0.044, 1.30, 5.9), _m_paper, 0, PI / 2.0)
	_quad(Vector2(0.58, 0.38), Vector3(WALL_W + 0.046, 1.30, 5.9), _m_photo, 0, PI / 2.0)


func _build_tea() -> void:
	var tx := 0.55
	var tz := 5.9
	_cyl(0.5, 0.07, Vector3(tx, 0.78, tz), _m_wood, Vector3.ZERO, 24)
	_torus(0.46, 0.51, Vector3(tx, 0.775, tz), _m_wood_dark, Vector3.ZERO, 24, 6)
	_cyl(0.055, 0.72, Vector3(tx, 0.39, tz), _m_metal, Vector3.ZERO, 10)
	_cyl(0.22, 0.05, Vector3(tx, 0.03, tz), _m_metal, Vector3.ZERO, 16)

	_cyl(0.13, 0.18, Vector3(tx - 0.13, 0.91, tz - 0.05), _m_metal, Vector3.ZERO, 14)
	_cyl(0.09, 0.03, Vector3(tx - 0.13, 1.01, tz - 0.05), _m_dark, Vector3.ZERO, 12)
	_torus(0.07, 0.1, Vector3(tx - 0.13, 1.08, tz - 0.05), _m_dark, Vector3(PI / 2.0, 0, 0), 14, 5)
	_cyl_between(Vector3(tx - 0.23, 0.95, tz - 0.05), Vector3(tx - 0.34, 1.02, tz - 0.05), 0.025, _m_metal, 7)

	for p in [Vector3(tx + 0.2, 0.87, tz - 0.16), Vector3(tx + 0.13, 0.87, tz + 0.19)]:
		_cyl(0.06, 0.1, p, _m_offwhite, Vector3.ZERO, 10)
		_torus(0.032, 0.052, p + Vector3(0.06, 0, 0), _m_offwhite, Vector3(PI / 2.0, 0, 0), 10, 4)
	_cyl(0.08, 0.14, Vector3(tx + 0.35, 0.89, tz - 0.06), _m_red, Vector3.ZERO, 12)
	_cyl(0.085, 0.02, Vector3(tx + 0.35, 0.97, tz - 0.06), _m_dark, Vector3.ZERO, 12)

	_sphere(0.07, Vector3(tx - 0.23, 0.87, tz + 0.16), _m_wood, 0.72, 10)
	_sphere(0.045, Vector3(tx - 0.23, 0.92, tz + 0.1), _m_wood, 1.0, 8)
	_cone(0.012, 0.022, 0.06, Vector3(tx - 0.23, 0.92, tz + 0.04), _m_wood_dark, Vector3(PI / 2.0, 0, 0), 6)
	_box(Vector3(0.13, 0.012, 0.05), Vector3(tx - 0.23, 0.9, tz + 0.24), _m_wood, Vector3(0.2, 0, 0))

	_cyl(0.05, 0.05, Vector3(tx - 0.35, 0.84, tz + 0.18), _m_metal, Vector3.ZERO, 10)
	_cone(0.04, 0.09, 0.16, Vector3(tx - 0.35, 0.96, tz + 0.18), _m_bulb, Vector3.ZERO, 12)
	_sphere(0.035, Vector3(tx - 0.35, 0.9, tz + 0.18), _m_bulb, 1.0, 8)

	for p in [Vector3(tx - 0.55, 0.45, tz - 0.35), Vector3(tx + 0.45, 0.45, tz - 0.42)]:
		_cyl(0.2, 0.05, p, _m_wood_dark, Vector3.ZERO, 14)
		for i in 3:
			var a := TAU * float(i) / 3.0
			_cyl_between(p + Vector3(cos(a) * 0.13, -0.02, sin(a) * 0.13), p + Vector3(cos(a) * 0.17, -0.44, sin(a) * 0.17), 0.016, _m_metal, 6)
	_solid_cyl(0.45, 0.76, Vector3(tx, 0.38, tz))

	# kilitli kutu
	_box(Vector3(0.42, 0.26, 0.3), Vector3(1.25, 0.13, 6.18), _m_boiler)
	_box(Vector3(0.44, 0.06, 0.32), Vector3(1.25, 0.28, 6.18), _m_dark)
	_torus(0.03, 0.05, Vector3(1.25, 0.23, 6.02), _m_metal, Vector3(PI / 2.0, 0, 0), 10, 5)
	_box(Vector3(0.06, 0.05, 0.03), Vector3(1.25, 0.18, 6.015), _m_metal)
	_quad(Vector2(0.24, 0.14), Vector3(1.25, 0.314, 6.14), _m_paper_old, -PI / 2.0, 0.0)
	_label("B1-07", Vector3(1.25, 0.32, 6.14), 0.0022, Color(0.15, 0.12, 0.1), 0.0, 26, 2)
	_solid_box(Vector3(0.44, 0.28, 0.32), Vector3(1.25, 0.14, 6.18))

	# duvara kazinmis cay yazisi
	_label("ÇAY", Vector3(0.55, 1.38, WALL_S - 0.029), 0.0045, Color(0.42, 0.06, 0.04), PI, 90, 3)
	for i in 3:
		_box(Vector3(0.02, 0.2 - float(i) * 0.04, 0.008), Vector3(0.25 - float(i) * 0.04, 1.47, WALL_S - 0.031), _m_red, Vector3(0, 0, 0.5 - float(i) * 0.4))

	# katlanmis havlular: temel sahnenin karton kutusu uzerinde
	_box(Vector3(0.34, 0.06, 0.26), Vector3(3.02, 1.04, 6.35), _m_towel)
	_box(Vector3(0.3, 0.05, 0.24), Vector3(3.03, 1.09, 6.36), _m_offwhite)
	_box(Vector3(0.28, 0.05, 0.22), Vector3(3.38, 1.04, 6.3), _m_blanket)

	# camasir arabasi (kuzey servis alani, dogu duvari onunde)
	var cx := 3.75
	var cz := 2.78
	_box(Vector3(0.7, 0.12, 0.8), Vector3(cx, 0.34, cz), _m_metal)
	_box(Vector3(0.62, 0.5, 0.7), Vector3(cx, 0.66, cz), _m_fabric)
	_sphere(0.12, Vector3(cx - 0.12, 0.94, cz + 0.05), _m_towel, 0.6, 8)
	_sphere(0.1, Vector3(cx + 0.14, 0.92, cz - 0.08), _m_blanket, 0.6, 8)
	for x in [cx - 0.27, cx + 0.27]:
		for z in [cz - 0.3, cz + 0.3]:
			_cyl(0.07, 0.05, Vector3(x, 0.09, z), _m_black, Vector3(0, 0, PI / 2.0), 10)
	_cyl_between(Vector3(cx - 0.3, 0.5, cz - 0.4), Vector3(cx - 0.3, 0.85, cz - 0.4), 0.018, _m_metal, 6)
	_cyl_between(Vector3(cx + 0.3, 0.5, cz - 0.4), Vector3(cx + 0.3, 0.85, cz - 0.4), 0.018, _m_metal, 6)
	_cyl_between(Vector3(cx - 0.3, 0.85, cz - 0.4), Vector3(cx + 0.3, 0.85, cz - 0.4), 0.018, _m_metal, 6)
	_solid_box(Vector3(0.74, 0.95, 0.84), Vector3(cx, 0.48, cz))


func _build_service_door() -> void:
	var fz := WALL_S - 0.06
	_box(Vector3(0.09, 2.2, 0.12), Vector3(1.47, 1.1, fz), _m_dark)
	_box(Vector3(0.09, 2.2, 0.12), Vector3(2.53, 1.1, fz), _m_dark)
	_box(Vector3(1.15, 0.09, 0.12), Vector3(2.0, 2.16, fz), _m_dark)
	_box(Vector3(1.02, 2.06, 0.03), Vector3(2.0, 1.03, WALL_S - 0.016), _m_black)

	_door_pivot = Node3D.new()
	_door_pivot.position = Vector3(1.49, 0.0, WALL_S - 0.11)
	_door_pivot.rotation.y = DOOR_AJAR
	add_child(_door_pivot)
	_box(Vector3(0.96, 2.04, 0.055), Vector3(0.48, 1.02, 0), _m_door, Vector3.ZERO, _door_pivot)
	_box(Vector3(0.9, 0.16, 0.02), Vector3(0.48, 0.11, 0.035), _m_metal, Vector3.ZERO, _door_pivot)
	_cyl_between(Vector3(0.06, 1.02, 0.045), Vector3(0.9, 1.02, 0.045), 0.018, _m_metal, 6, _door_pivot)
	for y in [0.35, 1.7]:
		_box(Vector3(0.03, 0.1, 0.035), Vector3(0.015, y, 0.03), _m_metal, Vector3.ZERO, _door_pivot)
	_box(Vector3(0.5, 0.2, 0.015), Vector3(0.48, 1.56, 0.036), _m_dark, Vector3.ZERO, _door_pivot)
	_label("SERVİS", Vector3(0.48, 1.56, 0.047), 0.0034, Color(0.9, 0.83, 0.6), 0.0, 34, 4, _door_pivot)

	_door_glow = _box(Vector3(0.94, 0.03, 0.03), Vector3(1.97, 0.028, WALL_S - 0.055), _m_door_glow)
	_door_glow.visible = false

	_door_light = OmniLight3D.new()
	_door_light.position = Vector3(2.0, 0.35, WALL_S - 0.35)
	_door_light.light_color = Color(1.0, 0.78, 0.38)
	_door_light.light_energy = 0.0
	_door_light.omni_range = 2.4
	_door_light.omni_attenuation = 1.6
	_lights.add_child(_door_light)

	_box(Vector3(1.3, 0.3, 0.05), Vector3(2.0, 2.42, WALL_S - 0.03), _m_dark)
	_label("SERVİS ÇIKIŞI", Vector3(2.0, 2.42, WALL_S - 0.056), 0.0034, Color(0.8, 0.86, 0.76), PI, 40, 5)


func _build_lighting() -> void:
	_fluor(Vector3(1.6, 3.35, -1.1), false, false)
	_fluor(Vector3(-0.8, 3.42, 2.6), true, false)
	_fluor(Vector3(0.2, 3.3, 5.4), false, true)

	_cyl_between(Vector3(1.3, 3.9, 1.3), Vector3(1.3, 2.88, 1.3), 0.008, _m_dark, 6)
	_cyl(0.07, 0.03, Vector3(1.3, 2.87, 1.3), _m_metal, Vector3.ZERO, 10)
	_sphere(0.075, Vector3(1.3, 2.78, 1.3), _m_bulb, 1.15, 10)
	_cone(0.05, 0.23, 0.16, Vector3(1.3, 2.95, 1.3), _m_panel, Vector3.ZERO, 16)
	var warm := OmniLight3D.new()
	warm.position = Vector3(1.3, 2.62, 1.3)
	warm.light_color = Color(1.0, 0.72, 0.4)
	warm.light_energy = 0.9
	warm.omni_range = 4.2
	warm.omni_attenuation = 1.5
	_lights.add_child(warm)

	_box(Vector3(0.16, 0.16, 0.05), Vector3(4.44, 2.65, -0.9), _m_dark)
	_sphere(0.09, Vector3(4.37, 2.65, -0.9), _m_orange, 1.0, 10)
	_hazard_light = OmniLight3D.new()
	_hazard_light.position = Vector3(4.22, 2.6, -0.9)
	_hazard_light.light_color = Color(1.0, 0.42, 0.1)
	_hazard_light.light_energy = 0.45
	_hazard_light.omni_range = 2.8
	_hazard_light.omni_attenuation = 1.7
	_lights.add_child(_hazard_light)


func _fluor(pos: Vector3, along_z: bool, flicker: bool) -> void:
	var rot := Vector3(0.0, PI / 2.0, 0.0) if along_z else Vector3.ZERO
	_box(Vector3(1.32, 0.09, 0.3), pos, _m_metal, rot)
	_box(Vector3(1.2, 0.02, 0.22), pos + Vector3(0, 0.06, 0), _m_white, rot)
	var tube_mat := _m_tube
	if flicker:
		tube_mat = _m_tube.duplicate() as StandardMaterial3D
		_flicker_mat = tube_mat
		_flicker_mat_base = tube_mat.emission_energy_multiplier
	for s: float in [-1.0, 1.0]:
		var off: Vector3 = Vector3(0, -0.055, 0.07 * s) if not along_z else Vector3(0.07 * s, -0.055, 0)
		var cm := CylinderMesh.new()
		cm.top_radius = 0.024
		cm.bottom_radius = 0.024
		cm.height = 1.14
		cm.radial_segments = 8
		cm.rings = 1
		var mi := MeshInstance3D.new()
		mi.mesh = cm
		mi.material_override = tube_mat
		mi.position = pos + off
		mi.rotation = Vector3(PI / 2.0, 0, 0) if along_z else Vector3(0, 0, PI / 2.0)
		_props.add_child(mi)
	var rod_off := Vector3(0.45, 0, 0) if not along_z else Vector3(0, 0, 0.45)
	for s: float in [-1.0, 1.0]:
		var p: Vector3 = pos + rod_off * s
		_cyl_between(p + Vector3(0, 0.05, 0), Vector3(p.x, 3.92, p.z), 0.011, _m_metal, 6)
	var light := OmniLight3D.new()
	light.position = pos + Vector3(0, -0.4, 0)
	light.light_color = Color(0.78, 0.86, 1.0)
	light.light_energy = 1.2 if flicker else 1.35
	light.omni_range = 7.5
	light.omni_attenuation = 1.4
	light.shadow_enabled = false
	_lights.add_child(light)
	if flicker:
		_flicker_light = light
		_flicker_base = light.light_energy


func _build_audio() -> void:
	var hum: AudioStream = AUD_HUM.duplicate() as AudioStream
	if hum is AudioStreamOggVorbis:
		(hum as AudioStreamOggVorbis).loop = true
	elif hum is AudioStreamMP3:
		(hum as AudioStreamMP3).loop = true
	var p := AudioStreamPlayer3D.new()
	p.stream = hum
	p.position = Vector3(0.2, 2.7, 3.2)
	p.volume_db = -22.0
	p.unit_size = 9.0
	p.max_distance = 22.0
	add_child(p)
	p.play()
