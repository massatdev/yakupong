extends Node2D

@export_file("*.tscn") var menuScenePath:String = ""
@onready var summaryScreen:sessionSummary = $uiLayer/sessionSummary

@export var maxPlayerHealth: int = 300
@export var goalDamage: int = 100
@export var baseBallSpeed: float = 450.0 * gameState.getTimeScale()

@onready var sessionMgr: sessionManager = $sessionManager
@onready var ball: CharacterBody2D = $ball
@onready var playerPaddle: CharacterBody2D = $player
@onready var enemyPaddle: CharacterBody2D = $enemy
@onready var goalPosts: Area2D = $goalPosts

@onready var hud: Control = $uiLayer/hud
@onready var roundLabel: Label = $uiLayer/hud/roundLabel
@onready var goalFeedLabel: Label = $uiLayer/hud/goalFeedLabel
@onready var playerHeartsLabel: Label = $uiLayer/hud/playerHeartsLabel
@onready var enemyHeartsLabel: Label = $uiLayer/hud/enemyHeartsLabel
var goalFeedTween:Tween

@onready var draftScreen: Control = $uiLayer/draftScreen
@onready var draftTitleLabel: Label = $uiLayer/draftScreen/VBoxContainer/draftTitleLabel
@onready var cardContainer: HBoxContainer = $uiLayer/draftScreen/VBoxContainer/cardContainer

var currentEnemy: enemyData
var playerHealth: int = 300
var enemyHealth: int = 300
var scoreModifier: int = 1

@export var bgmName := ""

func _ready() -> void:
	goalPosts.body_entered.connect(onGoalPostsBodyEntered)
	sessionMgr.draftStarted.connect(onDraftStarted)
	sessionMgr.roundStarted.connect(onRoundStarted)
	sessionMgr.roundWon.connect(onRoundWon)
	sessionMgr.sessionFinished.connect(onSessionFinished)
	summaryScreen.exitPressed.connect(onExitToMenu)
	summaryScreen.visible = false
	
	audio.playMusic(bgmName)
	
	for child in cardContainer.get_children():
		if child is enemyCard:
			child.cardSelected.connect(onCardChosen)
	
	draftScreen.visible = false
	setMatchActive(false)
	sessionMgr.startSession()

func onDraftStarted(roundNum: int, maxRounds: int, choices: Array[enemyData]) -> void:
	setMatchActive(false)
	hud.visible = false
	draftTitleLabel.text = "MATCHMAKING..."
	roundLabel.text = "ROUND %d / %d" %[roundNum, maxRounds]
	
	var cards:= cardContainer.get_children()
	for i in cards.size():
		var card:= cards[i] as enemyCard
		if card == null:
			continue
		
		if i < choices.size():
			card.visible = true
			card.setupCard(choices[i])
		else:
			card.visible = false
		
	draftScreen.visible = true

func onCardChosen(chosenEnemy: enemyData) -> void:
	draftScreen.visible = false
	sessionMgr.selectEnemy(chosenEnemy)

func onRoundStarted(enemy: enemyData, difficultyScale: float) -> void:
	if enemy == null:
		push_error("round Started received a null enemyData resource!")
		return
	
	draftScreen.visible = false
	currentEnemy = enemy
	playerHealth = maxPlayerHealth
	enemyHealth = currentEnemy.maxHealth
	scoreModifier = 1
	
	if goalFeedTween and goalFeedTween.is_valid():
		goalFeedTween.kill()
	goalFeedLabel.text = ""
	goalFeedLabel.modulate.a = 1.0
	
	updateHeartsUI()
	hud.visible = true
	
	enemyPaddle.data = currentEnemy
	enemyPaddle.difficultyScale = difficultyScale
	enemyPaddle.applyEnemyData()
	
	ball.speed = baseBallSpeed * difficultyScale
	setMatchActive(true)
	ball.start()

func onGoalPostsBodyEntered(body: Node2D) -> void:	
	if body != ball and body.name != "ball":
		return
	
	if ball.global_position.x < goalPosts.global_position.x:
		playerHealth = maxi(0, playerHealth - goalDamage)
		var scorerName:= currentEnemy.enemyName if currentEnemy != null else "Enemy"
		showGoalFeed("> %s Scored!" %scorerName)
	else:
		enemyHealth = maxi(0, enemyHealth - goalDamage)
		showGoalFeed("> Player Scored!")
	
	updateHeartsUI()
	checkRoundEnd()

func showGoalFeed(message: String) -> void:
	if goalFeedTween and goalFeedTween.is_valid():
		goalFeedTween.kill()
	
	goalFeedLabel.text = message
	goalFeedLabel.modulate.a = 1.0
	
	goalFeedTween = create_tween()
	goalFeedTween.tween_interval(3.0)
	goalFeedTween.tween_property(goalFeedLabel, "modulate:a", 0.0, 1.0)

func updateHeartsUI() -> void:
	playerHeartsLabel.text = formatHearts(playerHealth)
	enemyHeartsLabel.text = formatHearts(enemyHealth)

func formatHearts(hp: int) -> String:
	var heartCount:= maxi(0, hp / 100)
	if heartCount == 0:
		return ""
	
	var hearts:= PackedStringArray()
	for i in heartCount:
		hearts.append("<3")
	return "\n".join(hearts)

func checkRoundEnd() -> void:
	if enemyHealth <= 0:
		setMatchActive(false)
		sessionMgr.reportRoundResult(true, playerHealth, enemyHealth, scoreModifier)
	elif playerHealth <= 0:
		setMatchActive(false)
		sessionMgr.reportRoundResult(false, playerHealth, enemyHealth, scoreModifier)
	else:
		ball.start()

func onRoundWon(roundScore: float, totalScore: float) -> void:
	print("Round cleared! Earned: %.1f | Global Score: %.1f" % [roundScore, totalScore])

func onSessionFinished(victory: bool, totalScore: float, roundsCleared: int) -> void:
	audio.playMusic(bgmName)
	
	setMatchActive(false)
	hud.visible = false
	draftScreen.visible = false
	
	summaryScreen.setupSummary(victory, roundsCleared, totalScore, sessionMgr.currentDifficultyScale)
	summaryScreen.visible = true

func onExitToMenu() -> void:
	if menuScenePath.is_empty():
		push_warning("menuScenePath is not set on mainPong in the Inspector!")
		return
	get_tree().change_scene_to_file(menuScenePath)

func setMatchActive(active: bool) -> void:
	ball.visible = active
	ball.set_physics_process(active)
	playerPaddle.set_physics_process(active)
	enemyPaddle.set_physics_process(active)
