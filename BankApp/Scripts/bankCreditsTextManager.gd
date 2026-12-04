extends RichTextLabel

func _ready() -> void:
	gameState.runChanged.connect(refresh)
	refresh()

func refresh() -> void:
	if gameState.run == null:
		return
	text = str(gameState.run.credits)
	append_text(" C")
