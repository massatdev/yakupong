extends Node

const savePath := "user://settings.cfg"

var masterVolume: float = 1.0
var fullscreen: bool = false

func _ready() -> void:
	loadSettings()
	apply()

func loadSettings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(savePath) != OK:
		return
	masterVolume = cfg.get_value("audio", "master", masterVolume)
	fullscreen = cfg.get_value("video", "fullscreen", fullscreen)

func saveSettings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", masterVolume)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.save(savePath)

func apply() -> void:
	var idx := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(idx, linear_to_db(masterVolume))
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
