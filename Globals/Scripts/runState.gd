class_name RunState
extends RefCounted

var credits: int = 0
var coins: int = 0
var currentDay: int = 1
var daysUntilQuota: int = 3
var consumables: Array[String] = []
var permanentItems: Array[String] = []
var quotaIndex: int = 0
var activeEffects: Array[Dictionary] = []
var stress: int = 0
var itemStates: Dictionary = {}  # id -> state, contoh: {"coffeeMachine": 2}
var shopStock: Array[String] = []
var quotaPaid: bool = false
var pendingDiscounts: Array = []   # antre, aktif di roll berikutnya
var activeDiscounts: Array = []    # berlaku di stok toko sekarang
var pongPlayed := false

const savePath := "user://run.json"

func toDict() -> Dictionary:
	return {
		"credits": credits,
		"coins": coins,
		"currentDay": currentDay,
		"daysUntilQuota": daysUntilQuota,
		"consumables": consumables,
		"permanentItems": permanentItems,
		"quotaIndex": quotaIndex,
		"activeEffects": activeEffects,
		"stress": stress,
		"itemStates": itemStates,
		"shopStock": shopStock,
		"quotaPaid": quotaPaid,
		"pendingDiscounts": pendingDiscounts,
		"activeDiscounts": activeDiscounts,
		"pongPlayed": pongPlayed,
	}

func save() -> void:
	var file := FileAccess.open(savePath, FileAccess.WRITE)
	file.store_string(JSON.stringify(toDict()))
	file.close()
	
static func load() -> RunState:
	if not FileAccess.file_exists(savePath):
		return null
	var file := FileAccess.open(savePath, FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())
	file.close()
	if data is not Dictionary:
		return null

	var run := RunState.new()
	run.credits = data.get("credits", 0)
	run.coins = data.get("coins", 0)
	run.currentDay = data.get("currentDay", 1)
	run.daysUntilQuota = data.get("daysUntilQuota", 3)
	run.consumables.assign(data.get("consumables", []))
	run.permanentItems.assign(data.get("permanentItems", []))
	run.quotaIndex = data.get("quotaIndex", 0)
	run.activeEffects.assign(data.get("activeEffects", []))
	run.stress = int(data.get("stress", 0))
	run.itemStates = data.get("itemStates", {})
	run.shopStock.assign(data.get("shopStock", []))
	run.quotaPaid = data.get("quotaPaid", false)
	run.pendingDiscounts = data.get("pendingDiscounts", [])
	run.activeDiscounts = data.get("activeDiscounts", [])
	run.pongPlayed = data.get("pongPlayed", false)
	return run

static func hasSave() -> bool:
	return FileAccess.file_exists(savePath)

static func deleteSave() -> void:
	if hasSave():
		DirAccess.remove_absolute(savePath)
