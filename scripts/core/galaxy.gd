class_name Galaxy
extends RefCounted
## Reglas del viaje entre sistemas: distancias, coste del salto, alcance,
## recarga, remolque y aviso de quedarse tirado. No sabe nada de escenas.

## Alcance del motor con la bodega vacía, en años luz.
const BASE_RANGE := 10.0
## Con la bodega llena, el alcance baja este porcentaje.
const LOAD_PENALTY := 0.3
## Años luz que cubre cada célula (el coste se redondea hacia arriba).
const LY_PER_CELL := 5.0
const TOW_BASE := 150
const TOW_PER_HOP := 60
## Junto a estas estrellas se puede recargar gratis.
const RECHARGE_STARS := ["amarilla", "gigante_amarilla", "blanca", "azul"]

const EXCLUSIVE_PER_LY := 0.1
const EXCLUSIVE_MAX := 2.0

var content: ContentDB


func distance(a: String, b: String) -> float:
	return content.system(a).map_position.distance_to(content.system(b).map_position)


func jump_cost(a: String, b: String) -> int:
	return ceili(distance(a, b) / LY_PER_CELL)


## Alcance según lo llena que vaya la bodega (0 = vacía, 1 = llena).
func jump_range(base_range: float, load_fraction: float) -> float:
	return base_range * (1.0 - LOAD_PENALTY * clampf(load_fraction, 0.0, 1.0))


func can_recharge(id: String) -> bool:
	return content.system(id).star_type in RECHARGE_STARS


func sells_cells(id: String) -> bool:
	return cell_station(id) != null


## La estación del sistema que vende células, o null.
func cell_station(id: String) -> StationData:
	for st: StationData in content.system(id).stations:
		if st.sells_cells:
			return st
	return null


## Sistemas a un salto (distancia <= max_range), en orden alfabético.
func neighbors(id: String, max_range: float) -> Array[String]:
	var result: Array[String] = []
	for other: String in _sorted_ids():
		if other != id and distance(id, other) <= max_range:
			result.append(other)
	return result


## Ruta más corta (en saltos) hasta un sistema que vende células, origen incluido.
## Vacía si no hay ruta con ese alcance.
func hops_to_cells(from: String, max_range: float) -> Array[String]:
	var previous := {from: ""}
	var queue: Array[String] = [from]
	while not queue.is_empty():
		var id: String = queue.pop_front()
		if sells_cells(id):
			var path: Array[String] = []
			var step := id
			while step != "":
				path.push_front(step)
				step = previous[step]
			return path
		for n in neighbors(id, max_range):
			if not previous.has(n):
				previous[n] = id
				queue.append(n)
	return []


func tow_cost(hops: int) -> int:
	return TOW_BASE + TOW_PER_HOP * hops


## Si al llegar a "to" con "cells_after" células te quedarías sin forma de conseguir más.
func would_strand(to: String, cells_after: int, max_range: float) -> bool:
	if _refuel_here(to):
		return false
	for n in neighbors(to, max_range):
		if jump_cost(to, n) <= cells_after and _refuel_here(n):
			return false
	return true


## Cuánto más vale una mercancía exclusiva en un sistema: +8 % por año luz desde su origen, hasta el doble.
func exclusive_factor(item: ItemData, system_id: String) -> float:
	if item.exclusive_origin == "" or content.system(item.exclusive_origin) == null or content.system(system_id) == null:
		return 1.0
	return minf(1.0 + EXCLUSIVE_PER_LY * distance(item.exclusive_origin, system_id), EXCLUSIVE_MAX)


func _refuel_here(id: String) -> bool:
	return sells_cells(id) or can_recharge(id)


func _sorted_ids() -> Array:
	var ids := content.systems.keys()
	ids.sort()
	return ids
