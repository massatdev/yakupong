class_name enemyCard
extends Button

signal cardSelected(enemy: enemyData)

@onready var categoryLabel: Label = $MarginContainer/VBoxContainer/categoryLabel
@onready var portraitRect: TextureRect = $MarginContainer/VBoxContainer/portraitRect
@onready var nameLabel: Label = $MarginContainer/VBoxContainer/nameLabel

var cardData: enemyData

func _ready() -> void:
	pressed.connect(onCardPressed)

func setupCard(data: enemyData) -> void:
	cardData = data
	if cardData == null:
		return
	
	nameLabel.text = cardData.enemyName
	nameLabel.modulate = cardData.paddleColor
	portraitRect.texture = cardData.portrait
	
	if cardData.category == enemyData.paddleCategory.SPECIAL:
		categoryLabel.text = "SPECIAL"
		categoryLabel.modulate = Color("#fbbf24")
	else:
		categoryLabel.text = "NORMAL"
		categoryLabel.modulate = Color("#94a3b8")
	
func onCardPressed() -> void:
	if cardData != null:
		cardSelected.emit(cardData)
