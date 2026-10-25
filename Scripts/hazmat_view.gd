extends Node3D
## Backrooms bolumlerinde gorunen birinci sahis hazmat kollari.
## Sahnede yalnizca gorsel; carpismasi yok. Player bunu kameraya ekler ve
## yalniz Backrooms sahnelerinde gorunur yapar.

const WALK_REF := 2.2
const REACH_DUR := 0.34
const PHOTO_DUR := 0.55

var _player: CharacterBody3D = null
var _left: Node3D
var _right: Node3D
var _cam: Node3D
var _flash: ColorRect
var _left_base := Vector3(-0.23, -0.31, -0.46)
var _right_base := Vector3(0.23, -0.31, -0.46)
var _left_rot := Vector3(-0.12, 0.26, 0.0)
var _right_rot := Vector3(-0.12, -0.26, 0.0)
var _t := 0.0
var _reach_t := 0.0
var _reach_cd := 0.0
var _photo_t := 0.0
var _photo_cd := 0.0
var _recording := false
var _rec_t := 0.0


func bind_player(p: CharacterBody3D) -> void:
	_player = p


func _ready() -> void:
	_left = _build_arm(-1.0)
	_right = _build_arm(1.0)
	_cam = _build_camcorder()
	_right.add_child(_cam)
	_build_flash()


