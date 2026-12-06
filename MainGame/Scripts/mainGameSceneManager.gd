extends Node2D

func _ready() -> void:
	if gameState.run == null:
		if not gameState.continueRun():
			gameState.newRun()
	
	gameState.gameOverTriggered.connect(onGameOver)
	
	
	gameState.run.permanentItems = ["coffeeMachine", "omikuji", "manekineko"]
	gameState.run.coins = 5
	gameState.run.credits = 120
	gameState.notifyChanged()
	
func _input(event) -> void:
	if Input.is_action_just_pressed("devNuke"):
		gameState.endRun()
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)

func onGameOver() -> void:
	# mainkan animasi game over yang sudah kamu bikin
	# $AnimationPlayer.play("gameOver")
	# await $AnimationPlayer.animation_finished
	get_tree().change_scene_to_file("res://scenes/gameOver.tscn")   # sesuaikan path
