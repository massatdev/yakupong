extends Area2D

@export var vignette: ColorRect
@export var dayVideo: VideoStreamPlayer
var busy := false

func _ready() -> void:
	input_event.connect(onInputEvent)

func onInputEvent(_viewport, event, _shapeIdx) -> void:
	if gameState.inputLocked or not event.is_action_pressed("click"):
		return
	if gameState.isEndingUnlocked():
		gameState.say("It tells me I'm no longer welcome to sleep here")
		return
	
	gameState.setInputLocked(true)
	
	dayVideo.modulate.a = 0.0
	dayVideo.visible = true
	dayVideo.paused = true
	audio.play("yawn")
	dayVideo.play()           # decoder mulai, tapi ditahan
	await get_tree().process_frame

	vignette.closeToBlack(1.5)
	await vignette.closed

	if gameState.run.daysUntilQuota <= 1 and not gameState.run.quotaPaid:
		gameState.endDay()   # memicu game over, scene main game yang menangani video-nya
		return               # busy sengaja tidak di-reset
	
	dayVideo.modulate.a = 1.0
	dayVideo.paused = false
	await dayVideo.finished
	dayVideo.visible = false
	gameState.sayAndWait("Please...")
	gameState.endDay()
	gameState.dialogueHideRequested.emit()
	await get_tree().create_timer(0.3).timeout
	vignette.openFromBlack()
	await vignette.opened
	gameState.setInputLocked(false)
