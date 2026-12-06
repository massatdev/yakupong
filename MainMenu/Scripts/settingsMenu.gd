class_name settingsMenu
extends Control

signal settingsClosed

@onready var masterSlider: HSlider = $VBoxContainer/volumeRow/masterSlider
@onready var volumeValueLabel: Label = $VBoxContainer/volumeRow/volumeValueLabel
@onready var fullscreenToggle: CheckButton = $VBoxContainer/fullscreenRow/fullscreenToggle
@onready var closeButton: Button = $VBoxContainer/closeButton

var masterBusIndex: int

func _ready() -> void:
	masterBusIndex = AudioServer.get_bus_index("Master")
	
	# Sync UI controls with current audio and window states
	var currentLinearVolume := db_to_linear(AudioServer.get_bus_volume_db(masterBusIndex))
	masterSlider.value = clampf(currentLinearVolume, 0.0, 1.0)
	updateVolumeLabel(masterSlider.value)
	
	var currentMode := DisplayServer.window_get_mode()
	fullscreenToggle.button_pressed = (
		currentMode == DisplayServer.WINDOW_MODE_FULLSCREEN
		or currentMode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	)
	
	masterSlider.value_changed.connect(onMasterVolumeChanged)
	fullscreenToggle.toggled.connect(onFullscreenToggled)
	closeButton.pressed.connect(onClosePressed)

func onMasterVolumeChanged(value: float) -> void:
	AudioServer.set_bus_volume_db(masterBusIndex, linear_to_db(value))
	updateVolumeLabel(value)

func updateVolumeLabel(value: float) -> void:
	volumeValueLabel.text = "%d%%" % roundi(value * 100.0)

func onFullscreenToggled(isFullscreen: bool) -> void:
	if isFullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func onClosePressed() -> void:
	settingsClosed.emit()
