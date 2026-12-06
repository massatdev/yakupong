extends ColorRect

const startRadius: float = 0.8
const endRadius: float = 0.05

var tween: Tween
var locked := false

const stressThreshold: int = 3

var randomTimer := 0.0
var nextRandomTime := 6.0

signal closed
signal opened

func _ready() -> void:
	# duplikat material biar nggak share antar scene
	material = material.duplicate()
	gameState.runChanged.connect(onRunChanged)
	apply(false)

func onRunChanged() -> void:
	apply(true)

func apply(animated: bool) -> void:
	if locked or gameState.run == null:
		return
	var t := float(gameState.run.stress) / float(gameState.maxStress)
	var target := lerpf(startRadius, endRadius, t)
	if tween:
		tween.kill()
	if animated:
		tween = create_tween()
		tween.tween_property(material, "shader_parameter/innerRadius", target, 1.0)
	else:
		material.set_shader_parameter("innerRadius", target)

func closeToBlack(duration: float = 2.5) -> void:
	locked = true
	if tween:
		tween.kill()
	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(material, "shader_parameter/innerRadius", -0.35, duration)
	tween.finished.connect(func(): closed.emit())

func openFromBlack(duration: float = 1.2) -> void:
	locked = true
	if tween:
		tween.kill()
	var t := float(gameState.run.stress) / float(gameState.maxStress)
	var target := lerpf(startRadius, endRadius, t)
	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(material, "shader_parameter/innerRadius", target, duration)
	tween.finished.connect(func():
		locked = false
		opened.emit())

func _process(delta: float) -> void:
	var run = gameState.run
	if locked or run == null or gameState.inputLocked or run.stress <= stressThreshold:
		randomTimer = 0.0
		return
	randomTimer += delta
	if randomTimer >= nextRandomTime:
		randomTimer = 0.0
		rollNextRandomTime()
		randomBlackout()

func rollNextRandomTime() -> void:
	# stress 9 -> ~3-9 detik antar kedipan, stress 10 -> ~2.5-6 detik
	var t := inverse_lerp(float(stressThreshold), float(gameState.maxStress), float(gameState.run.stress))
	nextRandomTime = randf_range(5.0, 12.0) * lerpf(1.0, 0.5, t)

func randomBlackout() -> void:
	gameState.setInputLocked(true)
	closeToBlack(randf_range(0.3, 0.6))
	await closed
	await get_tree().create_timer(randf_range(0.2, 0.8)).timeout
	openFromBlack(randf_range(0.6, 1.0))
	await opened
	gameState.setInputLocked(false)
