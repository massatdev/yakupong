extends RichTextLabel

func _ready() -> void:
	gameState.runChanged.connect(refresh)
	refresh()

func refresh() -> void:
	if gameState.run == null:
		return
	var debt := 0 if gameState.run.quotaPaid else gameState.getQuotaTarget()
	text = str(debt) + " C"
