extends Node
## L1 korku sahneleri testi: karartma/siluet ve arkadan nefes tetikleri.

class FakePlayer:
	extends CharacterBody3D


func _ready() -> void:
	await get_tree().process_frame
	GameState.l1_blackout_seen = false
	GameState.l1_breath_seen = false
	var fails := 0
	var scare: Node3D = (load("res://Scripts/l1_scares.gd") as GDScript).new()
	get_tree().root.add_child(scare)
	await get_tree().process_frame

	var p := FakePlayer.new()
	p.name = "Player"
	var cs := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 0.5
	cs.shape = sp
	p.add_child(cs)
	get_tree().root.add_child(p)
	p.global_position = Vector3(4, 0.9, 8)
	for i in 10:
		await get_tree().physics_frame
	fails += _check(bool(GameState.get("l1_blackout_seen")), "SCARE-karartma-tetik",
		"karartma bolgesi tetiklendi", "karartma tetiklenmedi")

	await get_tree().create_timer(0.95).timeout
	var sil := scare.get_node_or_null("BlackoutSilhouette")
	fails += _check(sil != null, "SCARE-siluet",
		"uzak ucta siluet belirdi", "siluet olusmadi")
	var dark := 0
	for l in scare.find_children("*", "OmniLight3D", true, false):
		if (l as OmniLight3D).light_energy < 0.05:
			dark += 1
	fails += _check(dark >= 3, "SCARE-karartma",
		"koridor isiklari sondu (%d)" % dark, "isiklar sonmedi")

	await get_tree().create_timer(3.6).timeout
	fails += _check(scare.get_node_or_null("BlackoutSilhouette") == null, "SCARE-siluet-kayip",
		"siluet kayboldu", "siluet kalmis")
	var lit := 0
	for l in scare.find_children("*", "OmniLight3D", true, false):
		if (l as OmniLight3D).light_energy > 0.2:
			lit += 1
	fails += _check(lit >= 3, "SCARE-isik-donus",
		"isiklar kismen geri geldi (%d)" % lit, "isiklar geri gelmedi")

	p.global_position = Vector3(8, 0.9, 24)
	for i in 10:
		await get_tree().physics_frame
	fails += _check(bool(GameState.get("l1_breath_seen")), "SCARE-nefes-tetik",
		"nefes bolgesi tetiklendi", "nefes tetiklenmedi")
	await get_tree().create_timer(0.8).timeout
	fails += _check(scare.get_node_or_null("BehindBreath") != null, "SCARE-nefes",
		"arkadan nefes sesi caliyor", "nefes sesi yok")
	await get_tree().create_timer(3.2).timeout
	fails += _check(scare.get_node_or_null("BehindBreath") == null, "SCARE-nefes-bitti",
		"nefes sesi temizlendi", "nefes sesi takili")

	print("SONUC: %s" % ("L1 KORKU TESTLERI GECTI" if fails == 0 else "%d TEST BASARISIZ" % fails))
	get_tree().quit(1 if fails > 0 else 0)


func _check(ok: bool, tag: String, good: String, bad: String) -> int:
	print(("OK  " if ok else "BUG ") + tag + " " + (good if ok else bad))
	return 0 if ok else 1
