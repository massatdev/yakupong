extends Control
@export_file("*.tscn") var mainGameScenePath:String = "res://MainGame/Scenes/mainGame.tscn"

@onready var playButton: Button = $MarginContainer/VBoxContainer/buttonContainer/playButton
@onready var settingsButton: Button = $MarginContainer/VBoxContainer/buttonContainer/settingsButton
@onready var quitButton: Button = $MarginContainer/VBoxContainer/buttonContainer/quitButton
@onready var settingsOverlay: settingsMenu = $settingsMenu
@onready var creditsButton: Button = $MarginContainer/VBoxContainer/buttonContainer/creditsButton
@onready var creditsOverlay: Control = $creditsMenu

func _ready() -> void:
	playButton.pressed.connect(onPlayPressed)
	settingsButton.pressed.connect(onSettingsPressed)
	quitButton.pressed.connect(onQuitPressed)
	settingsOverlay.settingsClosed.connect(onSettingsClosed)
	creditsButton.pressed.connect(onCreditsPressed)
	creditsOverlay.creditsClosed.connect(onCreditsClosed)
	
	creditsOverlay.visible = false
	settingsOverlay.visible = false

func onPlayPressed() -> void:
	if mainGameScenePath.is_empty():
		push_warning("mainGameScenePath is not assigned in the Inspector!")
		return
	get_tree().change_scene_to_file(mainGameScenePath)

func onQuitPressed() -> void:
	get_tree().quit()

func onSettingsPressed() -> void:
	settingsOverlay.visible = true

func onSettingsClosed() -> void:
	settingsOverlay.visible = false

func onCreditsPressed() -> void:
	creditsOverlay.visible = true

func onCreditsClosed() -> void:
	creditsOverlay.visible = false
