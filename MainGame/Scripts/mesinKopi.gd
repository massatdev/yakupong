extends Node2D

const itemId := "coffeeMachine"

@export var spriteEmpty: Texture2D
@export var spriteHalf: Texture2D
@export var spriteFull: Texture2D

@onready var area: Area2D = $Area2D
@onready var sprite: Sprite2D = $MesinKopiSprite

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
	match gameState.getCharges(itemId):
		0:
			sprite.texture = spriteEmpty
		1:
			sprite.texture = spriteHalf
		_:
			sprite.texture = spriteFull
