extends RichTextLabel

@export var showDuration := 3.0
@export var fadeDuration := 0.4
@export var charsPerSecond := 30.0

var tween: Tween

func _ready() -> void:
	modulate.a = 0.0
	gameState.dialogueRequested.connect(showText)
	gameState.dialogueHideRequested.connect(hideNow)

func showText(newText: String) -> void:
	text = newText
	visible_ratio = 0.0
	modulate.a = 1.0

	if tween:
		tween.kill()
		gameState.dialogueFinished.emit()
	tween = create_tween()
	var typeTime := newText.length() / charsPerSecond
	tween.tween_property(self, "visible_ratio", 1.0, typeTime)
	tween.tween_interval(showDuration)
	tween.tween_property(self, "modulate:a", 0.0, fadeDuration)
	tween.finished.connect(func(): gameState.dialogueFinished.emit())

func hideNow(duration: float = 0.25) -> void:
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, duration)
	await tween.finished
