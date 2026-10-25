extends Node
## Servis kati yuruyus regresyon testi. Oyuncu govdesi ~1 m genis kabul
## edilir (convex hull x/z ~0.48/0.52). Bati koridoru + dogu servis
## gecisi + kapi onu denenir.
## Kullanim: godot --headless --path . res://tools/test_service_walk.tscn

var _body: CharacterBody3D


func _ready() -> void:
	await get_tree().process_frame
	var b: Node = (load("res://assets/House/Floor1/Basement.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(b)
	get_tree().current_scene = b
	for i in 5:
		await get_tree().physics_frame
	var sf := b.get_node_or_null("ServiceFloor")
	if sf:
		print("SERVICE_PROPS=", sf.get_node("Props").get_child_count(),
			" COLLIDERS=", sf.get_node("Colliders").get_child_count())
	_body = CharacterBody3D.new()
	_body.collision_layer = 1
	_body.collision_mask = 1
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.5
	cap.height = 1.7
	cs.shape = cap
	_body.add_child(cs)
	get_tree().root.add_child(_body)
	var all_ok := true
	_body.global_position = Vector3(-1.0, 1.0, 2.4)
	var west := [
		[Vector3(-1.0, 1.0, 4.2), "bati_gecis_agzi"],
		[Vector3(-1.0, 1.0, 5.3), "guney_oda"],
		[Vector3(-1.6, 1.0, 5.3), "sile_kenari"],
	]
	for w in west:
		var ok := await _walk_to(w[0], 260)
		print("%s reached=%s pos=%s" % [w[1], str(ok), str(_body.global_position)])
		if not ok:
			all_ok = false
	_body.global_position = Vector3(1.4, 1.0, 2.6)
	var east := [
		[Vector3(3.3, 1.0, 3.6), "dogu_yaklasim"],
		[Vector3(3.3, 1.0, 4.45), "dogu_gecis_oncesi"],
		[Vector3(3.3, 1.0, 5.15), "dogu_gecisten_sonra"],
		[Vector3(2.2, 1.0, 5.7), "kapi_yanina_donus"],
		[Vector3(2.1, 1.0, 6.0), "kapi_oncesi"],
	]
	for e in east:
		var ok := await _walk_to(e[0], 260)
		print("%s reached=%s pos=%s" % [e[1], str(ok), str(_body.global_position)])
		if not ok:
			all_ok = false
	print("WALK ", "PASS" if all_ok else "FAIL")
	get_tree().quit(0 if all_ok else 1)


func _walk_to(target: Vector3, frames: int) -> bool:
	for i in frames:
		var d := target - _body.global_position
		d.y = 0.0
		if d.length() < 0.2:
			return true
		_body.velocity = d.normalized() * 2.6
		_body.move_and_slide()
		await get_tree().physics_frame
	var dd := target - _body.global_position
	dd.y = 0.0
	return dd.length() < 0.55
