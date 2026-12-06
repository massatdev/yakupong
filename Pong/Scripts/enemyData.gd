class_name enemyData
extends Resource

enum paddleCategory{ NORMAL, SPECIAL}

@export_group("Identity and Scoring")
@export var enemyName:String = "Paddle"
@export var category:paddleCategory = paddleCategory.NORMAL
@export var portrait:Texture2D
@export var baseRate:int = 100
@export var maxHealth:int = 300
@export var paddleColor:Color = Color.WHITE

@export_group("AI stats")
@export var moveSpeed:int = 300
@export var acceleration:int = 2500 #Lower leads to more drift and overshoot
@export var aimInaccuracy:float = 35.0
@export var reactionInterval:float = 0.25
@export var trackBallRetreating:bool = false
