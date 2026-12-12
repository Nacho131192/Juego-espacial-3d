class_name Factory
extends RefCounted
## Una máquina de fábrica que procesa una receta cada vez.

var content: ContentDB
var recipe_id := ""
var minutes_left := 0.0
var output_ready := false
## Cuántas veces se repite la receta en este encargo.
var batches := 1


func can_start(id: String, from: Inventory, times := 1) -> bool:
	var r := content.recipe(id)
	return r != null and times >= 1 and not is_busy() and from.has_all(_scaled(r.inputs, times))


## Empieza la receta "times" veces seguidas: consume todo y tarda times × minutos.
func start(id: String, from: Inventory, times := 1) -> bool:
	if not can_start(id, from, times):
		return false
	var r := content.recipe(id)
	var req := _scaled(r.inputs, times)
	for k in req:
		from.remove(k, req[k])
	recipe_id = id
	batches = times
	minutes_left = r.minutes * times
	output_ready = false
	return true


func advance(minutes: float) -> void:
	if recipe_id == "" or output_ready:
		return
	minutes_left = maxf(minutes_left - minutes, 0.0)
	if minutes_left <= 0.0:
		output_ready = true


## Ocupada si hay receta en curso o un producto sin recoger.
func is_busy() -> bool:
	return recipe_id != ""


func collect(into: Inventory) -> bool:
	if not output_ready:
		return false
	var r := content.recipe(recipe_id)
	if into.free_space() < r.output_qty * batches:
		return false
	into.add(r.output_id, r.output_qty * batches)
	recipe_id = ""
	output_ready = false
	minutes_left = 0.0
	batches = 1
	return true


static func _scaled(inputs: Dictionary, times: int) -> Dictionary:
	var req := {}
	for k in inputs:
		req[k] = int(inputs[k]) * times
	return req


func to_dict() -> Dictionary:
	return {"recipe": recipe_id, "minutes_left": minutes_left, "ready": output_ready, "batches": batches}


func load_dict(d: Dictionary) -> void:
	recipe_id = str(d.get("recipe", ""))
	minutes_left = float(d.get("minutes_left", 0.0))
	output_ready = bool(d.get("ready", false))
	batches = maxi(int(d.get("batches", 1)), 1)
