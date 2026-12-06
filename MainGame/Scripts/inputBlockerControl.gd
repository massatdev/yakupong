extends CanvasLayer

@onready var blocker: Control = $Blocker

func _ready() -> void:
	gameState.inputLockChanged.connect(onLockChanged)
	onLockChanged(gameState.inputLocked)

func onLockChanged(locked: bool) -> void:
	blocker.mouse_filter = Control.MOUSE_FILTER_STOP if locked else Control.MOUSE_FILTER_IGNORE
