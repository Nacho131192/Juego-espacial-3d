class_name Farm
extends RefCounted
## Huerto: parcelas que se labran, siembran, riegan y cosechan.

enum PlotState { EMPTY, TILLED, PLANTED }

const TOTAL_PLOTS := 18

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
	return true


func water(i: int) -> bool:
	if not _usable(i) or plots[i].state != PlotState.PLANTED:
		return false
	plots[i].watered = true
	return true


func is_ready(i: int) -> bool:
	if i < 0 or i >= TOTAL_PLOTS or plots[i].state != PlotState.PLANTED:
		return false
	var c := content.crop(plots[i].crop_id)
	return c != null and plots[i].days_grown >= c.days_to_grow


## Unidades que daría la cosecha: todas si se regó cada día, la mitad si nunca (mínimo 1).
func harvest_amount(i: int) -> int:
	var c := content.crop(plots[i].crop_id)
	if c == null:
		return 0
	var counted: int = plots[i].days_watered + plots[i].days_dry
	var frac := 1.0 if counted == 0 else float(plots[i].days_watered) / counted
	return maxi(1, roundi(c.harvest_qty * (0.5 + 0.5 * frac)))


## Devuelve el id cosechado o "" si no está lista o no caben todas las unidades.
func harvest(i: int, into: Inventory) -> String:
	if not is_ready(i):
		return ""
	var c := content.crop(plots[i].crop_id)
	var qty := harvest_amount(i)
	if into.free_space() < qty:
		return ""
	into.add(c.harvest_id, qty)
	plots[i].days_watered = 0
	plots[i].days_dry = 0
	if c.regrows:
		plots[i].days_grown = c.days_to_grow - c.regrow_days
	else:
		plots[i].state = PlotState.TILLED
		plots[i].crop_id = ""
		plots[i].days_grown = 0
	return c.harvest_id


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
		plots[i] = p


func _usable(i: int) -> bool:
	return i >= 0 and i < unlocked


func _empty_plot() -> Dictionary:
	return {"state": PlotState.EMPTY, "crop_id": "", "days_grown": 0, "watered": false, "days_watered": 0, "days_dry": 0}
