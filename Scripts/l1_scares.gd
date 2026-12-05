extends Node3D
## Level 1 korku sahneleri — "gerilim ağırlıklı", tek seferlik.
##  1) Uzun koridorda ışıklar sırayla söner, uzak uçta siluet belirir.
##  2) Çıkış koridorunda arkadan nefes/fısıltı duyulur; görsel yok.
## Kovalamaca veya kontrol kaybı yok. Konumlar L1 grid'ine sabit.

const MONSTER_MESH := preload("res://assets/backrooms/meshes/monster.mesh.res")
const MONSTER_TEX := preload("res://assets/backrooms/textures/Zombie_Body_Diffuse.res")
const BREATH := preload("res://assets/backrooms/audio/far_breathing.ogg.res")
const WHISPER := preload("res://assets/backrooms/audio/watcher_whisper_near.ogg.res")

const CORRIDOR_Z := 8.0
const LIGHT_XS := [-8.0, -2.0, 4.0, 10.0, 16.0]

var _lights: Array[OmniLight3D] = []
var _fixtures: Array[MeshInstance3D] = []
var _blackout_busy := false
var _breath_busy := false
var _silhouette: Node3D
var _blackout_breath: AudioStreamPlayer3D
var _breath_zone: Area3D
var _breath_tween: Tween
var _silhouette_tween: Tween


func _ready() -> void:
	_build_lights()
	_make_zone(Vector3(4, 0.8, CORRIDOR_Z), 4.0, _on_blackout_zone)
	_breath_zone = _make_zone(Vector3(8, 0.8, 24.0), 3.5, _on_breath_zone)


func _build_lights() -> void:
	var src := get_parent().get_node_or_null("lamp0/MeshInstance3D") as MeshInstance3D
	var src_mesh: Mesh = src.mesh if src else null
	var src_mat: Material = src.material_override if src else null
	for x in LIGHT_XS:
		var fixture := MeshInstance3D.new()
		if src_mesh:
			fixture.mesh = src_mesh
			fixture.material_override = src_mat
			if src:
				fixture.rotation = src.rotation
				fixture.scale = src.scale
		else:
			var bm := BoxMesh.new()
			bm.size = Vector3(0.8, 0.05, 0.4)
			fixture.mesh = bm
			var m := StandardMaterial3D.new()
			m.albedo_color = Color(1, 0.95, 0.8)
			m.emission_enabled = true
			m.emission = Color(1, 0.9, 0.7)
			m.emission_energy_multiplier = 1.2
			fixture.material_override = m
		fixture.position = Vector3(x, 2.85, CORRIDOR_Z)
		add_child(fixture)
		_fixtures.append(fixture)

		var l := OmniLight3D.new()
		l.position = Vector3(x, 2.78, CORRIDOR_Z)
		l.light_color = Color(1.0, 0.93, 0.78)
		l.light_energy = 1.15
		l.omni_range = 8.5
		l.shadow_enabled = false
		add_child(l)
		_lights.append(l)


func _make_zone(pos: Vector3, radius: float, cb: Callable) -> Area3D:
	var a := Area3D.new()
	a.name = "ScareZone"
	a.position = pos
	var cs := CollisionShape3D.new()
	var s := SphereShape3D.new()
	s.radius = radius
	cs.shape = s
	a.add_child(cs)
	add_child(a)
	a.body_entered.connect(cb)
	return a


func _on_blackout_zone(body: Node3D) -> void:
	if body.name != "Player" or _blackout_busy:
		return
	if bool(GameState.get("l1_blackout_seen")):
		return
	_blackout_busy = true
	GameState.set_flag("l1_blackout_seen", true)

	var px := body.global_position.x
	var far_x := 16.0 if px <= 4.0 else -8.0
	var far_i := 0
	for i in _lights.size():
		if is_equal_approx(LIGHT_XS[i], far_x):
			far_i = i
			break
	var others: Array[int] = []
	for i in _lights.size():
		if i != far_i:
			others.append(i)
	others.sort_custom(func(a, b): return absf(LIGHT_XS[a] - px) < absf(LIGHT_XS[b] - px))
	for i in others:
		_kill_light(i, 0.12)
		await get_tree().create_timer(0.14).timeout

	_spawn_silhouette(far_x, body)
	_blackout_breath = _make_breath(Vector3(far_x, 1.5, CORRIDOR_Z), 0.95)
	await get_tree().create_timer(1.45).timeout
	_kill_light(far_i, 0.16)
	if is_instance_valid(_silhouette):
		if _silhouette_tween and _silhouette_tween.is_running():
			_silhouette_tween.kill()
		_silhouette.queue_free()
		_silhouette = null
	if _blackout_breath:
		var fade := create_tween()
		fade.tween_property(_blackout_breath, "volume_db", -40.0, 0.5)
		await fade.finished
		if is_instance_valid(_blackout_breath):
			_blackout_breath.queue_free()
		_blackout_breath = null

	await get_tree().create_timer(1.8).timeout
	for i in _lights.size():
		_relight(i, 0.4)
	_blackout_busy = false


