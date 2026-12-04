extends Node2D

func _ready() -> void:
	if gameState.run == null:
		gameState.newRun()
	else:
		gameState.continueRun()
	
	gameState.run.activeEffects = [{"id": "extraTime", "daysLeft": 2}]
	gameState.endDay()
	print(gameState.run.activeEffects)  # daysLeft 1
	gameState.endDay()
	print(gameState.run.activeEffects)  # []

func _input(event) -> void:
	if Input.is_action_just_pressed("devNuke"):
		gameState.endRun()
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
