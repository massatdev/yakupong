class_name sessionManager
extends Node

signal draftStarted(roundNum: int, maxRounds: int, choices: Array[enemyData])
signal roundStarted(enemy: enemyData, difficultyScale: float)
signal roundWon(roundScore: float, totalScore: float)
signal sessionFinished(victory: bool, totalScore: float, roundsCleared: int)

@export var enemyPool:Array[enemyData] = []
@export var totalRounds:int = 5
@export var pickCooldown:int = 3
@export var normalDiffStepUp:float = 0.2
@export var specialDiffStepUp:float = 0.5

var currentRound:int = 0
var globalScore:int = 0
var activeEnemy:enemyData = null
var currentDifficultyScale:float = 1.0

var _cooldowns:Dictionary = {}

func startSession() -> void:
	currentRound = 0
	globalScore = 0
	activeEnemy = null
	currentDifficultyScale = 1.0
	_cooldowns.clear()
	
	for enemy in enemyPool:
		if enemy != null:
			_cooldowns[enemy] = 0
	
	advanceToNextDraft()

func advanceToNextDraft() -> void:
	currentRound += 1
	var choices:= drawEnemyChoices(3)
	draftStarted.emit(currentRound, totalRounds, choices)
	
func drawEnemyChoices(count: int) -> Array[enemyData]:
	var zeroCd:Array[enemyData] = []
	var oneCd:Array[enemyData] = []
	
	for enemy in enemyPool:
		#temporary
		if enemy == null:
			continue
		
		var cd:int = _cooldowns.get(enemy, 0)
		if cd == 0:
			zeroCd.append(enemy)
		elif cd == 1:
			oneCd.append(enemy)
	
	zeroCd.shuffle()
	oneCd.shuffle()
	
	var choices:Array[enemyData] = []
	for enemy in zeroCd:
		if choices.size() < count:
			choices.append(enemy)
		
	for enemy in oneCd:
		if choices.size() < count:
			choices.append(enemy)
	
	if gameState.shouldForceSpecialEnemy():
		var hasSpecial := false
		for e in choices:
			if e.category == enemyData.paddleCategory.SPECIAL:
				hasSpecial = true
		if not hasSpecial:
			var specials:Array[enemyData] = []
			for e in enemyPool:
				if e != null and e.category == enemyData.paddleCategory.SPECIAL:
					specials.append(e)
			if not specials.is_empty() and not choices.is_empty():
				choices[randi() % choices.size()] = specials.pick_random()
	
	return choices
	
	return choices

func selectEnemy(chosenEnemy: enemyData) -> void:
	if chosenEnemy == null:
		push_error("selctEnemy received a null enemyData!")
		return
	
	activeEnemy = chosenEnemy
	_cooldowns[chosenEnemy] = pickCooldown
	
	if activeEnemy.category == enemyData.paddleCategory.SPECIAL:
		currentDifficultyScale += specialDiffStepUp
	else:
		currentDifficultyScale += normalDiffStepUp
	
	print("Round is started with enemy: %s with a difficulty of %.1fx" % [activeEnemy.enemyName, currentDifficultyScale])
	roundStarted.emit(activeEnemy, currentDifficultyScale)

func reportRoundResult(playerWon: bool, playerHealth: int, enemyHealth: int, scoreModifier: int) -> void:
	if not playerWon:
		sessionFinished.emit(false, globalScore, currentRound-1)
		return
	
	var healthDiff:= maxi(0, playerHealth - enemyHealth)
	var baseScore:= (activeEnemy.baseRate + healthDiff) * scoreModifier

	# Kiryu's stamp: special enemy = yakuza, harus dinotif SEBELUM credit ditambah
	if activeEnemy.category == enemyData.paddleCategory.SPECIAL:
		gameState.notifyYakuzaDefeated()

	var roundScore:int = gameState.addCreditsFromPong(baseScore)
	globalScore += roundScore
	
	cooldownDecrement()
	
	if currentRound >= totalRounds:
		sessionFinished.emit(true, globalScore, currentRound)
	else:
		advanceToNextDraft()

func cooldownDecrement() -> void:
	for enemy in _cooldowns.keys():
		if _cooldowns[enemy] > 0:
			_cooldowns[enemy] -= 1
