extends Node

var run: RunState
signal runChanged

const quotaTargets: Array[int] = [100, 400, 1000, 3000, 8000]
const daysPerQuota: int = 3
const coinsPay: int = 5

func newRun() -> void:
	run = RunState.new()
	run.credits = 10
	run.save()

func continueRun() -> bool:
	run = RunState.load()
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

	run.coins -= item.price
	if item.type == ItemData.ItemType.CONSUMABLE:
		run.consumables.append(id)
	else:
		run.permanentItems.append(id)

	saveRun()
	notifyChanged()
	return true

func useConsumable(id: String) -> bool:
	var index := run.consumables.find(id)
	if index == -1:
		return false

	run.consumables.remove_at(index)
	var item := itemDB.getItem(id)
	if item:
		run.activeEffects.append({"id": id, "daysLeft": item.durationDays})

	saveRun()
	notifyChanged()
	return true

func tickEffects() -> void:
	for effect in run.activeEffects:
		effect["daysLeft"] -= 1
	run.activeEffects = run.activeEffects.filter(func(e): return e["daysLeft"] > 0)
	
	
	
