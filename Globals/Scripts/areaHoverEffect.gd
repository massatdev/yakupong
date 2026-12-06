extends Node2D

@export var highlightColor := Color(1.0, 0.95, 0.7, 0.25)
@export var outlineColor := Color(1.0, 0.95, 0.7, 0.8)
@export var outlineWidth := 3.0
@export var fadeDuration := 0.12

var area: Area2D
var polygon := PackedVector2Array()
var tween: Tween

func _ready() -> void:
	area = get_parent() as Area2D
	modulate.a = 0.0
	z_index = 10
	polygon = buildPolygon()
	area.mouse_entered.connect(fade.bind(1.0))
	area.mouse_exited.connect(fade.bind(0.0))
	queue_redraw()

func buildPolygon() -> PackedVector2Array:
	for child in area.get_children():
		if child is CollisionPolygon2D:
			var result := PackedVector2Array()
			for p in child.polygon:
				result.append(child.transform * p)
			return result
		if child is CollisionShape2D and child.shape is RectangleShape2D:
			var half: Vector2 = child.shape.size / 2.0
			var corners := PackedVector2Array([
				Vector2(-half.x, -half.y),
				Vector2(half.x, -half.y),
				Vector2(half.x, half.y),
				Vector2(-half.x, half.y),
			])
			var result := PackedVector2Array()
			for p in corners:
				result.append(child.transform * p)
			return result
	return PackedVector2Array()

func _draw() -> void:
	if polygon.size() < 3:
		return
	draw_colored_polygon(polygon, highlightColor)
	var closed := polygon.duplicate()
	closed.append(polygon[0])
	draw_polyline(closed, outlineColor, outlineWidth, true)

func fade(target: float) -> void:
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "modulate:a", target, fadeDuration)
