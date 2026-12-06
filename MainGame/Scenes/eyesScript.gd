extends Area2D

var busy := false

func _ready() -> void:
	input_event.connect(onInputEvent)

func onInputEvent(_viewport, event, _shapeIdx) -> void:
	if busy or not event.is_action_pressed("click"):
		return
	busy = true
	await gameState.sayAndWait("Please...")
	gameState.endDay()
	busy = false
