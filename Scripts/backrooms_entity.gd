extends Node3D
## Backrooms varligi — ARTIK KOVALAMIYOR, SESI TAKIP EDIYOR.
##
## Duvara kazinmis kural (level2_help: "IT FOLLOWS THE SOUND YOU MAKE. BE
## STILL.") eskiden yalandi: Trigger'a giren oyuncuya kilitlenip kosuyordu ve
## varlik 2.6 m/s > oyuncu 2.2 m/s oldugu icin bir kere tetiklenince kurtulus
## yoktu (fanlarin "asiri kullanilmis" dedigi kovala → jumpscare → olum dongusu
## + kazanimi olmayan bir karsilasma).
##
## Simdi kural gercek: hareket ettigin surece yaklasir, DURDUGUN ANDA oldugu
## yerde kalir ve bir kac saniye sonra geri cekilir. Kacmak icgudusu olum,
## durmak icgudusu hayattir.
##
## Sahnedeki "entity" dugumune asilir; cocuklar Body/Trigger/Scare/Growl/Scream.

const ATTACK_DUR := 0.55
const STEP_A := preload("res://assets/backrooms/audio/CY_FootStep1.ogg.res")
const STEP_B := preload("res://assets/backrooms/audio/CY_FootStep2.ogg.res")
const BREATH := preload("res://assets/backrooms/audio/far_breathing.ogg.res")
const ATTACK_L1 := preload("res://assets/backrooms/audio/Mutant_Growl_01.ogg.res")
const ATTACK_L2 := preload("res://assets/backrooms/audio/CY_MonsterScream1.ogg.res")

@export var chase_speed: float = 2.6
##  Uyaniş icin gereken dikkat birikimi.
@export var wake_alert: float = 0.5
##  Sesin dikkati yukseltme / sessizligin sondurme hizi.
@export var alert_gain: float = 0.5
@export var alert_decay: float = 0.35
##  Oyuncu bu kadar sure tam sessiz kalirsa varlik ilgilenmeyi birakir.
@export var give_up_time: float = 3.0
@export var catch_radius: float = 1.2
@export var despawn_radius: float = 24.0
##  Animasyon profili: 0 = Lifeform1 (dik), 1 = Lifeform2 (crawler varyanti).
@export var anim_profile: int = 0
##  Gorsel atak lungesi; oyuncuyu yakalamaz, yalnizca tehdit jesti.
@export var attack_range: float = 2.6
@export var attack_cooldown: float = 2.4
@export var lunge_distance: float = 0.42
@export var body_path: NodePath = NodePath("AnimPivot/LungePivot/Body")
@export var anim_pivot_path: NodePath = NodePath("AnimPivot")
@export var lunge_pivot_path: NodePath = NodePath("AnimPivot/LungePivot")
@export var trigger_path: NodePath = NodePath("Trigger")
@export var scare_root_path: NodePath = NodePath("Scare")
@export var scare_path: NodePath = NodePath("Scare/Black/Tex")
@export var growl_path: NodePath = NodePath("Growl")
@export var scream_path: NodePath = NodePath("Scream")

var _player: Node3D = null
var _state := 0          # 0 uyuyor, 1 sesi takip ediyor, 2 yakaladi
var _alert := 0.0
var _quiet := 0.0
var _in_zone := false
var _body: MeshInstance3D
var _anim_pivot: Node3D
var _lunge_pivot: Node3D
var _scare: Control
var _scare_root: CanvasLayer
var _idle_t := 0.0
var _step_t := 0.0
var _move_smoothed := 0.0
var _attack_t := 0.0
var _attack_cd := 0.0
var _footstep: AudioStreamPlayer3D
var _breath: AudioStreamPlayer3D
var _attack_sfx: AudioStreamPlayer3D
var _step_phase := 0
var _foot_alt := false


func _ready() -> void:
	add_to_group("photo_subject")
	set_meta("subject_kind", "entity")
	_body = get_node_or_null(body_path) as MeshInstance3D
	_anim_pivot = get_node_or_null(anim_pivot_path) as Node3D
	_lunge_pivot = get_node_or_null(lunge_pivot_path) as Node3D
	_setup_audio()
	_scare = get_node_or_null(scare_path) as Control
	_scare_root = get_node_or_null(scare_root_path) as CanvasLayer
	if _body:
		_body.visible = false
	if _scare_root:
		_scare_root.visible = false
	if _scare:
		_scare.modulate.a = 0.0
	var trig := get_node_or_null(trigger_path) as Area3D
	if trig:
		trig.body_entered.connect(_on_zone_entered)
		trig.body_exited.connect(_on_zone_exited)
	set_process(false)


