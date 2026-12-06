extends Node

@export var visual: CanvasItem          # yang dibesarkan dan di-highlight
@export var hoverScale := 1.02
@export var hoverBrightness := 1.25
@export var duration := 0.12

var tween: Tween
var baseScale: Vector2

func _ready() -> void:
	var host := get_parent()
	if visual == null:
		visual = host as CanvasItem
	baseScale = visual.get("scale")

	host.mouse_entered.connect(animate.bind(true))
	host.mouse_exited.connect(animate.bind(false))

	if visual is Control:
		updatePivot()
		visual.resized.connect(updatePivot)

func updatePivot() -> void:
	visual.pivot_offset = visual.size / 2.0

func animate(on: bool) -> void:
	if tween:
		tween.kill()
	var b := hoverBrightness if on else 1.0
	var s := baseScale * (hoverScale if on else 1.0)
	tween = create_tween().set_parallel(true)
	tween.tween_property(visual, "scale", s, duration)
	tween.tween_property(visual, "modulate", Color(b, b, b, 1.0), duration)
