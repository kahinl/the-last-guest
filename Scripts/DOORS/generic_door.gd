extends StaticBody3D
## Genel kapi (kapi_sablonu.gd deseninin Speech'li hali).
## Cat kati gidis-donus ve benzeri yeni kapi ihtiyacini tek dosyadan karsilar.
## Inspector: target_scene, spawn_name, required_flags (virgulle), need_key.

@export_file("*.tscn") var target_scene: String = ""
@export var spawn_name: String = "default"
@export var required_flags: String = ""
@export var need_key: String = "hallWay_need1"
@export var label_path: NodePath = NodePath("../extraSpeech/line")
@export var prompt_path: NodePath = NodePath("play1/hover")

const DOOR_OPEN := preload("res://assets/backrooms/audio/CY_DoorOpen1.ogg.res")

var _opening := false
var _sfx: AudioStreamPlayer3D


func _ready() -> void:
	_sfx = AudioStreamPlayer3D.new()
	_sfx.stream = DOOR_OPEN
	_sfx.volume_db = -6.0
	_sfx.max_distance = 20.0
	add_child(_sfx)


func interact() -> void:
	if not Input.is_action_just_pressed("ui_accept"):
		return

	if _opening:
		return
	if _flags_ok():
		_opening = true
		await _swing_open()
		FadeLayer.fade_and_change_scene(target_scene, spawn_name)
		return

	await Speech.say(get_node_or_null(label_path) as Label, need_key)


func _swing_open() -> void:
	var mesh: MeshInstance3D = null
	for c in get_children():
		if c is MeshInstance3D:
			mesh = c
			break
	if _sfx:
		_sfx.play()
	if mesh == null:
		await get_tree().create_timer(0.18).timeout
		return
	var aabb := mesh.get_aabb()
	var pivot := Node3D.new()
	pivot.name = "AnimHinge"
	add_child(pivot)
	pivot.position = mesh.position + Vector3(aabb.position.x, 0.0, 0.0)
	var gt := mesh.global_transform
	mesh.reparent(pivot, true)
	mesh.global_transform = gt
	var tw := create_tween()
	tw.tween_property(pivot, "rotation:y", -1.45, 0.34) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished


func _flags_ok() -> bool:
	if required_flags.strip_edges() == "":
		return true
	for f in required_flags.split(","):
		if not bool(GameState.get(f.strip_edges())):
			return false
	return true


func show_prompt() -> void:
	var p := get_node_or_null(prompt_path)
	if p:
		p.visible = true


func hide_prompt() -> void:
	var p := get_node_or_null(prompt_path)
	if p:
		p.visible = false
