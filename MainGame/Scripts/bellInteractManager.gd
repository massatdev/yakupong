extends Area2D

func _ready():
	input_pickable = true
	input_event.connect(onInputEvent)

func onInputEvent(_viewport, event, _shapeIdx):
	if event.is_action_pressed("click"):
		print("Panggil Waiter")
		gameState.shopToggled.emit()
