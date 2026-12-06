extends Control

@export_file("*.tscn") var gameScenePath: String = "res://Pong/Scenes/pong.tscn"
@export_file("*.tscn") var exitScene: String

@onready var playButton: Button = $MarginContainer/VBoxContainer/buttonList/playButton
@onready var quitButton: Button = $MarginContainer/VBoxContainer/buttonList/quitButton

var baseLabels: Dictionary = {}

@export var bgmName := ""

func _ready() -> void:
	setupMenuButton(playButton)
	setupMenuButton(quitButton)
	
	playButton.pressed.connect(onPlayPressed)
	quitButton.pressed.connect(onQuitPressed)
	
	audio.playMusic(bgmName)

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
	if gameScenePath.is_empty():
		push_error("Game scene path is not assigned on MainMenu!")
		return
	get_tree().change_scene_to_file(gameScenePath)

func onQuitPressed() -> void:
	audio.stopMusic()
	get_tree().change_scene_to_file(exitScene)
