extends TextureButton

func _ready() -> void:
	if pressed:
		
		gameState.endDay()
