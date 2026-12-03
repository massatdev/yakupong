extends Area2D

func _ready():
	input_pickable = true
	mouse_entered.connect(onMouseEntered)
	mouse_exited.connect(onMouseExited)
	input_event.connect(onInputEvent)
	
	gameState.newRun()
	print(RunState.hasSave())  # true
	gameState.endRun()
	print(RunState.hasSave())  # false

func onMouseEntered():
	print("Bell hover in")
	modulate = Color(1.2, 1.2, 1.2)

func onMouseExited():
	print("Bell hover out")
	modulate = Color.WHITE

func onInputEvent(_viewport, event, _shapeIdx):
	if Input.is_action_pressed("click"):
		print("Panggil Waiter")
