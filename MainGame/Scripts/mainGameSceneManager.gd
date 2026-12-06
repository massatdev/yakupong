extends Node2D

func _ready() -> void:
	if gameState.run == null:
		if not gameState.continueRun():
			gameState.newRun()
		
	gameState.run.permanentItems = ["coffeeMachine", "omikuji", "manekineko"]
	gameState.run.coins = 5
	gameState.run.credits = 120
	gameState.notifyChanged()
	
func _input(event) -> void:
	if Input.is_action_just_pressed("devNuke"):
		gameState.endRun()
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
