extends Node3D

##  epi_* / garden_* anahtarlari lang.csv'de yaziliydi ama hicbir kod veya sahne
##  referans vermiyordu (G27): oyunun cozum cumleleri hic oynanmiyordu.
##  Menu acilmadan once siyah perde uzerinde geciyorlar.
const EPILOGUE := {
	"letgo": ["epi_1", "garden_1", "garden_2", "epi_a"],
	"holdon": ["epi_1", "garden_1", "garden_2", "epi_b"],
	"leave": ["epi_1", "epi_3"],
}

const EPI_TEX := preload("res://assets/main/epilogue_hotel.res")

var _epi_frame: TextureRect
var _epi_scan: ColorRect


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Wind.stop()
	Comfy.stop()

	# CRT overlay ayari (B5): varsayilan acik, ana menude kapatilabilir.
	var crt := $Buttons/VBoxContainer/crt as CheckButton
	crt.button_pressed = bool(GameState.crt_enabled)
	crt.toggled.connect(_on_crt_toggled)

	var lines := _epilogue_lines()
	if lines.is_empty():
		$CanvasLayer/AnimationPlayer.play("fade_out")
		return

	var line := $Epilogue/Line as Label
	line.add_theme_constant_override("outline_size", 8)
	line.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	$Epilogue.visible = true
	await _show_epilogue_visual()
	for key in lines:
		await Speech.say(line, key)
	await _hide_epilogue_visual()
	$Epilogue.visible = false
	$CanvasLayer/AnimationPlayer.play("fade_out")


func _show_epilogue_visual() -> void:
	var black := $Epilogue/Black as ColorRect
	black.color = Color(0, 0, 0, 0.35)

	_epi_frame = TextureRect.new()
	_epi_frame.name = "Frame"
	_epi_frame.texture = EPI_TEX
	_epi_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_epi_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_epi_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_epi_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_epi_frame.modulate.a = 0.0
	$Epilogue.add_child(_epi_frame)
	$Epilogue.move_child(_epi_frame, 0)

	_epi_scan = ColorRect.new()
	_epi_scan.name = "Scanlines"
	_epi_scan.set_anchors_preset(Control.PRESET_FULL_RECT)
	_epi_scan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
void fragment() {
	float scan = 0.5 + 0.5 * sin(UV.y * 1300.0);
	float band = smoothstep(0.022, 0.0, abs(fract(UV.y - TIME * 0.03) - 0.5));
	float vig = smoothstep(0.95, 0.25, distance(UV, vec2(0.5)));
	float a = scan * 0.09 + band * 0.10 + (1.0 - vig) * 0.20;
	COLOR = vec4(0.0, 0.0, 0.0, a);
}
"""
	mat.shader = sh
	_epi_scan.material = mat
	_epi_scan.modulate.a = 0.0
	$Epilogue.add_child(_epi_scan)
	$Epilogue.move_child(_epi_scan, 2)

	var tw := create_tween()
	tw.tween_property(_epi_frame, "modulate:a", 1.0, 0.10)
	tw.tween_property(_epi_frame, "modulate:a", 0.30, 0.05)
	tw.tween_property(_epi_frame, "modulate:a", 0.72, 0.12)
	tw.tween_property(_epi_frame, "modulate:a", 1.0, 0.08)
	tw.parallel().tween_property(_epi_scan, "modulate:a", 0.9, 0.35)
	await tw.finished


func _hide_epilogue_visual() -> void:
	if _epi_frame == null or _epi_scan == null:
		return
	var tw := create_tween()
	tw.tween_property(_epi_frame, "modulate:a", 0.0, 0.55)
	tw.parallel().tween_property(_epi_scan, "modulate:a", 0.0, 0.55)
	await tw.finished
	_epi_frame.queue_free()
	_epi_scan.queue_free()
	_epi_frame = null
	_epi_scan = null


##  *_done bayraklari ayni oturumda birden fazla son icin true kalabildiginden
##  hangisinin AZ once oynandigi GameState.last_ending'den alinir ve oynatildiktan
##  sonra temizlenir; aksi halde menuye her donuste metin tekrar oynar.
func _epilogue_lines() -> Array[String]:
	var out: Array[String] = []
	var which := String(GameState.last_ending)
	GameState.last_ending = ""
	if EPILOGUE.has(which):
		for k in EPILOGUE[which]:
			out.append(String(k))
	if out.is_empty():
		return out
	# Darkwood kurali: arc'i bitiren oyuncunun kapanisina tek satir eklenir.
	# Dorduncu son acilmaz; mevcut sonun son cumlesi agirlasir.
	if bool(GameState.backrooms_survived):
		out.append("epi_ledger")
	# Code Yellow EOD: mulk kapanir, defter acik kalir (HIKAYE).
	if bool(GameState.cy_eod_done):
		out.append("cy_epi")
	return out


func _on_crt_toggled(on: bool) -> void:
	GameState.set_flag("crt_enabled", on)
