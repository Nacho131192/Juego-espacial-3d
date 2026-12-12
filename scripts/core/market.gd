class_name Market
extends RefCounted
## Precios de la estación: variación diaria y saturación por ventas.

const SATURATION := 0.97
const FLOOR := 0.5

var content: ContentDB
var variation: Dictionary = {}
var sold_today: Dictionary = {}


## Precio de la siguiente unidad vendida.
func sell_price(id: String) -> int:
	var it := content.item(id)
	if it == null:
		return 0
	var sold := int(sold_today.get(id, 0))
	var factor := maxf(float(variation.get(id, 1.0)) * pow(SATURATION, sold), FLOOR)
	return roundi(it.base_price * factor)


## Vende qty unidades cobrando cada una a su precio; devuelve el total.
func sell(id: String, qty: int) -> int:
	var total := 0
	for i in qty:
		total += sell_price(id)
		sold_today[id] = int(sold_today.get(id, 0)) + 1
	return total


func buy_price(id: String) -> int:
	var it := content.item(id)
	if it == null or it.category != "semilla":
		return -1
	return it.base_price


func can_sell(id: String) -> bool:
	var it := content.item(id)
	return it != null and it.category != "semilla"


func advance_day(rng: RandomNumberGenerator) -> void:
	sold_today.clear()
	for id in content.items:
		variation[id] = rng.randf_range(0.9, 1.1)


func to_dict() -> Dictionary:
	return {"variation": variation.duplicate(), "sold": sold_today.duplicate()}


func load_dict(d: Dictionary) -> void:
	variation.clear()
	sold_today.clear()
	var v: Dictionary = d.get("variation", {})
	for k in v:
		variation[str(k)] = float(v[k])
	var s: Dictionary = d.get("sold", {})
	for k in s:
		sold_today[str(k)] = int(s[k])
