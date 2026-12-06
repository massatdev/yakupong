extends Node2D

var maxSlots: int = gameState.maxConsumables

var slotMarkers: Array[Marker2D] = []
var slotSprites: Array[Sprite2D] = []
var slotAreas: Array[Area2D] = []

@export var hoverScale := 1.1
var slotBaseScales: Array[Vector2] = []
var slotTweens: Array[Tween] = []

@export var iconSize := 200.0   # ukuran sisi icon di meja, sesuaikan

var slotGlows: Array[Sprite2D] = []

@export var glowColor := Color(1.0, 0.85, 0.5, 0.1)
@export var glowScale := 1.2   # seberapa lebar glow dibanding icon

func _ready() -> void:
	for i in range(1, maxSlots + 1):
		var marker := get_node("Slot%d" % i) as Marker2D
		slotMarkers.append(marker)

		var glow := Sprite2D.new()
		glow.texture = makeGlowTexture()
		glow.modulate = glowColor
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		glow.material = mat
		marker.add_child(glow)
		slotGlows.append(glow)

		var sprite := Sprite2D.new()
		marker.add_child(sprite)
		slotSprites.append(sprite)

		# area klik per slot
		var area := Area2D.new()
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(150, 150)   # sesuaikan dengan ukuran icon
		shape.shape = rect
		area.add_child(shape)
		marker.add_child(area)
		area.input_event.connect(onSlotInput.bind(i - 1))
		slotAreas.append(area)
		
		slotBaseScales.append(Vector2.ONE)
		slotTweens.append(null)
		area.mouse_entered.connect(onSlotHover.bind(i - 1, true))
		area.mouse_exited.connect(onSlotHover.bind(i - 1, false))

	gameState.runChanged.connect(refresh)
	refresh()

func onSlotInput(_viewport: Node, event: InputEvent, _shapeIdx: int, slotIndex: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if slotIndex < gameState.run.consumables.size():
			gameState.useConsumable(gameState.run.consumables[slotIndex])

func refresh() -> void:
	if gameState.run == null:
		return
	for i in maxSlots:
		var filled := i < gameState.run.consumables.size()
		slotAreas[i].input_pickable = filled   # slot kosong nggak bisa diklik
		slotGlows[i].visible = filled
		if filled:
			var item := itemDB.getItem(gameState.run.consumables[i])
			slotSprites[i].texture = item.icon if item else null
			var glowFactor := (iconSize * glowScale) / 256.0
			slotGlows[i].scale = Vector2(glowFactor, glowFactor)
			fitSprite(slotSprites[i])
			slotBaseScales[i] = slotSprites[i].scale
		else:
			slotSprites[i].texture = null

func fitSprite(sprite: Sprite2D) -> void:
	if sprite.texture == null:
		return
	var texSize := sprite.texture.get_size()
	var factor := iconSize / maxf(texSize.x, texSize.y)
	sprite.scale = Vector2(factor, factor)

func makeGlowTexture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 0.6))
	gradient.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256
	return tex

func onSlotHover(index: int, on: bool) -> void:
	if slotTweens[index]:
		slotTweens[index].kill()
	var sprite := slotSprites[index]
	var glow := slotGlows[index]
	var factor := hoverScale if on else 1.0
	var glowBase := (iconSize * glowScale) / 256.0
	var t := create_tween().set_parallel(true)
	t.tween_property(sprite, "scale", slotBaseScales[index] * factor, 0.12)
	t.tween_property(glow, "scale", Vector2.ONE * glowBase * factor, 0.12)
	t.tween_property(glow, "modulate:a", 1.0 if on else glowColor.a / glowColor.a, 0.12)
	slotTweens[index] = t
