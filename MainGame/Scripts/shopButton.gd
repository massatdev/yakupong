extends Button

var itemId: String = ""

@onready var buttonIcon: TextureRect = $MarginContainer/HBoxContainer/Icon
@onready var nameLabel: Label = $MarginContainer/HBoxContainer/Name
@onready var priceLabel: Label = $MarginContainer/HBoxContainer/Price

func setup(id: String) -> void:
	itemId = id
	var item := itemDB.getItem(id)
	if item == null:
		return
	buttonIcon.texture = item.icon
	nameLabel.text = item.displayName
	priceLabel.text = gameState.formatYen(gameState.getPrice(id))
	pressed.connect(onPressed)
	updatePriceColor()
	gameState.runChanged.connect(updatePriceColor)

func onPressed() -> void:
	if not gameState.buyItem(itemId):
		shake()

func shake() -> void:
	var startX := position.x
	var tween := create_tween()
	tween.tween_property(self, "position:x", startX + 8, 0.04)
	tween.tween_property(self, "position:x", startX - 8, 0.04)
	tween.tween_property(self, "position:x", startX, 0.04)

func updatePriceColor() -> void:
	if gameState.run == null:
		return
	var item := itemDB.getItem(itemId)
	if item == null:
		return
	var canAfford := gameState.run.coins >= gameState.getPrice(itemId)
	priceLabel.modulate = Color.WHITE if canAfford else Color(1.0, 0.4, 0.4)
