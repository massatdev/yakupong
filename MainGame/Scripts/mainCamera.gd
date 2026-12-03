extends Camera2D

# var camPositionDict = {"LEFT": 0, "CENTER": 1, "RIGHT": 2} : for reference
@onready var camPosition = 1

@export var zoomMax := 1.8
@export var panDistance := 1080.0
@export var tweenDuration := 0.3

@export var holdZoomInTime := 0.2
@export var holdZoomOutTime := 0.25

@export var cursorMaxOffset := Vector2(200, 120) # batas geser kamera (x, y)
@export var cursorSmoothSpeed := 8.0             # makin besar makin responsif

var targetPos := Vector2.ZERO
var baseZoom := 1.0

var zoomTween: Tween
var panTween: Tween

func _ready():
	baseZoom = zoom.x
	targetPos = position
	
func _input(event):
	# Hold zoom
	if event.is_action_pressed("zoomHold"):
		tweenZoomTo(zoomMax, holdZoomInTime)
	elif event.is_action_released("zoomHold"):
		tweenZoomTo(baseZoom, holdZoomOutTime)

func _process(delta):
	# Pan antar posisi (LEFT / CENTER / RIGHT)
	if Input.is_action_just_pressed("camMoveLeft") and camPosition > 0:
		targetPos.x -= panDistance
		camPosition -= 1
		tweenPan()
	if Input.is_action_just_pressed("camMoveRight") and camPosition < 2:
		targetPos.x += panDistance
		camPosition += 1
		tweenPan()

	# Geser kamera ngikutin kursor
	var viewportSize = get_viewport_rect().size
	var mousePos = get_viewport().get_mouse_position()
	var fromCenter = (mousePos - viewportSize / 2.0) / (viewportSize / 2.0)
	fromCenter = fromCenter.clamp(Vector2(-1, -1), Vector2(1, 1))

	var targetOffset = fromCenter * cursorMaxOffset
	offset = offset.lerp(targetOffset, 1.0 - exp(-cursorSmoothSpeed * delta))

func tweenZoomTo(value: float, duration: float):
	if zoomTween:
		zoomTween.kill()
	zoomTween = create_tween()
	zoomTween.set_trans(Tween.TRANS_QUAD)
	zoomTween.set_ease(Tween.EASE_IN_OUT)
	zoomTween.tween_property(self, "zoom", Vector2(value, value), duration)

func tweenPan():
	if panTween:
		panTween.kill()
	panTween = create_tween()
	panTween.set_trans(Tween.TRANS_QUAD)
	panTween.set_ease(Tween.EASE_IN_OUT)
	panTween.tween_property(self, "position", targetPos, tweenDuration)
