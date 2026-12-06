extends Node

var run: RunState
signal runChanged
signal dialogueRequested(text: String)
signal shopToggled
signal dialogueFinished
signal gameOverTriggered

const quotaTargets: Array[int] = [100, 400, 1000, 3000, 8000]
const daysPerQuota: int = 3
const coinsPay: int = 5
const maxStress: int = 10
const coffeeStressReduction: int = 3
const maxConsumables: int = 5
const manekinekoMultiplier: int = 20
const shopSize: int = 5
const yenPerCoin: int = 100
var lastRunSummary: Dictionary = {}

enum SubmitResult { OK, NOT_ENOUGH, ALREADY_PAID }

func newRun() -> void:
	run = RunState.new()
	run.credits = 10
	run.save()
	rollShopStock()
	notifyChanged()

func continueRun() -> bool:
	run = RunState.load()
	notifyChanged()
	return run != null

func saveRun() -> void:
	if run:
		run.save()

func endRun() -> void:
	RunState.deleteSave()
	run = null

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		saveRun()

func notifyChanged() -> void:
	runChanged.emit()

func getQuotaTarget() -> int:
	var i := mini(run.quotaIndex, quotaTargets.size() - 1)
	return quotaTargets[i]

func endDay() -> void:
	if run == null:
		return
	run.currentDay += 1
	run.daysUntilQuota -= 1
	tickEffects()
	changeStress(1)

	if run.daysUntilQuota <= 0:
		if not resolveQuota():
			triggerGameOver()
			return

	rollShopStock()
	saveRun()
	notifyChanged()

func triggerGameOver() -> void:
	lastRunSummary = {
		"day": run.currentDay,
		"quota": run.quotaIndex + 1,
	}
	RunState.deleteSave()   # hapus save sekarang, supaya quit saat animasi tidak bisa Continue
	gameOverTriggered.emit()

func submitQuota() -> SubmitResult:
	if run == null:
		return SubmitResult.NOT_ENOUGH
	if run.quotaPaid:
		return SubmitResult.ALREADY_PAID
	var debt := getQuotaTarget()   # samain dengan angka yang kedisplay
	if run.credits < debt:
		return SubmitResult.NOT_ENOUGH
	run.credits -= debt
	run.quotaPaid = true
	saveRun()
	notifyChanged()
	return SubmitResult.OK

func resolveQuota() -> bool:
	if not run.quotaPaid:
		return false
	run.coins += calculatePay(run.credits)   # hitung dulu, sebelum credits diwipe
	run.credits = 0
	run.quotaPaid = false
	run.quotaIndex += 1
	run.daysUntilQuota = daysPerQuota
	return true

func calculatePay(target: int) -> int:
	var exponent = floor(run.credits / target)
	return coinsPay + pow(2, exponent)

func buyItem(id: String) -> bool:
	var item := itemDB.getItem(id)
	if item == null:
		return false
	if not run.shopStock.has(id):
		return false
	if run.coins < item.price:
		return false
	if item.type == ItemData.ItemType.CONSUMABLE and run.consumables.size() >= maxConsumables:
		return false

	run.coins -= item.price
	if item.type == ItemData.ItemType.CONSUMABLE:
		run.consumables.append(id)
	else:
		run.permanentItems.append(id)
		if item.maxCharges > 0:
			run.itemStates[id] = item.maxCharges

	run.shopStock.erase(id)

	saveRun()
	notifyChanged()
	return true

func useConsumable(id: String) -> bool:
	var item := itemDB.getItem(id)
	if item == null:
		return false

	var index := run.consumables.find(id)
	if index == -1:
		return false

	if item.refillsItemId != "":
		if not refillItem(item.refillsItemId):
			return false  # gagal, consumable nggak kepakai
		run.consumables.remove_at(index)
	else:
		run.consumables.remove_at(index)
		run.activeEffects.append({"id": id, "daysLeft": item.durationDays})

	saveRun()
	notifyChanged()
	return true

func refillItem(targetId: String) -> bool:
	if not run.permanentItems.has(targetId):
		return false
	var target := itemDB.getItem(targetId)
	if target == null or getCharges(targetId) >= target.maxCharges:
		return false
	run.itemStates[targetId] = run.itemStates[targetId] + 1
	return true

func tickEffects() -> void:
	for effect in run.activeEffects:
		effect["daysLeft"] -= 1
	run.activeEffects = run.activeEffects.filter(func(e): return e["daysLeft"] > 0)

func changeStress(amount: int) -> void:
	run.stress = clampi(run.stress + amount, 0, maxStress)

func getCharges(id: String) -> int:
	return int(run.itemStates.get(id, 0))

func useCoffeeMachine(id: String) -> bool:
	if getCharges(id) <= 0:
		return false
	run.itemStates[id] = getCharges(id) - 1
	changeStress(-coffeeStressReduction)
	saveRun()
	notifyChanged()
	return true

func say(text: String) -> void:
	dialogueRequested.emit(text)

func sayAndWait(text: String) -> void:
	dialogueRequested.emit(text)
	await dialogueFinished

func hasItem(id: String) -> bool:
	return run != null and run.permanentItems.has(id)

func getCreditMultiplier() -> int:
	if hasItem("manekineko"):
		return manekinekoMultiplier
	return 1

func addCreditsFromPong(baseAmount: int) -> int:
	var gained := baseAmount * getCreditMultiplier()
	run.credits += gained
	saveRun()
	notifyChanged()
	return gained

func shouldForceSpecialEnemy() -> bool:
	return hasItem("omikuji")

func rollShopStock() -> void:
	var ids: Array = []
	for id in itemDB.items.keys():
		var item: ItemData = itemDB.items[id]
		if item.type == ItemData.ItemType.PERMANENT and run.permanentItems.has(id):
			continue
		ids.append(id)
	ids.shuffle()
	run.shopStock.assign(ids.slice(0, shopSize))

func formatYen(coins: int) -> String:
	return "¥%s" % formatThousands(coins * yenPerCoin)

func formatThousands(value: int) -> String:
	var s := str(value)
	var result := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		result = s[i] + result
		count += 1
		if count % 3 == 0 and i > 0:
			result = "," + result
	return result
