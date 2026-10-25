extends StaticBody3D
## Genel inceleme / toplama nesnesi. Yeni icerigin tamami bunu kullanir.
## Inspector'dan doldur: flag_name, speech_key, label_path.
## destroy_on_pick = true ise alininca yok olur (kus, kaset, gunluk sayfasi...).
## counter_name/counter_target/reward_key ucuncu kusta G18 odulunu tetikler.

const StoryHints = preload("res://Scripts/story_hints.gd")

@export var flag_name: String = ""
@export var speech_key: String = ""
@export var second_flag: String = ""
@export var second_key: String = ""
@export var label_path: NodePath = NodePath("../extraSpeech/line")
@export var prompt_path: NodePath = NodePath("play1/hover")
@export var destroy_on_pick: bool = false
@export var requires_flag: String = ""
@export var requires_value: bool = true
@export var counter_name: String = ""
@export var counter_target: int = 0
@export var reward_key: String = ""
@export var reward_flag: String = ""
@export var add_sanity: int = 0
##  Oyuncu daha once olmusse ilk okumada bu anahtar oynanir (hub defteri:
##  "sayfa eskisinden uzun"). Bos ise davranis degismez.
@export var death_key: String = ""
##  Code Yellow gorev bagi: dolu ise nesne yalnizca ilgili sozlesme AKTIFKEN
##  tuketilir ve okuma sonunda Objectives.progress() cagrilir. Boylece gorev
##  alinmadan kamera/veri toplanip kaybolmaz.
@export var task_id: String = ""
@export var task_amount: int = 1
@export var task_unique: String = ""

var _used := false


func _ready() -> void:
	if destroy_on_pick and flag_name != "" and GameState.flag(flag_name):
		queue_free()
		return
	if requires_flag != "":
		# kosul sahne icinde sonradan saglanabilir (tape1 oynatilinca tape02'nin
		# gorunmesi gibi); flag_set bunu yazildigi anda bildiriyor, yoklama yok.
		GameState.flag_set.connect(_on_game_state_flag_set)
	_apply_visibility()


func _on_game_state_flag_set(name: String, _value: Variant) -> void:
	if name == requires_flag:
		_apply_visibility()


func _requirements_ok() -> bool:
	return requires_flag == "" or GameState.flag(requires_flag) == requires_value


func _apply_visibility() -> void:
	var ok := _requirements_ok()
	visible = ok
	collision_layer = 1 if ok else 0


func interact() -> void:
	if _used:
		return

	#  Gorev nesnesi: sozlesme yoksa/dolduysa tuketme, oyuncuyu terminale yolla.
	if task_id != "":
		if Objectives.task_ready(task_id) or Objectives.is_filed(task_id):
			_used = true
			hide_prompt()
			await Speech.say(_label(), "cy_no_order")
			_used = false
			return
		if not Objectives.task_active(task_id):
			_used = true
			hide_prompt()
			await Speech.say(_label(), "cy_need_contract")
			_used = false
			return

	var key := speech_key
	if death_key != "" and int(GameState.deaths) > 0:
		key = death_key
	var flag := flag_name

	# Ikinci asamali inceleme: ayna (bath_2 -> symptom_2) gibi
	if flag != "" and GameState.flag(flag) and second_key != "":
		if second_flag != "" and GameState.flag(second_flag):
			return
		key = second_key
		flag = second_flag
	elif flag != "" and GameState.flag(flag):
		return

	# Konusma boyunca kilit; iki asamali incelemelerde ikinci tur icin tekrar acilir
	_used = true
	if flag != "":
		GameState.set_flag(flag, true)
	if add_sanity != 0:
		GameState.sanity = clampi(int(GameState.sanity) + add_sanity, 0, 100)

	hide_prompt()
	if destroy_on_pick:
		visible = false
		collision_layer = 0

	await Speech.say(_label(), key)

	if task_id != "":
		Objectives.progress(task_id, task_amount, task_unique)

	if counter_name != "":
		var total: int = int(GameState.get(counter_name)) + 1
		GameState.set_flag(counter_name, total)
		if counter_target > 0 and total >= counter_target and reward_key != "":
			if reward_flag == "" or not bool(GameState.get(reward_flag)):
				if reward_flag != "":
					GameState.set_flag(reward_flag, true)
				var rl := _label()
				if rl:
					await get_tree().create_timer(0.9).timeout
					await Speech.say(rl, reward_key)

	await _maybe_story_hint(flag_name)

	_used = false

	if destroy_on_pick:
		queue_free()


## G24-G26: bazi inceleme nesneleri okununca siradaki hikâye ipucunu verir.
func _maybe_story_hint(source_flag: String) -> void:
	var hint := StoryHints.next_hint(source_flag)
	if hint == "":
		return
	var label := _label()
	if label == null:
		return
	StoryHints.mark_played(hint)
	await Speech.say(label, hint)


func _label() -> Label:
	return get_node_or_null(label_path) as Label


func show_prompt() -> void:
	var p := get_node_or_null(prompt_path)
	if p:
		p.visible = true


func hide_prompt() -> void:
	var p := get_node_or_null(prompt_path)
	if p:
		p.visible = false
