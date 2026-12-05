extends StaticBody3D
## Legacy physical key-placement interaction for scenes that opt into a socket.
## The current front-door exit uses frontKey_picked directly.

@onready var prompt_play = $play6/hover
@onready var key = $"../defaultMaterial"
@onready var need =$"../speech/C1/speech2/2"


func _ready():
	if GameState.is_frontkey_installed:
		key.visible = true
		$CollisionShape3D.queue_free()

func interact():
	if GameState.interaction_locked or GameState.is_frontkey_installed:
		return
	if GameState.frontKey_picked:
		GameState.is_frontkey_installed = true
		key.visible = true
		var shape := get_node_or_null("CollisionShape3D")
		if shape:
			shape.queue_free()
	else:
		need.play("s4")

func show_prompt():
	prompt_play.visible = true

func hide_prompt():
	prompt_play.visible = false
