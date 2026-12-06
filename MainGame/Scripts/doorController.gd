extends Area2D

func _ready() -> void:
	input_event.connect(onInputEvent)

func onInputEvent(_viewport, event, _shapeIdx) -> void:
	if gameState.inputLocked or not event.is_action_pressed("click"):
		return
	if not gameState.isEndingUnlocked():
		return
	if not gameState.endingKeyTaken:
		gameState.say("Terkunci.")
		return
	gameState.triggerEnding()
