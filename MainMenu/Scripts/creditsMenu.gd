class_name creditsMenu
extends Control

signal creditsClosed

@onready var creditsLabel: RichTextLabel = $VBoxContainer/VBoxContainer2/assetCredits
@onready var closeButton: Button = $VBoxContainer/closeButton

func _ready() -> void:
	closeButton.pressed.connect(onClosePressed)
	creditsLabel.meta_clicked.connect(onMetaClicked)
	creditsLabel.meta_hover_started.connect(func(_meta): Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND))
	creditsLabel.meta_hover_ended.connect(func(_meta): Input.set_default_cursor_shape(Input.CURSOR_ARROW))

func onClosePressed() -> void:
	creditsClosed.emit()

func onMetaClicked(meta: Variant) -> void:
	var url := str(meta)
	if url.begins_with("https://") or url.begins_with("http://"):
		OS.shell_open(url)
