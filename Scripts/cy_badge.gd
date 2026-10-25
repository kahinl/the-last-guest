extends "res://Scripts/inspect_item.gd"
##  Calisan B1-07'nin kayit cihazi (Level 2).
##
##  Uc replik tek bir okumada oynar; cy_badge_1 her zaman duyulur cunku
##  oyuncunun onu bulmasi hikâyenin parçasi. Sozlesme henuz alinmadiysa
##  cihaz yerde kalir ve terminale yonlendirir; boylece gorev acilmadan
##  dusen bir "kurtarma" nesnesi olusmaz.

func interact() -> void:
	if _used:
		return
	_used = true
	hide_prompt()
	var label := _label()
	await Speech.say(label, "cy_badge_1")

	if not Objectives.task_active("employee"):
		await Speech.say(label, "cy_need_contract")
		_used = false
		return

	await Speech.say(label, "cy_badge_2")
	await Speech.say(label, "cy_badge_3")

	GameState.cy_badge_found = true
	Objectives.progress("employee", 1)
	visible = false
	collision_layer = 0
	queue_free()
