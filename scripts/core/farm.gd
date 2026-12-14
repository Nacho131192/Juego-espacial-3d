class_name Farm
extends RefCounted
## Huerto: parcelas que se labran, siembran, riegan y cosechan.

enum PlotState { EMPTY, TILLED, PLANTED }

const TOTAL_PLOTS := 18
const FERTILIZER_ID := "abono"
const SCRAPS_ID := "restos_cosecha"
## Probabilidad de recuperar una semilla al cosechar, sin abono y con abono.
const SEED_CHANCE := 0.1
const SEED_CHANCE_FERTILIZED := 0.4

var content: ContentDB
var unlocked := 6
var plots: Array[Dictionary] = []


func _init() -> void:
	for i in TOTAL_PLOTS:
		plots.append(_empty_plot())


func till(i: int) -> bool:
	if not _usable(i) or plots[i].state != PlotState.EMPTY:
		return false
	plots[i].state = PlotState.TILLED
	return true


func plant(i: int, seed_id: String, from: Inventory) -> bool:
	if not _usable(i) or plots[i].state != PlotState.TILLED:
		return false
	var c := content.crop_for_seed(seed_id)
	if c == null or not from.remove(seed_id, 1):
		return false
	plots[i].state = PlotState.PLANTED
	plots[i].crop_id = c.id
	plots[i].days_grown = 0
	plots[i].days_watered = 0
	plots[i].days_dry = 0
	plots[i].fertilized = false
	return true


func water(i: int) -> bool:
	if not _usable(i) or plots[i].state != PlotState.PLANTED:
		return false
	plots[i].watered = true
	return true


## Echa abono a una parcela plantada: sube la calidad de la cosecha.
func fertilize(i: int, from: Inventory) -> bool:
	if not _usable(i) or plots[i].state != PlotState.PLANTED or plots[i].fertilized:
		return false
	if not from.remove(FERTILIZER_ID, 1):
		return false
	plots[i].fertilized = true
	return true


## Calidad de la cosecha: 0 normal; 1 buena con abono; 2 excelente con abono y regada todos los días.
func harvest_quality(i: int) -> int:
	if not plots[i].fertilized:
		return 0
	return 2 if plots[i].days_dry == 0 else 1


func is_ready(i: int) -> bool:
	if i < 0 or i >= TOTAL_PLOTS or plots[i].state != PlotState.PLANTED:
		return false
	var c := content.crop(plots[i].crop_id)
	return c != null and plots[i].days_grown >= c.days_to_grow


## Cuántas parcelas están listas para cosechar.
func ready_count() -> int:
	var n := 0
	for i in TOTAL_PLOTS:
		if is_ready(i):
			n += 1
	return n


## Unidades que daría la cosecha: todas si se regó cada día, la mitad si nunca (mínimo 1).
func harvest_amount(i: int) -> int:
	var c := content.crop(plots[i].crop_id)
	if c == null:
		return 0
	var counted: int = plots[i].days_watered + plots[i].days_dry
	var frac := 1.0 if counted == 0 else float(plots[i].days_watered) / counted
	return maxi(1, roundi(c.harvest_qty * (0.5 + 0.5 * frac)))


## Cosecha la parcela. Devuelve la clave cosechada (con su calidad) o "" si no
## está lista o no caben todas las unidades. Además, si caben, da 1 de restos y,
## con suerte, una semilla (solo si se pasa "rng"). "day" es el día de la cosecha.
func harvest(i: int, into: Inventory, day := 0, rng: RandomNumberGenerator = null) -> String:
	if not is_ready(i):
		return ""
	var c := content.crop(plots[i].crop_id)
	var qty := harvest_amount(i)
	if into.free_space() < qty:
		return ""
	var key := Stack.key(c.harvest_id, harvest_quality(i))
	into.add(key, qty, day)
	if content.item(SCRAPS_ID) != null:
		into.add(SCRAPS_ID, 1)
	var chance := SEED_CHANCE_FERTILIZED if plots[i].fertilized else SEED_CHANCE
	if rng != null and rng.randf() < chance:
		into.add(c.seed_id, 1)
	plots[i].days_watered = 0
	plots[i].days_dry = 0
	plots[i].fertilized = false
	if c.regrows:
		plots[i].days_grown = c.days_to_grow - c.regrow_days
	else:
		plots[i].state = PlotState.TILLED
		plots[i].crop_id = ""
		plots[i].days_grown = 0
	return key


func advance_day() -> void:
	for i in TOTAL_PLOTS:
		var p := plots[i]
		# Crece aunque no se riegue; solo cuentan los días hasta que está lista.
		if p.state == PlotState.PLANTED and not is_ready(i):
			p.days_grown += 1
			if p.watered:
				p.days_watered += 1
			else:
				p.days_dry += 1
		p.watered = false


func unlock_all() -> void:
	unlocked = TOTAL_PLOTS


func to_dict() -> Dictionary:
	return {"unlocked": unlocked, "plots": plots.duplicate(true)}


func load_dict(d: Dictionary) -> void:
	unlocked = int(d.get("unlocked", 6))
	var src: Array = d.get("plots", [])
	for i in TOTAL_PLOTS:
		var p := _empty_plot()
		if i < src.size() and src[i] is Dictionary:
			p.state = int(src[i].get("state", PlotState.EMPTY))
			p.crop_id = str(src[i].get("crop_id", ""))
			p.days_grown = int(src[i].get("days_grown", 0))
			p.watered = bool(src[i].get("watered", false))
			p.days_watered = int(src[i].get("days_watered", 0))
			p.days_dry = int(src[i].get("days_dry", 0))
			p.fertilized = bool(src[i].get("fertilized", false))
		plots[i] = p


func _usable(i: int) -> bool:
	return i >= 0 and i < unlocked


func _empty_plot() -> Dictionary:
	return {"state": PlotState.EMPTY, "crop_id": "", "days_grown": 0, "watered": false, "days_watered": 0, "days_dry": 0, "fertilized": false}
