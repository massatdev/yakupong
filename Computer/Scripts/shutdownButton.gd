extends TextureButton

@export_file("*.tscn") var targetScene: String

func _ready():
	pressed.connect(func(): sceneManager.goTo(targetScene))
