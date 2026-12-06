extends CharacterBody2D

@export var speed = 500.0
var startingPositionX:float

func _ready() -> void:
	startingPositionX = position.x

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("up", "down")
	velocity.y = direction * speed
	
	move_and_slide()
	position.x = startingPositionX
