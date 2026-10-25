extends Node
## Backrooms animasyon testi: Lifeform1 yürüyüş/lunge, Lifeform2 profili,
## Hazmat viewmodel yürüyüş/reach. Manuel adımlanır; FPS'ten bağımsız.

class FakePlayer:
	extends CharacterBody3D
	var noise: float = 0.0
	var frozen: bool = false
	func freeze() -> void:
		frozen = true


const DT := 0.05


func _ready() -> void:
	await get_tree().process_frame
	var fails := 0
	var p := FakePlayer.new()
	p.name = "Player"
	get_tree().root.add_child(p)
	await get_tree().process_frame

	# ---- Lifeform1: uyanış + yürüyüş animasyonu ----
	var ent: Node3D = (load("res://assets/Backrooms/entity.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(ent)
	await get_tree().process_frame
	ent.global_position = Vector3.ZERO
	p.global_position = Vector3(0, 0, 9)
	p.noise = 1.0
	ent._player = p
	ent._on_zone_entered(p)
	ent.set_process(false)
	for i in 24:
		ent._process(DT)
	fails += _check(ent._state == 1 and ent._body.visible, "L1-uyanis",
		"varlik uyandi ve govde gorunur",
		"uyanis yok (state=%d gorunur=%s)" % [ent._state, ent._body.visible])
	fails += _check(ent.get_node_or_null("Footstep") != null
		and ent.get_node_or_null("Breath") != null
		and ent.get_node_or_null("AttackSfx") != null, "L1-ses",
		"adim/nefes/atak ses dugumleri var",
		"ses dugumleri eksik")

	var pivot := ent.get_node("AnimPivot") as Node3D
	var y0 := pivot.position.y
	var anim_moved := false
	for i in 8:
		ent._process(DT)
		if absf(pivot.position.y - y0) > 0.001:
			anim_moved = true
	fails += _check(anim_moved, "L1-yuruyus-anim",
		"govde adim sallanmasi oynuyor",
		"govde animasyonu degismedi")

	# ---- Lifeform1: yakin mesafede atak lungesi + geri donus ----
	p.global_position = ent.global_position + Vector3(0, 0, 2.3)
	p.noise = 1.0
	var lunge := ent.get_node("AnimPivot/LungePivot") as Node3D
	var lunged := false
	for i in 6:
		ent._process(DT)
		if lunge.position.z < -0.1:
			lunged = true
	fails += _check(lunged, "L1-atak-lunge",
		"atak lungesi oynadi",
		"atak lungesi yok (z=%.3f)" % lunge.position.z)
	p.noise = 0.0
	for i in 14:
		ent._process(DT)
	fails += _check(absf(lunge.position.z) < 0.05, "L1-lunge-donus",
		"lunge sonrasi govde geri dondu",
		"lunge takili kaldi (z=%.3f)" % lunge.position.z)
	ent.queue_free()
	await get_tree().process_frame

	# ---- Lifeform2: crawler profili + animasyon ----
	var l2: Node3D = (load("res://assets/Backrooms/lifeform2.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(l2)
	await get_tree().process_frame
	l2.global_position = Vector3(20, 0, 0)
	p.global_position = Vector3(20, 0, 9)
	p.noise = 1.0
	l2._player = p
	l2._on_zone_entered(p)
	l2.set_process(false)
	for i in 24:
		l2._process(DT)
	fails += _check(l2._state == 1 and l2.anim_profile == 1, "L2-uyanis",
		"Lifeform2 crawler profiliyle uyandi",
		"Lifeform2 uyanmadi (state=%d profil=%d)" % [l2._state, l2.anim_profile])
	var pivot2 := l2.get_node("AnimPivot") as Node3D
	var y2 := pivot2.position.y
	var anim2 := false
	for i in 8:
		l2._process(DT)
		if absf(pivot2.position.y - y2) > 0.001:
			anim2 = true
	fails += _check(anim2, "L2-yuruyus-anim",
		"Lifeform2 govdesi animasyonlu",
		"Lifeform2 govde animasyonu degismedi")
	l2.queue_free()
	await get_tree().process_frame

	# ---- Hazmat viewmodel: yuruyus + reach ----
	p.velocity = Vector3(2.2, 0, 0)
	p.frozen = false
	var holder := Node3D.new()
	get_tree().root.add_child(holder)
	var view = load("res://Scripts/hazmat_view.gd").new()
	view.visible = true
	holder.add_child(view)
	view.bind_player(p)
	await get_tree().process_frame

	var right := view.get_node("RightArm") as Node3D
	var arm_base := right.position
	var arm_moved := false
	for i in 24:
		view._process(DT)
		if right.position.distance_to(arm_base) > 0.001:
			arm_moved = true
	fails += _check(arm_moved, "Hazmat-yuruyus",
		"hazmat kollari yuruyusle sallaniyor",
		"hazmat kollari hareket etmedi")

	var z0 := right.position.z
	view.trigger_reach()
	var reached := false
	for i in 12:
		view._process(DT)
		if right.position.z < z0 - 0.1:
			reached = true
	fails += _check(reached, "Hazmat-reach",
		"reach animasyonu oynadi",
		"reach animasyonu yok (z=%.3f -> %.3f)" % [z0, right.position.z])

	var cam_node := view.get_node_or_null("RightArm/Camcorder") as Node3D
	view.play_photo()
	var raised := false
	for i in 6:
		view._process(DT)
		if cam_node and cam_node.visible and right.position.y > _right_base_y(view):
			raised = true
	fails += _check(raised, "Hazmat-foto",
		"fotograf pozunda kamera kalkti",
		"fotograf animasyonu yok")
	view.set_recording(true)
	view._process(DT)
	fails += _check(cam_node != null and cam_node.visible, "Hazmat-kayit",
		"kayitta kamera gorunur",
		"kayitta kamera yok")
	view.set_recording(false)

	print("SONUC: %s" % ("TUM ANIMASYON TESTLERI GECTI" if fails == 0 else "%d TEST BASARISIZ" % fails))
	get_tree().quit(1 if fails > 0 else 0)


func _check(ok: bool, tag: String, good: String, bad: String) -> int:
	print(("OK  " if ok else "BUG ") + tag + " " + (good if ok else bad))
	return 0 if ok else 1


func _right_base_y(view) -> float:
	return -0.31
