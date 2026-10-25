extends Node3D

const SERVICE_FLOOR := preload("res://Scripts/basement_service_floor.gd")

@onready var black = $FadeLayer/AnimationPlayer
@onready var Reset2 = $AnimationPlayer
@onready var pistol = $AnimationPlayer2  
@onready var wall1 = $wall1/CollisionShape3D
@onready var wall2 = $wall2/CollisionShape3D
@onready var wall3 = $wall3/CollisionShape3D

func _ready() -> void:
	black.play("fade_in")
	black.advance(10.0)
	Wind.play()
	Comfy.play()


	GameState.pistol_picked = false
	
	wall1.disabled = true
	wall2.disabled = true
	wall3.disabled = true

	# Syrine (siringa) GLB'sinin dev PlaceholderBox'u odaya gri bir duvar
	# gibi giriyor; yalnizca bu yedek kutu gizlenir.
	var syringe_box := get_node_or_null("Basement/Syrine/PlaceholderBox") as MeshInstance3D
	if syringe_box:
		syringe_box.visible = false
	# Ayni sekilde eski "Boxes" grubunun yer tutucu kutusu yeni siletenin
	# icinden cikiyor.
	var boxes_box := get_node_or_null("Basement/Boxes/PlaceholderBox") as MeshInstance3D
	if boxes_box:
		boxes_box.visible = false

	# Servis kati dekoru ve abi izlerinin yeni yerlesimi (G28). Karsilasma
	# dugumleri yerinde kalir; yalnizca gorsel mekan ve iz konumlari degisir.
	if not has_node("ServiceFloor"):
		var service := SERVICE_FLOOR.new()
		service.name = "ServiceFloor"
		add_child(service)
	
	if GameState.Reset2:
		GameState.can_pick_pistol = true
		
		if pistol:
			pistol.play("pi")
		$Glitch.visible = true
		
		# G28: izler ve servis kapisi artik bolmenin guneyinde. Gizli
		# wall1/2/3 bariyerleri Reset2 sonrasi da kapali kalmali; aksi
		# halde kutu/kapi erisilemez olur.
		wall1.disabled = true
		wall2.disabled = true
		wall3.disabled = true

		Reset2.play("Reset2")
		black.play("fade_out")
		
		await black.animation_finished
		
		var player = get_tree().current_scene.find_child("Player", true, false)
		if player:
			player.freeze()
				
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	
		await Reset2.animation_finished
		
		Reset2.play("Reset3")
	
		if player:
			player.unfreeze()
				
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

		# Ilk berrak ruya ani (G11)
		if not GameState.lucid1_done:
			GameState.lucid1_done = true
			Speech.say(get_node_or_null("extraSpeech/line") as Label, "lucid_1")

		# Ruya duvari inceltti: Backrooms'a gecis artik hazir (kolay giris)
		GameState.box_seen = true
		GameState.Reset2 = false
		Speech.say(get_node_or_null("extraSpeech/line") as Label, "wall_thin")
	else:
		black.play("fade_out")
		# Olum/geri donus yeniden yuklemelerinde tabanca masada kalmali;
		# aksi halde "pi" animasyonu hic calismadan tabanca zeminin altinda kalir
		if GameState.can_pick_pistol:
			$Pistol.position = Vector3(1.832, 0.07, 3.876)
		if GameState.backrooms_survived and not GameState.wall_thin_seen:
			GameState.wall_thin_seen = true
			Speech.say(get_node_or_null("extraSpeech/line") as Label, "under_it")
		
	GameState.flashlight_on = false
	GameState.flashpicked = false
