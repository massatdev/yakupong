extends Node2D

@onready var area: Area2D = $Area2D

func _ready() -> void:
	area.input_event.connect(onAreaInput)

func onAreaInput(_viewport: Node, event: InputEvent, _shapeIdx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if gameState.run == null:
			return
		gameState.say("Hmmm..... %s." % gameState.formatYen(gameState.run.coins))