func _player_node() -> Node3D:
	if _player and is_instance_valid(_player):
		return _player
	_player = get_tree().current_scene.find_child("Player", true, false) as Node3D
	return _player


##  Trigger artik kovalamacayi BASLATMIYOR; bölgeye girildigini söylüyor,
##  uyanma yalnizca ses birikince oluyor.
func _on_zone_entered(body: Node3D) -> void:
	if body.name != "Player":
		return
	_in_zone = true
	_player = body
	set_process(true)


func _on_zone_exited(body: Node3D) -> void:
	if body.name == "Player":
		_in_zone = false


func _process(delta: float) -> void:
	var p := _player_node()
	if p == null:
		return
	var to := p.global_position - global_position
	to.y = 0.0
	var dist := to.length()
	if dist > despawn_radius:
		_sleep()
		return

	var nz := float(p.get("noise")) if p.get("noise") != null else 0.0
	if nz > 0.04:
		_alert += alert_gain * nz * delta
		_quiet = 0.0
	else:
		_alert = maxf(0.0, _alert - alert_decay * delta)
		_quiet += delta

	if _state == 0:
		if _alert >= wake_alert:
			_wake()
		elif not _in_zone and _alert <= 0.01:
			set_process(false)
		return

	if _quiet >= give_up_time:
		_sleep()
		return

	#  Hiz dogrudan sese bagli: oyuncu durursa varlik da oldugu yerde kalir.
	var moved := false
	if nz > 0.02 and dist > catch_radius * 0.5:
		var move_dir := to.normalized()
		var burst := 1.0
		if anim_profile == 1:
			var side := Vector3(-move_dir.z, 0.0, move_dir.x)
			move_dir = (move_dir + side * sin(_idle_t * 2.7) * 0.65).normalized()
			burst = 1.0 + 0.22 * sin(_idle_t * 3.4)
		global_position += move_dir * chase_speed * burst * minf(nz * 1.6, 1.0) * delta
		look_at(Vector3(p.global_position.x, global_position.y, p.global_position.z), Vector3.UP)
		moved = true
	_update_anim(delta, moved, dist)
	if dist < catch_radius:
		_catch(p)


func _setup_audio() -> void:
	_footstep = AudioStreamPlayer3D.new()
	_footstep.name = "Footstep"
	_footstep.volume_db = -8.0
	_footstep.max_distance = 16.0
	_footstep.unit_size = 4.0
	add_child(_footstep)

	_breath = AudioStreamPlayer3D.new()
	_breath.name = "Breath"
	_breath.volume_db = -20.0
	_breath.max_distance = 15.0
	_breath.unit_size = 5.0
	var bstream: AudioStream = BREATH
	if bstream is AudioStreamOggVorbis:
		var ogg := (bstream as AudioStreamOggVorbis).duplicate() as AudioStreamOggVorbis
		ogg.loop = true
		bstream = ogg
	else:
		_breath.finished.connect(_on_breath_finished)
	_breath.stream = bstream
	if anim_profile == 1:
		_breath.pitch_scale = 1.15
	add_child(_breath)

	_attack_sfx = AudioStreamPlayer3D.new()
	_attack_sfx.name = "AttackSfx"
	_attack_sfx.volume_db = -5.0
	_attack_sfx.max_distance = 22.0
	_attack_sfx.unit_size = 6.0
	_attack_sfx.stream = ATTACK_L1 if anim_profile == 0 else ATTACK_L2
	_attack_sfx.pitch_scale = 1.0 if anim_profile == 0 else 1.15
	add_child(_attack_sfx)


func _on_breath_finished() -> void:
	if _state == 1 and _breath:
		_breath.play()


func _play_step() -> void:
	if _footstep == null:
		return
	_foot_alt = not _foot_alt
	_footstep.stream = STEP_A if _foot_alt else STEP_B
	_footstep.pitch_scale = (1.0 if anim_profile == 0 else 1.18) * (0.94 + 0.06 * sin(_step_t))
	_footstep.volume_db = -8.0 if anim_profile == 0 else -11.0
	_footstep.play()


