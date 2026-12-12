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


## Devuelve el id cosechado o "" si no está lista o no cabe.
func harvest(i: int, into: Inventory) -> String:
	if not is_ready(i):
		return ""
	var c := content.crop(plots[i].crop_id)
	if into.add(c.harvest_id, 1) == 0:
		return ""
	if c.regrows:
		plots[i].days_grown = c.days_to_grow - c.regrow_days
	else:
		plots[i].state = PlotState.TILLED
		plots[i].crop_id = ""
		plots[i].days_grown = 0
	return c.harvest_id


func advance_day() -> void:
	for p in plots:
		if p.state == PlotState.PLANTED and p.watered:
			p.days_grown += 1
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
		plots[i] = p


func _usable(i: int) -> bool:
	return i >= 0 and i < unlocked


func _empty_plot() -> Dictionary:
	return {"state": PlotState.EMPTY, "crop_id": "", "days_grown": 0, "watered": false}