func _on_breath_zone(body: Node3D) -> void:
	if body.name != "Player" or _breath_busy:
		return
	if bool(GameState.get("l1_breath_seen")):
		return
	_breath_busy = true
	GameState.set_flag("l1_breath_seen", true)
	await get_tree().create_timer(0.55).timeout
	if not is_instance_valid(body) or not body.is_inside_tree() or not is_inside_tree():
		_breath_busy = false
		return

	var behind := body.global_position + body.global_transform.basis.z * 2.1 \
		+ Vector3(0.0, 1.45, 0.0)
	var a := AudioStreamPlayer3D.new()
	a.name = "BehindBreath"
	a.stream = _looped(BREATH)
	a.volume_db = -7.0
	a.max_distance = 9.0
	a.unit_size = 2.2
	a.pitch_scale = 0.9
	add_child(a)
	a.play()

	var w := AudioStreamPlayer3D.new()
	w.stream = _looped(WHISPER)
	w.volume_db = -20.0
	w.max_distance = 7.0
	w.unit_size = 1.8
	add_child(w)
	a.global_position = behind
	w.global_position = behind
	a.play()
	w.play()

	await get_tree().create_timer(2.2).timeout
	_breath_tween = create_tween()
	_breath_tween.tween_property(a, "volume_db", -40.0, 0.8)
	_breath_tween.parallel().tween_property(w, "volume_db", -40.0, 0.8)
	await _breath_tween.finished
	if is_instance_valid(a):
		a.queue_free()
	if is_instance_valid(w):
		w.queue_free()
	_breath_tween = null
	_breath_busy = false


func _spawn_silhouette(far_x: float, p: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BlackoutSilhouette"
	root.position = Vector3(far_x, 0.0, CORRIDOR_Z)
	add_child(root)
	var mi := MeshInstance3D.new()
	mi.mesh = MONSTER_MESH
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = MONSTER_TEX
	mat.albedo_color = Color(0.18, 0.15, 0.15)
	mat.roughness = 0.92
	mi.material_override = mat
	mi.transform = Transform3D(
		Basis(Vector3(1.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0), Vector3(0.0, -1.0, 0.0)),
		Vector3(0.0, 1.5, 0.0))
	root.add_child(mi)
	root.look_at(Vector3(p.global_position.x, 0.0, p.global_position.z), Vector3.UP)
	_silhouette_tween = create_tween()
	_silhouette_tween.tween_property(root, "scale", Vector3(1.0, 1.012, 1.0), 0.9) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_silhouette_tween.tween_property(root, "scale", Vector3.ONE, 0.9) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_silhouette_tween.set_loops()
	_silhouette = root


func _make_breath(pos: Vector3, pitch: float) -> AudioStreamPlayer3D:
	var a := AudioStreamPlayer3D.new()
	a.name = "BlackoutBreath"
	a.stream = _looped(BREATH)
	a.position = pos
	a.volume_db = -14.0
	a.max_distance = 34.0
	a.unit_size = 7.0
	a.pitch_scale = pitch
	add_child(a)
	a.play()
	return a


func _kill_light(i: int, dur: float) -> void:
	_fixtures[i].visible = false
	var tw := create_tween()
	tw.tween_property(_lights[i], "light_energy", 0.0, dur)


func _relight(i: int, energy: float) -> void:
	_fixtures[i].visible = true
	var tw := create_tween()
	tw.tween_property(_lights[i], "light_energy", energy, 0.35)


func _looped(s: AudioStream) -> AudioStream:
	if s is AudioStreamOggVorbis:
		var o := (s as AudioStreamOggVorbis).duplicate() as AudioStreamOggVorbis
		o.loop = true
		return o
	return s
