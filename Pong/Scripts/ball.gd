extends CharacterBody2D

signal paddleHit(paddle: Node2D, rallyCount: int)

@export var speed:float = 750.0
@export var maxSpeed:float = 1350.0
@export var speedIncrement:float = 45.0
@export var maxBounceAngle:float = 55.0
@export var serveDelay:float = 0.55
@export var paddleHalfHeight:float = 75.0

var spawnPosition:Vector2
var currentSpeed:float = 750.0
var serveTimer:float = 0.0
var rallyCount:int = 0

func _ready() -> void:
	spawnPosition = position
	start()

func start() -> void:
	position = spawnPosition
	reset_physics_interpolation()
	
	currentSpeed = speed
	rallyCount = 0
	serveTimer = serveDelay
	
	var directionX:= -1.0
	var launchAngle:= deg_to_rad(randf_range(-28.0, 28.0))
	velocity = Vector2(cos(launchAngle) * directionX, sin(launchAngle)) * currentSpeed

func _physics_process(delta: float) -> void:
	if serveTimer > 0.0:
		serveTimer -= delta
		return
	
	var collision:= move_and_collide(velocity * delta)
	if collision:
		handleCollision(collision)

func handleCollision(collision: KinematicCollision2D) -> void:
	var collider:= collision.get_collider()
	var normal:= collision.get_normal()
	
	if absf(normal.x) > 0.5 and collider is Node2D:
		rallyCount += 1
		currentSpeed = minf(currentSpeed + speedIncrement, maxSpeed)
		
		var relativeY:float = (global_position.y - collider.global_position.y) / paddleHalfHeight
		relativeY = clampf(relativeY, -1.0, 1.0)
		
		var bounceAngle:= relativeY * deg_to_rad(maxBounceAngle)
		var directionX:= signf(normal.x)
		velocity = Vector2(cos(bounceAngle) * directionX, sin(bounceAngle)) * currentSpeed
		
		paddleHit.emit(collider, rallyCount)
	else:
		velocity = velocity.bounce(normal)
