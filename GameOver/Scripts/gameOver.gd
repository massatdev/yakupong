extends Control

@onready var summaryLabel: Label = $VBoxContainer/MarginContainer/Summary
@onready var menuButton: Button = $VBoxContainer/MenuButton

func _ready() -> void:
	var day: int = gameState.lastRunSummary.get("day", 0)
	summaryLabel.text = "The Yakuza claimed their due at day %d" % day
	menuButton.pressed.connect(onMenuPressed)

func onMenuPressed() -> void:
	gameState.endRun()
	# get_tree().change_scene_to_file("res://scenes/mainMenu.tscn")   # nanti, kalau menu sudah ada
