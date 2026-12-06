extends TextureButton

func _ready() -> void:
	pressed.connect(onPressed)

func onPressed() -> void:
	match gameState.submitQuota():
		gameState.SubmitResult.OK:
			gameState.say("A few more days to live I guess...")
		gameState.SubmitResult.NOT_ENOUGH:
			gameState.say("Ugh, I thought it was enough.")
		gameState.SubmitResult.ALREADY_PAID:
			gameState.say("Why am I paying again? I think I need to sleep, this place is messing with me")
