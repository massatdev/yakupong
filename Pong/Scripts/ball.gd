extends CharacterBody2D

@export var speed:float = 200.0
signal out_of_bounds

func start():
	position = get_viewport_rect().size/2
	
	# Randomizes starting direction
	var directionX = -1.0 # Makes it always go left
	var directionY = randf_range(-0.5 , 0.5)
	
	velocity = Vector2(directionX, directionY).normalized() * speed

func _ready() -> void:
	start()

func _physics_process(delta: float) -> void:
	var collision := move_and_collide(velocity * delta)
	if collision:
		velocity = velocity.bounce(collision.get_normal())
