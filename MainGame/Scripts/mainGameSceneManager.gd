extends Node2D

func _ready() -> void:
	if gameState.run == null:
		if not gameState.continueRun():
			gameState.newRun()
		
	gameState.run.permanentItems = ["coffeeMachine", "omikuji", "manekineko"]
	gameState.run.consumables = ["coffeeRefill", "coffeeRefill", "coffeeRefill"]
	gameState.run.itemStates["coffeeMachine"] = 0
	gameState.notifyChanged()
	gameState.run.coins = 100
	gameState.run.consumables = ["coffeeRefill", "coffeeRefill", "coffeeRefill", "coffeeRefill", "coffeeRefill"]
	print(gameState.buyItem("coffeeRefill"))   # false (penuh)
	print(gameState.run.coins)                 # 100, nggak berkurang
	gameState.run.consumables.pop_back()
	print(gameState.buyItem("coffeeRefill"))   # true
	print(gameState.run.permanentItems)

func _input(event) -> void:
	if Input.is_action_just_pressed("devNuke"):
		gameState.endRun()
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
