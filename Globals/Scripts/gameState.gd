extends Node

var run: RunState
signal runChanged
signal dialogueRequested(text: String)

const quotaTargets: Array[int] = [100, 400, 1000, 3000, 8000]
const daysPerQuota: int = 3
const coinsPay: int = 5
const maxStress: int = 10
const coffeeStressReduction: int = 3
const maxConsumables: int = 5

func newRun() -> void:
	run = RunState.new()
	run.credits = 10
	run.save()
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
	run.currentDay += 1
	run.daysUntilQuota -= 1
	tickEffects()
	changeStress(1)
	if run.daysUntilQuota <= 0:
		if not payQuota():
			endRun()
			# pindah ke scene game over
			return
	saveRun()
	notifyChanged()

func payQuota() -> bool:
	var target := getQuotaTarget()
	if run.credits < target:
		return false
	run.credits = 0
	run.coins += calculatePay(target)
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
