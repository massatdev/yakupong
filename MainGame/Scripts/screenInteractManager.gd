extends Area2D

@export_file("*.tscn") var targetScene: String

func _ready():
	input_pickable = true
	input_event.connect(onInputEvent)

func onInputEvent(_viewport, event, _shapeIdx):
	if Input.is_action_pressed("click"):
		sceneManager.goTo(targetScene)
		print("Masuk Komputer")
