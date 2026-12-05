extends Area2D

@export_file("*.tscn") var targetScene: String

func _ready():
	input_pickable = true
	mouse_entered.connect(onMouseEntered)
	mouse_exited.connect(onMouseExited)
	input_event.connect(onInputEvent)

func onMouseEntered():
	print("Screen hover in")
	modulate = Color(1.2, 1.2, 1.2)

func onMouseExited():
	print("Screen hover out")
	modulate = Color.WHITE

func onInputEvent(_viewport, event, _shapeIdx):
	if Input.is_action_pressed("click"):
		sceneManager.goTo(targetScene)
		print("Masuk Komputer")