func _build_arm(side: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = "LeftArm" if side < 0.0 else "RightArm"
	pivot.position = _left_base if side < 0.0 else _right_base
	pivot.rotation = _left_rot if side < 0.0 else _right_rot
	add_child(pivot)

	var suit := _mat(Color(0.55, 0.50, 0.13), 0.04)
	var suit_dark := _mat(Color(0.30, 0.27, 0.09), 0.04)
	var glove := _mat(Color(0.08, 0.085, 0.09), 0.0)

	var cuff := MeshInstance3D.new()
	var cuff_mesh := CylinderMesh.new()
	cuff_mesh.top_radius = 0.062
	cuff_mesh.bottom_radius = 0.055
	cuff_mesh.height = 0.24
	cuff_mesh.radial_segments = 10
	cuff.mesh = cuff_mesh
	cuff.material_override = suit
	cuff.position = Vector3(0.0, 0.0, 0.03)
	cuff.rotation.x = -PI / 2.0
	cuff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_child(cuff)

	var band := MeshInstance3D.new()
	var band_mesh := CylinderMesh.new()
	band_mesh.top_radius = 0.064
	band_mesh.bottom_radius = 0.064
	band_mesh.height = 0.035
	band_mesh.radial_segments = 10
	band.mesh = band_mesh
	band.material_override = suit_dark
	band.position = Vector3(0.0, 0.0, -0.095)
	band.rotation.x = -PI / 2.0
	band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_child(band)

	var palm := MeshInstance3D.new()
	var palm_mesh := BoxMesh.new()
	palm_mesh.size = Vector3(0.105, 0.085, 0.19)
	palm.mesh = palm_mesh
	palm.material_override = glove
	palm.position = Vector3(0.0, -0.005, -0.225)
	palm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_child(palm)

	var thumb := MeshInstance3D.new()
	var thumb_mesh := BoxMesh.new()
	thumb_mesh.size = Vector3(0.036, 0.04, 0.08)
	thumb.mesh = thumb_mesh
	thumb.material_override = glove
	thumb.position = Vector3(-side * 0.062, 0.018, -0.19)
	thumb.rotation.z = side * 0.45
	thumb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_child(thumb)

	for i in 3:
		var finger := MeshInstance3D.new()
		var fm := BoxMesh.new()
		fm.size = Vector3(0.026, 0.028, 0.075)
		finger.mesh = fm
		finger.material_override = glove
		finger.position = Vector3((float(i) - 1.0) * 0.03, 0.004, -0.345)
		finger.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pivot.add_child(finger)

	return pivot


func _mat(color: Color, glow: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.82
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = glow
	return m


func _build_camcorder() -> Node3D:
	var g := Node3D.new()
	g.name = "Camcorder"
	g.position = Vector3(0.0, 0.02, -0.30)
	g.visible = false

	var dark := _mat(Color(0.035, 0.035, 0.04), 0.0)
	var mid := _mat(Color(0.10, 0.10, 0.11), 0.0)
	var led := _mat(Color(0.85, 0.06, 0.05), 0.9)

	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.16, 0.12, 0.22)
	body.mesh = bm
	body.material_override = dark
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(body)

	var lens := MeshInstance3D.new()
	var lm := CylinderMesh.new()
	lm.top_radius = 0.038
	lm.bottom_radius = 0.045
	lm.height = 0.055
	lm.radial_segments = 10
	lens.mesh = lm
	lens.material_override = mid
	lens.position = Vector3(0.0, 0.0, -0.14)
	lens.rotation.x = -PI / 2.0
	lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(lens)

	var door := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(0.11, 0.07, 0.012)
	door.mesh = dm
	door.material_override = mid
	door.position = Vector3(0.08, 0.02, 0.0)
	door.rotation.z = -0.35
	door.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(door)

	var rec := MeshInstance3D.new()
	var rm := SphereMesh.new()
	rm.radius = 0.012
	rm.height = 0.024
	rec.mesh = rm
	rec.material_override = led
	rec.position = Vector3(0.055, 0.05, -0.09)
	rec.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(rec)
	return g


func _build_flash() -> void:
	var cl := CanvasLayer.new()
	cl.name = "PhotoFlash"
	cl.layer = 20
	add_child(cl)
	_flash = ColorRect.new()
	_flash.name = "Flash"
	_flash.color = Color(1, 1, 1, 0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_flash)


func trigger_reach() -> void:
	if _recording or _photo_t > 0.0:
		return
	if _reach_t <= 0.0 and _reach_cd <= 0.0:
		_reach_t = REACH_DUR
		_reach_cd = REACH_DUR + 0.25


func play_photo() -> void:
	if _photo_cd > 0.0:
		return
	_photo_t = PHOTO_DUR
	_photo_cd = 0.45
	if _cam:
		_cam.visible = true
	if _flash:
		var tw := _flash.create_tween()
		tw.tween_property(_flash, "color:a", 0.65, 0.05)
		tw.tween_property(_flash, "color:a", 0.0, 0.18)


func set_recording(on: bool) -> void:
	if _recording == on:
		return
	_recording = on
	if _recording:
		_rec_t = 0.0
	if _cam:
		_cam.visible = on or _photo_t > 0.0


func _process(delta: float) -> void:
	if not visible or _left == null or _right == null:
		return

	var speed := 0.0
	var frozen := false
	if _player:
		speed = Vector2(_player.velocity.x, _player.velocity.z).length()
		frozen = bool(_player.get("frozen"))
	var move := 0.0 if frozen else clampf(speed / WALK_REF, 0.0, 1.35)

	_t += delta * (1.5 + move * 7.5)
	var stride := sin(_t)
	var bob := absf(stride) * 0.012 * move
	var idle := sin(_t * 0.6) * 0.004

	_left.position = _left_base + Vector3(0.0, bob + idle, -0.007 * stride * move)
	_right.position = _right_base + Vector3(0.0, bob - idle, 0.007 * stride * move)
	_left.rotation = _left_rot + Vector3(-0.03 * stride * move, 0.02 * stride * move,
		0.025 * stride * move)
	_right.rotation = _right_rot + Vector3(0.03 * stride * move, -0.02 * stride * move,
		-0.025 * stride * move)

	if _reach_cd > 0.0:
		_reach_cd = maxf(0.0, _reach_cd - delta)
	if not frozen and Input.is_action_just_pressed("activate"):
		trigger_reach()
	if _reach_t > 0.0:
		_reach_t = maxf(0.0, _reach_t - delta)
		var k := sin((1.0 - _reach_t / REACH_DUR) * PI)
		_right.position = _right_base + Vector3(-0.03 * k, 0.07 * k, -0.22 * k)
		_right.rotation = _right_rot + Vector3(-0.55 * k, 0.18 * k, -0.2 * k)

	_photo_cd = maxf(0.0, _photo_cd - delta)
	if _photo_t > 0.0:
		_photo_t = maxf(0.0, _photo_t - delta)
		if _photo_t <= 0.0 and not _recording and _cam:
			_cam.visible = false
	if _recording or _photo_t > 0.0:
		var jitter := Vector3.ZERO
		if _recording:
			_rec_t += delta
			jitter = Vector3(sin(_rec_t * 41.0), cos(_rec_t * 47.0), 0.0) * 0.0035
		_left.position += Vector3(0.075, 0.20, -0.045) + jitter
		_right.position += Vector3(-0.075, 0.20, -0.055) - jitter
		_left.rotation += Vector3(0.35, -0.10, 0.0)
		_right.rotation += Vector3(0.35, 0.10, 0.0)
		if _photo_t > 0.0:
			var k := sin((1.0 - _photo_t / PHOTO_DUR) * PI)
			_right.position += Vector3(0.02, 0.02, -0.06) * k
			_right.rotation.x -= 0.08 * k
