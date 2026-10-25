extends Node
## G24-G26 + hikâye propları testi:
##  - 8 ipucunun sıra/atlama tablosu
##  - G13 placeholder'larının gizlenmesi ve gerçek prop çocuklarının eklenmesi
##  - Happy Kitchen demliğinin yer tutucudan değiştirilmesi
## Kullanım: godot --headless --path . res://tools/test_story.tscn

const StoryPropsScript = preload("res://Scripts/story_props.gd")
const StoryHintsScript = preload("res://Scripts/story_hints.gd")

const SCENES := [
	"res://assets/House/Floor1/storageRoom.tscn",
	"res://assets/House/Floor1/kitchen.tscn",
	"res://assets/House/Floor1/floor1hallWay.tscn",
	"res://assets/House/Floor2/Library/Library.tscn",
	"res://assets/House/Floor2/Bathroom/bathroom.tscn",
	"res://assets/House/Floor2/Bedrooms/room2.tscn",
	"res://assets/House/Floor2/Bedrooms/room3.tscn",
	"res://assets/House/Floor2/hallWay/hallWay.tscn",
	"res://assets/House/Floor2/attic.tscn",
]

var _fails := 0


func _ready() -> void:
	await get_tree().process_frame
	_test_hints()
	for path in SCENES:
		await _test_scene(path)
	await _test_dream()
	if _fails == 0:
		print("STORY PASS")
		get_tree().quit(0)
	else:
		print("STORY FAIL (%d)" % _fails)
		get_tree().quit(1)


func _test_hints() -> void:
	_clear_hint_flags()
	var tests := [
		["journal_01_read", "journal_hint_2", "journal_02_read"],
		["journal_02_read", "journal_hint_3", "journal_03_read"],
		["journal_03_read", "journal_hint_4", "journal_04_read"],
		["journal_04_read", "journal_hint_5", "journal_05_read"],
		["journal_05_read", "journal_hint_tapes", "tape2_picked"],
		["bath_mirror_seen", "bath_syringe_hint", "syringe_found"],
		["gift_bird_found", "hint_room3", "journal_05_read"],
		["symptom3_done", "hint_syringe_missing", "syringe_found"],
	]
	for t in tests:
		var source: String = t[0]
		var key: String = t[1]
		var skip: String = t[2]
		_clear_hint_flags()
		GameState.story_hints_seen.clear()
		GameState.set(source, true)
		_expect(StoryHintsScript.next_hint(source) == key, "hint %s -> %s" % [source, key])
		StoryHintsScript.mark_played(key)
		_expect(StoryHintsScript.next_hint(source) == "", "hint %s tekrar etmemeli" % key)
		_clear_hint_flags()
		GameState.story_hints_seen.clear()
		GameState.set(source, true)
		GameState.set(skip, true)
		_expect(StoryHintsScript.next_hint(source) == "", "hint %s skip=%s" % [key, skip])
	_clear_hint_flags()
	GameState.story_hints_seen.clear()


func _clear_hint_flags() -> void:
	GameState.journal_01_read = false
	GameState.journal_02_read = false
	GameState.journal_03_read = false
	GameState.journal_04_read = false
	GameState.journal_05_read = false
	GameState.tape2_picked = false
	GameState.syringe_found = false
	GameState.bath_mirror_seen = false
	GameState.gift_bird_found = false
	GameState.symptom3_done = false


func _test_scene(path: String) -> void:
	var packed := load(path) as PackedScene
	if packed == null:
		_expect(false, "scene yuklenemedi: %s" % path)
		return
	var inst := packed.instantiate()
	add_child(inst)
	await get_tree().process_frame
	await get_tree().process_frame
	get_node("/root/StoryProps").dress_scene(inst)
	await get_tree().process_frame
	var found := 0
	for node_name in StoryPropsScript.PROPS:
		var node := inst.get_node_or_null(node_name) as Node3D
		if node == null:
			continue
		found += 1
		var kind: String = StoryPropsScript.PROPS[node_name]
		var placeholder_hidden := true
		for child in node.get_children():
			if child is MeshInstance3D and (child as MeshInstance3D).visible:
				placeholder_hidden = false
		_expect(placeholder_hidden, "%s/%s placeholder gizli" % [path.get_file(), node_name])
		if kind != "hide":
			_expect(node.has_node("StoryProp"), "%s/%s StoryProp var" % [path.get_file(), node_name])
	_expect(found > 0, "%s hikâye düğümü bulundu (%d)" % [path.get_file(), found])
	inst.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _test_dream() -> void:
	var packed := load("res://assets/Dream/dream_HappyKitchen.tscn") as PackedScene
	if packed == null:
		_expect(false, "dream yuklenemedi")
		return
	var inst := packed.instantiate()
	add_child(inst)
	await get_tree().process_frame
	await get_tree().process_frame
	get_node("/root/StoryProps").dress_scene(inst)
	await get_tree().process_frame
	var pot := inst.get_node_or_null("teaPUT") as Node3D
	_expect(pot != null and not pot.visible, "dream teaPUT gizli")
	_expect(inst.has_node("StoryPropTeapot"), "dream StoryPropTeapot var")
	inst.queue_free()
	await get_tree().process_frame


func _expect(ok: bool, label: String) -> void:
	if ok:
		print("  OK  ", label)
	else:
		_fails += 1
		print("  FAIL ", label)
