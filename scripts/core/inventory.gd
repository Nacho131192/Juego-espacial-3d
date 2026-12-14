class_name Inventory
extends RefCounted
## Inventario con capacidad total en unidades (0 = sin límite).

signal changed

var capacity := 0
var items: Dictionary = {}
## Día medio de cosecha de cada montón (para la frescura). Los montones sin fecha no caducan.
var born: Dictionary = {}


func _init(cap := 0) -> void:
	capacity = cap


## Añade hasta qty unidades; devuelve cuántas entraron (puede ser parcial).
## "born_day" es el día de cosecha: al juntar unidades de días distintos se promedia.
func add(id: String, qty: int, born_day := NAN) -> int:
	var n := mini(qty, free_space())
	if n <= 0:
		return 0
	var had := count(id)
	if not is_nan(born_day):
		if had == 0:
			born[id] = born_day
		elif born.has(id):
			born[id] = (float(born[id]) * had + born_day * n) / (had + n)
	items[id] = had + n
	changed.emit()
	return n


## Día medio de cosecha del montón, o NAN si no consta.
func born_of(id: String) -> float:
	return float(born[id]) if born.has(id) else NAN


## Pasa hasta qty unidades a otro inventario, con su día de cosecha. Devuelve cuántas pasaron.
func move(id: String, qty: int, to: Inventory) -> int:
	var moved := to.add(id, mini(qty, count(id)), born_of(id))
	if moved > 0:
		remove(id, moved)
	return moved


## Quita qty unidades; todo o nada.
func remove(id: String, qty: int) -> bool:
	if qty <= 0 or count(id) < qty:
		return false
	var left := count(id) - qty
	if left == 0:
		items.erase(id)
		born.erase(id)
	else:
		items[id] = left
	changed.emit()
	return true


func count(id: String) -> int:
	return int(items.get(id, 0))


func total() -> int:
	var t := 0
	for k in items:
		t += int(items[k])
	return t


func free_space() -> int:
	if capacity <= 0:
		return 1 << 30
	return maxi(capacity - total(), 0)


func has_all(req: Dictionary) -> bool:
	for k in req:
		if count(k) < int(req[k]):
			return false
	return true


func clear() -> void:
	items.clear()
	born.clear()
	changed.emit()


func to_dict() -> Dictionary:
	return {"capacity": capacity, "items": items.duplicate(), "born": born.duplicate()}


func load_dict(d: Dictionary) -> void:
	capacity = int(d.get("capacity", capacity))
	items.clear()
	var src: Dictionary = d.get("items", {})
	for k in src:
		if int(src[k]) > 0:
			items[str(k)] = int(src[k])
	born.clear()
	var days = d.get("born", {})
	if days is Dictionary:
		for k in days:
			if items.has(str(k)):
				born[str(k)] = float(days[k])
	changed.emit()
