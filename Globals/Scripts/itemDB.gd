extends Node

const itemsFolder := "res://Globals/Items/"

var items: Dictionary = {}  # id -> ItemData

func _ready() -> void:
	loadItems()

func loadItems() -> void:
	for file in DirAccess.get_files_at(itemsFolder):
		# di build export, .tres jadi .tres.remap, jadi dibersihin dulu
		var clean := file.trim_suffix(".remap")
		if clean.ends_with(".tres"):
			var item := load(itemsFolder + clean) as ItemData
			if item:
				items[item.id] = item

func getItem(id: String) -> ItemData:
	return items.get(id)
