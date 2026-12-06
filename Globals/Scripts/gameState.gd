extends Node

var run: RunState

signal runChanged
signal dialogueRequested(text: String)
signal shopToggled
signal dialogueFinished
signal gameOverTriggered
signal dialogueHideRequested
signal inputLockChanged(locked: bool)
signal endingTriggered

const quotaTargets: Array[int] = [10000, 40000, 100000, 300000, 800000, 2000000, 5000000, 10000000]
const daysPerQuota: int = 3
const coinsPay: int = 5
const maxStress: int = 10
const coffeeStressReduction: int = 3
const maxConsumables: int = 5
const manekinekoMultiplier: int = 20
const shopSize: int = 5
const yenPerCoin: int = 100
var lastRunSummary: Dictionary = {}
var inputLocked := false

var endingKeyTaken := false   # in-memory, hidup selama game jalan
var runFinished := false

enum SubmitResult { OK, NOT_ENOUGH, ALREADY_PAID }

func newRun() -> void:
	run = RunState.new()
	run.credits = 10
	inputLocked = false
	runFinished = false
	endingKeyTaken = false
	run.pongPlayed = false
	run.save()
	rollShopStock()
	notifyChanged()

func continueRun() -> bool:
	run = RunState.load()
	inputLocked = false
	runFinished = false
	endingKeyTaken = false
	notifyChanged()
	return run != null

func saveRun() -> void:
	if run and not runFinished:   # ganti kondisi lama
		run.save()

func isEndingUnlocked() -> bool:
	return run != null and run.quotaIndex >= quotaTargets.size()

func triggerEnding() -> void:
	runFinished = true
	lastRunSummary = {
		"day": run.currentDay - 1,
		"quota": quotaTargets.size(),   # bukan quotaIndex + 1, karena di sini quotaIndex sudah 5
		"ending": true,
	}
	setInputLocked(true)
	RunState.deleteSave()
	endingTriggered.emit()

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

func endDay() -> bool:
	if run == null:
		return false
	run.pongPlayed = false
	run.currentDay += 1
	run.daysUntilQuota -= 1
	var stressGain := int(round(1 * getStressMultiplier()))
	tickEffects()
	changeStress(stressGain)

	if run.daysUntilQuota <= 0:
		if not resolveQuota():
			triggerGameOver()
			return true
	
	rollShopStock()
	saveRun()
	notifyChanged()
	return false

func triggerGameOver() -> void:
	lastRunSummary = {
		"day": run.currentDay - 1,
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
	var price := getPrice(id)
	if not run.shopStock.has(id):
		return false
	if run.coins < item.price:
		return false
	if item.type == ItemData.ItemType.CONSUMABLE and run.consumables.size() >= maxConsumables:
		return false
	run.coins -= price
	if item.type == ItemData.ItemType.CONSUMABLE:
		run.consumables.append(id)
	else:
		run.permanentItems.append(id)
		if item.maxCharges > 0:
			run.itemStates[id] = item.maxCharges

	run.shopStock.erase(id)
	# voucher (bukan "all") terpakai di pembelian pertama
	run.activeDiscounts = run.activeDiscounts.filter(func(d): return d["all"])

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
	elif item.shopDiscountMult != 1.0:
		run.pendingDiscounts.append({
			"mult": item.shopDiscountMult,
			"all": item.discountAllItems,
		})
		run.consumables.remove_at(index)
	else:
		run.consumables.remove_at(index)
		var entry := {"id": id, "daysLeft": item.durationDays}
		if item.rollsD20:
			entry["roll"] = randi_range(1, 20)
		run.activeEffects.append(entry)
		if item.instantCreditMult != 1.0:
			run.credits = int(round(run.credits * item.instantCreditMult))
	
	if item.useSound != "":
		audio.play(item.useSound)
	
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
	audio.play("gulp")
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

func getCreditMultiplier() -> float:
	var m := 1.0
	if hasItem("manekineko"):
		m *= manekinekoMultiplier
	for e in run.activeEffects:
		var item := itemDB.getItem(e["id"])
		if item:
			m *= item.creditMult
		if e.has("roll"):
			m *= float(e["roll"])
		if e.get("yakuzaDefeated", false):
			m *= item.creditMultAfterYakuza
	return m

func addCreditsFromPong(baseAmount: int) -> int:
	var gained := int(round(baseAmount * getCreditMultiplier()))
	run.credits += gained
	saveRun()
	notifyChanged()
	return gained

func shouldForceSpecialEnemy() -> bool:
	return hasItem("omikuji")

func rollShopStock() -> void:
	var ids: Array = []
	run.activeDiscounts = run.pendingDiscounts.duplicate()
	run.pendingDiscounts.clear()
	for id in itemDB.items.keys():
		var item: ItemData = itemDB.items[id]
		if item.type == ItemData.ItemType.PERMANENT and run.permanentItems.has(id):
			continue
		ids.append(id)
	ids.shuffle()
	run.shopStock.assign(ids.slice(0, shopSize))

func getPrice(id: String) -> int:
	var item := itemDB.getItem(id)
	if item == null:
		return 0
	var m := 1.0
	for d in run.activeDiscounts:
		m *= float(d["mult"])
	return maxi(1, roundi(item.price * m))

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

func getStressMultiplier() -> float:
	var m := 1.0
	for e in run.activeEffects:
		var item := itemDB.getItem(e["id"])
		if item:
			m *= item.stressMult
	return m

func notifyYakuzaDefeated() -> void:
	for e in run.activeEffects:
		e["yakuzaDefeated"] = true
	saveRun()

func getTimeScale() -> float:
	var s := 1.0
	if run == null:
		return s
	for e in run.activeEffects:
		var item := itemDB.getItem(e["id"])
		if item:
			s *= item.timeScale
	if run.stress > 3:
		s *= 1.5
	return s

func setInputLocked(value: bool) -> void:
	inputLocked = value
	inputLockChanged.emit(value)

func markPongPlayed() -> void:
	run.pongPlayed = true
	saveRun()
