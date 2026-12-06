extends CharacterBody2D

@export var data: enemyData
@export var ball: CharacterBody2D

var difficultyScale:float = 1.0

var lockedX:float
var centerY:float
var targetY:float
var reactionTimer:float = 0.0

func applyEnemyData() -> void:
	if data and has_node("ColorRect"):
		$ColorRect.color = data.paddleColor

func _ready() -> void:
	lockedX = position.x
	centerY = position.y
	targetY = centerY
	applyEnemyData()

func _physics_process(delta: float) -> void:
	if not data or not ball:
		return
	
	reactionTimer -= delta
	if reactionTimer <= 0.0:
		reactionTimer = data.reactionInterval / difficultyScale
		updateTarget()
	
	var diff:= targetY - global_position.y
	var desiredSpeed:= 0.0
	if abs(diff) > 10.0:
		desiredSpeed = signf(diff) * ((data.moveSpeed * gameState.getTimeScale()) * difficultyScale)
	
	velocity.y = move_toward(velocity.y, desiredSpeed, data.acceleration * delta)
	move_and_slide()
	position.x = lockedX

func updateTarget() -> void:
	if ball.velocity.x > 0 or data.trackBallRetreating:
		var offset:= randf_range(-data.aimInaccuracy, data.aimInaccuracy)
		targetY = ball.global_position.y + offset
	else:
		targetY = centerY
