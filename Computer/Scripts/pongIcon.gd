extends TextureButton

@export_file("*.tscn") var targetScene: String

func _ready():
	if gameState.run.pongPlayed:
		disabled = true
		gameState.say("Enough for today")
	pressed.connect(func(): sceneManager.goTo(targetScene))
