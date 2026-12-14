class_name Factory
extends RefCounted
## Una máquina de fábrica que procesa una receta cada vez.

## Modos de trabajo: [multiplicador de tiempo, cambio de calidad].
const MODES := {"normal": [1.0, 0], "rapido": [0.5, -1], "cuidadoso": [2.0, 1]}
const MODE_NAMES := {
	"normal": "Normal",
	"rapido": "Rápido: la mitad de tiempo, baja la calidad",
	"cuidadoso": "Cuidadoso: el doble de tiempo, sube la calidad",
}

var content: ContentDB
var recipe_id := ""
var minutes_left := 0.0
var output_ready := false
## Cuántas veces se repite la receta en este encargo.
var batches := 1
## Modo de trabajo y calidad de los ingredientes de este encargo.
var mode := "normal"
var quality := 0


func can_start(id: String, from: Inventory, times := 1, work_mode := "normal") -> bool:
	var r := content.recipe(id)
	return r != null and times >= 1 and MODES.has(work_mode) and not is_busy() \
		and from.has_all(_scaled(r.inputs, times))


## Empieza la receta "times" veces seguidas: consume todo y tarda times × minutos
## (la mitad en modo rápido, el doble en cuidadoso). "input_quality" es la calidad
## más baja de los ingredientes; el modo la baja o la sube un nivel.
func start(id: String, from: Inventory, times := 1, work_mode := "normal", input_quality := 0) -> bool:
	if not can_start(id, from, times, work_mode):
		return false
	var r := content.recipe(id)
	var req := _scaled(r.inputs, times)
	for k in req:
		from.remove(k, req[k])
	recipe_id = id
	batches = times
	mode = work_mode
	quality = clampi(input_quality, 0, Stack.MAX_QUALITY)
	minutes_left = r.minutes * times * float(MODES[mode][0])
	output_ready = false
	return true


## Clave del producto de este encargo, con su calidad ("" si no hay encargo).
func output_key() -> String:
	var r := content.recipe(recipe_id)
	if r == null:
		return ""
	if not Stack.is_graded(content.item(r.output_id)):
		return r.output_id
	return Stack.key(r.output_id, clampi(quality + int(MODES.get(mode, MODES.normal)[1]), 0, Stack.MAX_QUALITY))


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
	into.add(output_key(), r.output_qty * batches)
	recipe_id = ""
	output_ready = false
	minutes_left = 0.0
	batches = 1
	mode = "normal"
	quality = 0
	return true


static func _scaled(inputs: Dictionary, times: int) -> Dictionary:
	var req := {}
	for k in inputs:
		req[k] = int(inputs[k]) * times
	return req


func to_dict() -> Dictionary:
	return {"recipe": recipe_id, "minutes_left": minutes_left, "ready": output_ready, "batches": batches,
		"mode": mode, "quality": quality}


func load_dict(d: Dictionary) -> void:
	recipe_id = str(d.get("recipe", ""))
	minutes_left = float(d.get("minutes_left", 0.0))
	output_ready = bool(d.get("ready", false))
	batches = maxi(int(d.get("batches", 1)), 1)
	var m := str(d.get("mode", "normal"))
	mode = m if MODES.has(m) else "normal"
	quality = clampi(int(d.get("quality", 0)), 0, Stack.MAX_QUALITY)
