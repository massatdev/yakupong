extends RichTextLabel

func _ready() -> void:
	gameState.runChanged.connect(refresh)
	refresh()

func refresh() -> void:
	if gameState.run == null:
		return
	text = str(gameState.getQuotaTarget())
	append_text(" C")
