extends Node2D

const itemId := "manekineko"

@onready var area: Area2D = $Area2D
@onready var sprite: Sprite2D = $ManekinekoSprite

func _ready() -> void:
	area.input_event.connect(onAreaInput)
	gameState.runChanged.connect(refresh)
	refresh()

func onAreaInput(_viewport: Node, event: InputEvent, _shapeIdx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		gameState.useCoffeeMachine(itemId)

func refresh() -> void:
	if gameState.run == null:
		return
	visible = gameState.run.permanentItems.has(itemId)