##  Govdeyi sallandirmadan/yerinden oynatmadan gorsel animasyon uygular; kok
##  hareketi ve yakalama yaricapi degismez.
func _update_anim(delta: float, moving: bool, dist: float) -> void:
	if _anim_pivot == null or _lunge_pivot == null:
		return

	_attack_cd = maxf(0.0, _attack_cd - delta)
	_move_smoothed = lerpf(_move_smoothed, 1.0 if moving else 0.0, minf(1.0, delta * 5.0))
	_idle_t += delta
	var step_hz := 9.0 if anim_profile == 0 else 12.0
	_step_t += delta * step_hz * _move_smoothed
	var profile := 1.0 if anim_profile == 0 else 1.5
	var step := sin(_step_t)
	var bob := absf(step) * 0.03 * profile * _move_smoothed + sin(_idle_t * 1.5) * 0.006
	var sway := step * 0.035 * profile * _move_smoothed
	_anim_pivot.position = Vector3(sway * 0.5, bob, 0.0)
	_anim_pivot.rotation = Vector3(-0.11 * profile * _move_smoothed, sway * 0.9,
		step * 0.03 * profile * _move_smoothed)
	var breathe := sin(_idle_t * 1.2) * 0.008
	_anim_pivot.scale = Vector3(1.0 + breathe, 1.0 - breathe * 0.7, 1.0 + breathe)

	if moving:
		var phase := int(floor(_step_t / PI))
		if phase != _step_phase:
			_step_phase = phase
			_play_step()
	else:
		_step_phase = int(floor(_step_t / PI))
	if _breath:
		var prox := clampf(1.0 - dist / 16.0, 0.0, 1.0)
		_breath.volume_db = lerpf(-24.0, -10.0, prox)

	if moving and dist < attack_range and _attack_cd <= 0.0 and _attack_t <= 0.0:
		_attack_t = ATTACK_DUR
		_attack_cd = attack_cooldown
		if _attack_sfx and not _attack_sfx.playing:
			_attack_sfx.play()
	if _attack_t > 0.0:
		_attack_t = maxf(0.0, _attack_t - delta)
		var k := sin((1.0 - _attack_t / ATTACK_DUR) * PI)
		_lunge_pivot.position = Vector3(0.0, 0.05 * k, -lunge_distance * k)
		_lunge_pivot.rotation = Vector3(-0.35 * k * profile, 0.0, 0.0)
		_lunge_pivot.scale = Vector3(1.0 + 0.07 * k, 1.0 - 0.05 * k, 1.0 + 0.1 * k)
	else:
		_reset_lunge()


func _reset_lunge() -> void:
	if _lunge_pivot == null:
		return
	_lunge_pivot.position = Vector3.ZERO
	_lunge_pivot.rotation = Vector3.ZERO
	_lunge_pivot.scale = Vector3.ONE


func _reset_anim() -> void:
	_idle_t = 0.0
	_step_t = 0.0
	_step_phase = 0
	_move_smoothed = 0.0
	_attack_t = 0.0
	_attack_cd = 0.0
	if _footstep:
		_footstep.stop()
	if _anim_pivot:
		_anim_pivot.position = Vector3.ZERO
		_anim_pivot.rotation = Vector3.ZERO
		_anim_pivot.scale = Vector3.ONE
	_reset_lunge()


func _wake() -> void:
	_state = 1
	_reset_anim()
	if _body:
		_body.visible = true
	var g := get_node_or_null(growl_path) as AudioStreamPlayer3D
	if g and not g.playing:
		g.play()
	if _breath and not _breath.playing:
		_breath.play()


func _sleep() -> void:
	_state = 0
	_alert = 0.0
	_quiet = 0.0
	set_process(false)
	_reset_anim()
	if _body:
		_body.visible = false
	if _breath:
		_breath.stop()
	if _attack_sfx:
		_attack_sfx.stop()
	var g := get_node_or_null(growl_path) as AudioStreamPlayer3D
	if g:
		g.stop()


func _catch(p: Node3D) -> void:
	if _state == 2:
		return
	_state = 2
	set_process(false)
	if _footstep:
		_footstep.stop()
	if _breath:
		_breath.stop()
	if _attack_sfx:
		_attack_sfx.stop()
	if p.has_method("freeze"):
		p.freeze()
	var s := get_node_or_null(scream_path)
	if s:
		s.play()
	if _scare_root:
		_scare_root.visible = true
	if _scare:
		var tw := _scare.create_tween()
		tw.tween_property(_scare, "modulate:a", 1.0, 0.12)
	await get_tree().create_timer(1.7).timeout
	GameState.sanity = maxf(0.0, float(GameState.sanity) - 35.0)
	GameState.deaths += 1
	get_tree().reload_current_scene()
