extends Node2D

@onready var area: Area2D = $Area2D

var busy := false

func _ready() -> void:
	area.input_event.connect(onInputEvent)
	gameState.runChanged.connect(refresh)
	refresh()

func refresh() -> void:
	var active := gameState.isEndingUnlocked() and not gameState.endingKeyTaken
	visible = active          # root disembunyiin, sprite dan hoverEffect ikut hilang
	area.input_pickable = active   # visible = false doang nggak matiin klik Area2D

func onInputEvent(_viewport, event, _shapeIdx) -> void:
	if busy or gameState.inputLocked or not event.is_action_pressed("click"):
		return
	busy = true
	gameState.endingKeyTaken = true
	refresh()   # kuncinya hilang setelah diambil, hapus baris ini kalau mau tetap kelihatan
	await gameState.sayAndWait("A key? Perhaps I can get out of here?")
	gameState.dialogueHideRequested.emit()
	busy = false
