extends Node2D

@onready var video: VideoStreamPlayer = $AnimPlayer/GameOver
@onready var vignette: ColorRect = $CanvasLayer/Vignette
@onready var endingVideo: VideoStreamPlayer = $AnimPlayer/Ending
@export_file("*.tscn") var endingNextScene := ""

func _ready() -> void:
	if gameState.run == null:
		if not gameState.continueRun():
			gameState.newRun()
	
	audio.setAmbient(true)
	gameState.gameOverTriggered.connect(onGameOver)
	gameState.endingTriggered.connect(onEnding)

func _input(event) -> void:
	if Input.is_action_just_pressed("devNuke"):
		gameState.endRun()
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)

func onGameOver() -> void:
	vignette.closeToBlack(2.5)
	await vignette.closed
	video.visible = true
	audio.stopBreathing()
	audio.play("deathBell")
	video.play()
	video.play()
	await video.finished
	get_tree().change_scene_to_file("res://GameOver/Scenes/gameOver.tscn")

func _exit_tree() -> void:
	audio.setAmbient(false)

func onEnding() -> void:
	vignette.closeToBlack(1.5)
	await vignette.closed
	audio.stopBreathing()
	endingVideo.visible = true
	endingVideo.play()
	await endingVideo.finished
	gameState.endRun()
	if endingNextScene.is_empty():
		push_warning("endingNextScene belum di-set di Inspector!")
		return
	get_tree().change_scene_to_file(endingNextScene)
