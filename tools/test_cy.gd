extends Node
##  Code Yellow gorev sisteminin uctan uca testi (headless).
##    godot --headless --path . tools/test_cy.tscn
##  Sozlesme zinciri, oduller, ekipman, foto isini, kayit suresi, EOD ve
##  terminal ac/kapa burada dogrulanir. Basarisizlik varsa cikis kodu 1.

var _fails := 0


func _ready() -> void:
	await get_tree().process_frame
	print("--- sozlesme durumlari ---")
	_check(Objectives.state("cam") == "available", "cam available")
	_check(Objectives.state("data") == "available", "data available")
	_check(Objectives.state("photo_entity") == "locked", "photo_entity locked")

	# Kamera: 3 kurulum, teslim, odul ve acilan zincir
	_check(Objectives.accept("cam"), "accept cam")
	_check(not Objectives.accept("cam"), "cam ikinci kez kabul edilemez")
	Objectives.progress("cam", 1)
	Objectives.progress("cam", 1)
	_check(Objectives.state("cam") == "active", "cam 2/3 hala active")
	Objectives.progress("cam", 1)
	_check(Objectives.state("cam") == "ready", "cam 3/3 ready")
	var r := Objectives.file("cam")
	_check(int(r.get("reward", 0)) == 500, "cam odulu $500")
	_check(GameState.cy_funding == 500, "funding 500")
	_check(Objectives.state("photo_entity") == "available", "photo_entity acildi")
	_check(Objectives.state("photo_objects") == "available", "photo_objects acildi")

	# Ekipman: RDF veri kazancini 1.5x yapar, pil kayit suresini 6 sn'ye indirir
	Objectives.add_funding(2000)
	_check(Objectives.buy("rdf") == "bought", "rdf satin alindi")
	_check(Objectives.buy("rdf") == "owned", "rdf tekrar alinamaz")
	_check(Objectives.buy("battery") == "bought", "battery satin alindi")
	_check(Objectives.buy("lens") == "bought", "lens satin alindi")
	_check(is_equal_approx(Objectives.record_seconds(), 6.0), "kayit suresi 6 sn")

	# Veri: 10 birim -> RDF ile 15
	_check(Objectives.accept("data"), "accept data")
	Objectives.progress("data", 10)
	_check(Objectives.progress_value("data") == 15, "rdf +%50 veri (15)")
	for i in 6:
		Objectives.progress("data", 10)
	_check(Objectives.state("data") == "ready", "data ready (100)")
	r = Objectives.file("data")
	_check(int(r.get("reward", 0)) == 500, "data odulu $500")

	# Bir seviye yukle: foto isini gercek carpisma ile test edilsin
	var l1: Node3D = load("res://assets/Backrooms/level1.tscn").instantiate()
	add_child(l1)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame

	var conv := l1.get_node_or_null("cy_conveyor") as StaticBody3D
	_check(conv != null, "level1 cy_conveyor var")
	_check(conv != null and conv.is_in_group("photo_subject"), "conveyor photo_subject grubunda")
	_check(conv != null and String(conv.get_meta("subject_id", "")) == "conveyor_l1",
		"conveyor subject_id")
	_check(l1.get_node_or_null("cy_data_l1_1") != null, "level1 veri noktasi var")

	_check(Objectives.accept("photo_objects"), "accept photo_objects")
	_aim_at_conveyor(l1)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Objectives._take_photo()
	await get_tree().process_frame
	_check(Objectives.progress_value("photo_objects") == 1, "conveyor fotografi sayildi")
	Objectives.progress("photo_objects", 1, "locker_l1")
	Objectives.progress("photo_objects", 1, "rdd_l1")
	_check(Objectives.state("photo_objects") == "ready", "photo_objects 3/3 ready")
	r = Objectives.file("photo_objects")
	_check(int(r.get("reward", 0)) == 500, "photo_objects odulu $500")
	_check(Objectives.state("employee") == "available", "employee acildi")

	_check(Objectives.accept("photo_entity"), "accept photo_entity")
	Objectives.progress("photo_entity", 1)
	r = Objectives.file("photo_entity")
	_check(int(r.get("reward", 0)) == 750, "photo_entity odulu $750")
	_check(Objectives.state("record") == "available", "record acildi")

	remove_child(l1)
	l1.free()

	# Kayit: Level2 varligi onunde 10 sn (pil ile 6 sn olmali)
	var l2: Node3D = load("res://assets/Backrooms/level2.tscn").instantiate()
	add_child(l2)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	var ent := l2.get_node_or_null("stalker")
	_check(ent != null and ent.is_in_group("photo_subject"), "entity photo_subject grubunda")
	_check(ent != null and String(ent.get_meta("subject_kind", "")) == "entity",
		"entity subject_kind")
	_check(Objectives.accept("record"), "accept record")
	_aim_at_entity(l2)
	Input.action_press("cy_record")
	for i in 24:
		Objectives._update_record(0.5)
		await get_tree().process_frame
		if Objectives.state("record") != "active":
			break
	Input.action_release("cy_record")
	_check(Objectives.state("record") == "ready", "kayit 6 sn'de tamamlandi")
	r = Objectives.file("record")
	_check(int(r.get("reward", 0)) == 1000, "record odulu $1000")

	_check(Objectives.accept("employee"), "accept employee")
	_check(Objectives.progress("employee", 1), "employee ilerledi")
	r = Objectives.file("employee")
	_check(int(r.get("reward", 0)) == 500, "employee odulu $500")

	_check(Objectives.all_filed(), "alti sozlesme de filed")
	var eod := Objectives.end_of_day()
	_check(eod.size() == 4, "EOD dort satir")
	_check(bool(GameState.cy_eod_done), "cy_eod_done yandi")
	_check(Objectives.end_of_day().is_empty(), "EOD ikinci kez oynatilamaz")

	remove_child(l2)
	l2.free()

	# Terminal UI: ac, kapat, oyuncuyu dondur/coz
	var hub: Node3D = load("res://assets/Backrooms/hub.tscn").instantiate()
	add_child(hub)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var term := hub.get_node_or_null("cy_terminal")
	_check(term != null and term.has_method("interact"), "hub terminali etkilesimli")
	if term:
		term.interact()
		await get_tree().process_frame
		_check(bool(term._open), "terminal acildi")
		_check(term._layer.visible, "terminal UI gorunur")
		term._close()
		await get_tree().process_frame
		_check(not bool(term._open), "terminal kapandi")
		_check(not GameState.interaction_locked, "etkilesim kilidi kalkti")
	remove_child(hub)
	hub.free()

	print("--- %s (%d hata) ---" % ["PASS" if _fails == 0 else "FAIL", _fails])
	get_tree().quit(0 if _fails == 0 else 1)


func _aim_at_conveyor(level: Node3D) -> void:
	# cell(1,2) -> (1,3) kuzey; kamera 2.28 m, konveyor ustu ~1.47 m.
	var pl := level.get_node_or_null("Player") as Node3D
	if pl == null:
		return
	pl.global_position = Vector3(-24.0, 0.9, -20.0)
	pl.rotation.y = PI
	var head := pl.get_node_or_null("Head") as Node3D
	if head:
		head.rotation.x = -0.22


func _aim_at_entity(level: Node3D) -> void:
	# cell(9,13) -> dogu; varlik (11,13).
	var pl := level.get_node_or_null("Player") as Node3D
	if pl == null:
		return
	pl.global_position = Vector3(8.0, 0.9, 24.0)
	pl.rotation.y = -PI / 2.0
	var head := pl.get_node_or_null("Head") as Node3D
	if head:
		head.rotation.x = -0.12


func _check(ok: bool, what: String) -> void:
	if ok:
		print("  ok   %s" % what)
	else:
		_fails += 1
		print("  FAIL %s" % what)
