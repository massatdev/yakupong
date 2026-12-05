extends Node2D

var maxSlots: int = gameState.maxConsumables

var slotMarkers: Array[Marker2D] = []
var slotSprites: Array[Sprite2D] = []
var slotAreas: Array[Area2D] = []

func _ready() -> void:
	for i in range(1, maxSlots + 1):
		var marker := get_node("Slot%d" % i) as Marker2D
		slotMarkers.append(marker)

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
		if filled:
			var item := itemDB.getItem(gameState.run.consumables[i])
			slotSprites[i].texture = item.icon if item else null
		else:
			slotSprites[i].texture = null
