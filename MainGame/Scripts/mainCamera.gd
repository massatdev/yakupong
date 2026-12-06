extends Camera2D



# urutan: 0 = LEFT, 1 = CENTER, 2 = RIGHT, 3 = BACK
var stops := [-120.0, 960.0, 2040.0, 3008.0]
@export var cycle := 4096.0

var camPosition := 1

@export var zoomMax := 1.8
@export var panDistance := 1080.0
@export var tweenDuration := 0.3

@export var holdZoomInTime := 0.2
@export var holdZoomOutTime := 0.25

@export var cursorMaxOffset := Vector2(200, 120)
@export var cursorSmoothSpeed := 8.0

# posisi x kamera di LEFT dan BACK (ujung-ujung putaran asli)
@export var leftX := -120.0

var targetPos := Vector2.ZERO
var baseZoom := 1.0

var zoomTween: Tween
var panTween: Tween

const positionCount := 4

func _ready():
	baseZoom = zoom.x
	targetPos = position

func _input(event):
	if event.is_action_pressed("zoomHold") and not gameState.inputLocked:
		tweenZoomTo(zoomMax, holdZoomInTime)
	elif event.is_action_released("zoomHold"):
		tweenZoomTo(baseZoom, holdZoomOutTime)

func _process(delta):
	if not gameState.inputLocked:
		if Input.is_action_just_pressed("camMoveLeft"):
			pan(-1)
		if Input.is_action_just_pressed("camMoveRight"):
			pan(1)

	var viewportSize = get_viewport_rect().size
	var mousePos = get_viewport().get_mouse_position()
	var fromCenter = (mousePos - viewportSize / 2.0) / (viewportSize / 2.0)
	fromCenter = fromCenter.clamp(Vector2(-1, -1), Vector2(1, 1))

	var targetOffset = fromCenter * cursorMaxOffset
	offset = offset.lerp(targetOffset, 1.0 - exp(-cursorSmoothSpeed * delta))

func pan(direction: int) -> void:
	if panTween:
		panTween.kill()

	var newPos := wrapi(camPosition + direction, 0, stops.size())
	var wrapped := (direction > 0 and newPos < camPosition) or (direction < 0 and newPos > camPosition)

	if wrapped:
		# teleport ke kembaran posisi sekarang, lalu tween ke posisi asli tujuan
		position.x = stops[camPosition] - direction * cycle

	camPosition = newPos
	targetPos.x = stops[newPos]
	tweenPan()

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
