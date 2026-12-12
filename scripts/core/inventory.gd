class_name Inventory
extends RefCounted
## Inventario con capacidad total en unidades (0 = sin límite).

signal changed

var capacity := 0
var items: Dictionary = {}


func _init(cap := 0) -> void:
	capacity = cap


## Añade hasta qty unidades; devuelve cuántas entraron (puede ser parcial).
func add(id: String, qty: int) -> int:
	var n := mini(qty, free_space())
	if n <= 0:
		return 0
	items[id] = count(id) + n
	changed.emit()
	return n


## Quita qty unidades; todo o nada.
func remove(id: String, qty: int) -> bool:
	if qty <= 0 or count(id) < qty:
		return false
	var left := count(id) - qty
	if left == 0:
		items.erase(id)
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
	changed.emit()


func to_dict() -> Dictionary:
	return {"capacity": capacity, "items": items.duplicate()}


func load_dict(d: Dictionary) -> void:
	capacity = int(d.get("capacity", capacity))
	items.clear()
	var src: Dictionary = d.get("items", {})
	for k in src:
		if int(src[k]) > 0:
			items[str(k)] = int(src[k])
	changed.emit()
