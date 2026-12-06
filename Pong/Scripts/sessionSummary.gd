class_name sessionSummary
extends Control

signal exitPressed

@onready var resultLabel: Label = $VBoxContainer/resultLabel
@onready var roundsLabel: Label = $VBoxContainer/roundsLabel
@onready var scoreLabel: Label = $VBoxContainer/scoreLabel
@onready var difficultyLabel: Label = $VBoxContainer/difficultyLabel
@onready var exitButton: Button = $VBoxContainer/exitButton

func _ready() -> void:
	exitButton.text = " EXIT TO MENU"
	exitButton.pressed.connect(onExitButtonPressed)
	exitPressed.connect(gameState.markPongPlayed)
	exitButton.mouse_entered.connect(func(): exitButton.text = "> EXIT TO MENU")
	exitButton.mouse_exited.connect(func(): exitButton.text = " EXIT TO MENU")

func setupSummary(victory: bool, roundsCleared: int, totalScore: int, totalDifficulty: float) -> void:
	if victory:
		resultLabel.text = "VICTORY"
		resultLabel.modulate = Color("#10b981")
	else:
		resultLabel.text = "DEFEAT"
		resultLabel.modulate = Color("#f43f5e")
	
	roundsLabel.text = "> Rounds Finished: %d" %roundsCleared
	scoreLabel.text = "> Total Score: %d" %totalScore
	difficultyLabel.text = "> Total Difficulty: %.1fx" %totalDifficulty

func onExitButtonPressed() -> void:
	exitPressed.emit()
