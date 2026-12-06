extends CanvasLayer

@onready var panel: Control = $Panel
@export var buttonScene: PackedScene   # drag shopItemButton.tscn di Inspector
@onready var itemList: VBoxContainer = $Panel/MarginContainer/ItemList
@onready var backdrop: Control = $Backdrop

func _ready() -> void:
	panel.visible = false
	backdrop.visible = false
	backdrop.gui_input.connect(onBackdropInput)
	gameState.shopToggled.connect(toggle)
	gameState.runChanged.connect(rebuild)
	rebuild()

func toggle() -> void:
	panel.visible = not panel.visible
	backdrop.visible = panel.visible
	
func onBackdropInput(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		panel.visible = false
		backdrop.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if panel.visible and event.is_action_pressed("ui_cancel"):
		panel.visible = false
		backdrop.visible = false

func rebuild() -> void:
	if gameState.run == null:
		return
	for child in itemList.get_children():
		child.queue_free()
	for id in gameState.run.shopStock:
		var button := buttonScene.instantiate()
		itemList.add_child(button)
		button.setup(id)
