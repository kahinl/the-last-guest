extends StaticBody3D
## SON C - front door. Finding the key enables the exit and forest epilogue.

@onready var prompt_play = $play1/hover
@onready var line = $"../extraSpeech/line"


func interact() -> void:
	if not Input.is_action_just_pressed("ui_accept") or GameState.interaction_locked:
		return

	if GameState.ending_leave_done:
		return

	if not GameState.frontKey_picked:
		await Speech.say(line, "hallWay_need1")
		return

	GameState.interaction_locked = true
	GameState.ending_leave_done = true
	GameState.last_ending = "leave"
	FadeLayer.fade_and_change_scene("res://assets/main/main.tscn", "default")


func show_prompt() -> void:
	prompt_play.visible = true


func hide_prompt() -> void:
	prompt_play.visible = false
