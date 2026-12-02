extends Node2D

@onready var ball: CharacterBody2D = $ball
@onready var goalPosts: Area2D = $goalPosts
@onready var leftGoal: CollisionShape2D = $goalPosts/leftGoal
@onready var rightGoal: CollisionShape2D = $goalPosts/rightGoal

var leftScore:int= 0
var rightScore:int= 0

func onBallEnteredGoal(body: Node2D) -> void:
	if body != ball:
		return
	
	if ball.global_position.x < goalPosts.global_position.x:
		rightScore += 1
	else:
		leftScore += 1
	
	ball.start()
