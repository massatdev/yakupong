extends ColorRect

const startRadius: float = 0.8
const endRadius: float = 0.25

func _ready() -> void:
	# duplikat material biar nggak share antar scene
	material = material.duplicate()
	gameState.runChanged.connect(onRunChanged)
	apply(false)

func onRunChanged() -> void:
	apply(true)

func apply(animated: bool) -> void:
	if gameState.run == null:
		return
	var t := float(gameState.run.stress) / float(gameState.maxStress)
	var target := lerpf(startRadius, endRadius, t)
	if animated:
		var tween := create_tween()
		tween.tween_property(material, "shader_parameter/innerRadius", target, 1.0)
	else:
		material.set_shader_parameter("innerRadius", target)
