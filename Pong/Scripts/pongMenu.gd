extends Control

@export_file("*.tscn") var pongScenePath:String = "res://Pong/Scenes/pong.tscn"
@export_file("*.tscn") var monitorScenePath:String = "res://Computer/Scenes/homescreen.tscn"

@onready var playButton: Button = $MarginContainer/VBoxContainer/buttonList/playButton
@onready var quitButton: Button = $MarginContainer/VBoxContainer/buttonList/quitButton

var baseLabels: Dictionary = {}

func _ready() -> void:
	setupMenuButton(playButton)
	setupMenuButton(quitButton)
	
	playButton.pressed.connect(onPlayPressed)
	quitButton.pressed.connect(onQuitPressed)

func setupMenuButton(btn: Button) -> void:
	baseLabels[btn] = btn.text
	
	btn.mouse_entered.connect(btn.grab_focus)
	btn.mouse_exited.connect(btn.release_focus)
	btn.focus_entered.connect(onButtonFocused.bind(btn))
	btn.focus_exited.connect(onButtonUnfocused.bind(btn))

func onButtonFocused(btn: Button) -> void:
	btn.text = "> " + baseLabels[btn]

func onButtonUnfocused(btn: Button) -> void:
	btn.text = baseLabels[btn]

func onPlayPressed() -> void:
	if pongScenePath.is_empty():
		push_error("Game scene path is not assigned on MainMenu!")
		return
	get_tree().change_scene_to_file(pongScenePath)

func onQuitPressed() -> void:
	if monitorScenePath.is_empty():
		push_warning("monitorScenePath is not assigned!")
		return
	get_tree().change_scene_to_file(monitorScenePath)
