class_name Market
extends RefCounted
## Mercados de las estaciones. Cada estación lleva sus propios precios:
## su tipo (qué produce y qué necesita), una variación diaria, la presión de
## lo que le compras y le vendes, y su estado (escasez o excedente).

## Cada unidad que vendes baja el precio; cada una que compras lo sube.
const SELL_PRESSURE := 0.97
const BUY_PRESSURE := 1.01
const MIN_PRESSURE := 0.5
const MAX_PRESSURE := 1.6
## Cada día la presión recupera esta parte del camino hacia lo normal (2–3 días).
const RECOVERY := 0.4
## Lo que una estación produce lo paga y lo vende barato; lo que necesita lo paga caro.
const PRODUCE_FACTOR := 0.7
const NEED_FACTOR := 1.4
## La estación te vende un poco más caro de lo que te paga: no hay negocio sin viajar.
const BUY_MARGIN := 1.15
## Estados de estación: probabilidad diaria de entrar en uno, duración y efecto.
const STATE_CHANCE := 0.1
const STATE_MIN_DAYS := 3
const STATE_MAX_DAYS := 5
const SCARCITY_FACTOR := 1.6
const SURPLUS_FACTOR := 0.6
const STATE_GROUPS := ["comida", "minerales", "piezas", "lujo", "energia"]
const GROUP_TEXT := {"comida": "comida", "minerales": "minerales", "piezas": "piezas", "lujo": "artículos de lujo", "energia": "energía"}
## Unidades de su mercancía exclusiva que cada estación tiene al día.
const EXCLUSIVE_STOCK := 10
## Flecha de tendencia: a partir de este desvío del precio normal.
const TREND_THRESHOLD := 0.05

var content: ContentDB
var galaxy: Galaxy
## Amplitud de la variación diaria (0.1 = ±10 %). Las pruebas la ponen a 0.
var variation_range := 0.1
## id de estación → {"variation": {id: float}, "pressure": {id: float}, "state": {}}
var stations: Dictionary = {}


func can_sell(id: String) -> bool:
	var it := content.item(id)
	return it != null and it.category != "semilla"


## Lo que la estación te paga por la siguiente unidad.
func price(station: StationData, id: String) -> int:
	return roundi(_unit(station, id))


## Lo que cobrarías por la siguiente unidad con ese multiplicador (sin vender).
func sell_preview(station: StationData, id: String, multiplier := 1.0) -> int:
	return roundi(_unit(station, id) * multiplier)


## Vende qty unidades, cada una a su precio; devuelve el total.
## "multiplier" lo pone quien llama (calidad, frescura…).
func sell(station: StationData, id: String, qty: int, multiplier := 1.0) -> int:
	var total := 0
	for i in qty:
		total += roundi(_unit(station, id) * multiplier)
		_push(station, id, SELL_PRESSURE)
	return total


## Precio al que la estación te vende la siguiente unidad, o -1 si no la vende.
func buy_price(station: StationData, id: String) -> int:
	if not sells(station, id) or stock_left(station, id) == 0:
		return -1
	var it := content.item(id)
	if it.category == "semilla":
		return it.base_price
	var p := float(_state(station.id).pressure.get(id, 1.0))
	return roundi(_unit(station, id) / p * maxf(p, 1.0) * BUY_MARGIN)


## Lo que costaría comprar qty unidades ahora (sin comprarlas).
func buy_cost(station: StationData, id: String, qty: int) -> int:
	return _buy(station, id, qty, false)


## Compra qty unidades; devuelve el coste total y sube el precio.
func buy(station: StationData, id: String, qty: int) -> int:
	return _buy(station, id, qty, true)


## Unidades que quedan hoy de ese objeto: -1 si no tiene límite (solo las exclusivas lo tienen).
func stock_left(station: StationData, id: String) -> int:
	var it := content.item(id)
	if it == null or it.group != "exclusiva" or not id in station.sells_items:
		return -1
	return maxi(EXCLUSIVE_STOCK - int(_state(station.id).get("sold", {}).get(id, 0)), 0)


## ¿Vende esta estación ese objeto? Solo lo que está en su lista (sells_items).
## Lo que "produce" decide el precio, no el surtido: así cada estación vende pocas cosas y propias.
func sells(station: StationData, id: String) -> bool:
	return content.item(id) != null and id in station.sells_items


## Objetos que vende la estación, en el orden de su lista.
func goods(station: StationData) -> Array[String]:
	var out: Array[String] = []
	for id in station.sells_items:
		if content.item(id) != null:
			out.append(id)
	return out


## -1, 0 o 1: el precio está por debajo, en lo normal o por encima.
func trend(station: StationData, id: String) -> int:
	var st := _state(station.id)
	var k: float = float(st.variation.get(id, 1.0)) * float(st.pressure.get(id, 1.0))
	if k > 1.0 + TREND_THRESHOLD:
		return 1
	if k < 1.0 - TREND_THRESHOLD:
		return -1
	return 0


## Día nuevo: variación diaria y recuperación de la presión, estación por estación.
func advance_day(day: int, galaxy_seed: int) -> void:
	for station_id: String in content.stations:
		var st := _state(station_id)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([galaxy_seed, station_id, day])
		var ids := content.items.keys()
		ids.sort()
		st.variation = {}
		st.sold = {}
		for id: String in ids:
			st.variation[id] = rng.randf_range(1.0 - variation_range, 1.0 + variation_range)
		for id in st.pressure.keys():
			var p := 1.0 + (float(st.pressure[id]) - 1.0) * (1.0 - RECOVERY)
			if absf(p - 1.0) < 0.005:
				st.pressure.erase(id)
			else:
				st.pressure[id] = p
		_advance_state(content.station(station_id), st, rng)


## Estado actual de la estación: {} o {"kind", "group", "days_left"}.
func state_of(station_id: String) -> Dictionary:
	return _state(station_id).state


func set_state(station_id: String, kind: String, group: String, days: int) -> void:
	_state(station_id).state = {"kind": kind, "group": group, "days_left": days}


## Texto del estado para la estación y el mapa ("" si no hay).
func state_text(station_id: String) -> String:
	var s := state_of(station_id)
	if s.is_empty():
		return ""
	var group: String = GROUP_TEXT.get(s.group, s.group)
	if s.kind == "escasez":
		return "Escasez de %s: paga más" % group
	return "Excedente de %s: vende más barato" % group


func _advance_state(station: StationData, st: Dictionary, rng: RandomNumberGenerator) -> void:
	if not st.state.is_empty():
		st.state.days_left = int(st.state.days_left) - 1
		if st.state.days_left <= 0:
			st.state = {}
		return
	if rng.randf() >= STATE_CHANCE:
		return
	var scarce: Array = STATE_GROUPS.filter(func(g): return not g in station.produces)
	var surplus: Array = STATE_GROUPS.filter(func(g): return g in station.produces)
	var kind := "escasez"
	if not surplus.is_empty() and (scarce.is_empty() or rng.randf() < 0.5):
		kind = "excedente"
	var pool := surplus if kind == "excedente" else scarce
	st.state = {"kind": kind, "group": pool[rng.randi() % pool.size()],
		"days_left": rng.randi_range(STATE_MIN_DAYS, STATE_MAX_DAYS)}


func to_dict() -> Dictionary:
	return {"stations": stations.duplicate(true)}


## Carga los mercados. El formato de la Etapa 1 (un solo mercado) se ignora.
func load_dict(d: Dictionary) -> void:
	stations = {}
	var src = d.get("stations", {})
	if not src is Dictionary:
		return
	for station_id in src:
		if content.station(str(station_id)) == null or not src[station_id] is Dictionary:
			continue
		var st := _state(str(station_id))
		for field in ["variation", "pressure", "sold"]:
			var values = src[station_id].get(field, {})
			if values is Dictionary:
				for k in values:
					st[field][str(k)] = float(values[k])
		var state = src[station_id].get("state", {})
		if state is Dictionary and state.has("kind") and state.has("group"):
			st.state = {"kind": str(state.kind), "group": str(state.group), "days_left": int(state.get("days_left", 1))}


# ---------------------------------------------------------------- Interno

func _state(station_id: String) -> Dictionary:
	if not stations.has(station_id):
		stations[station_id] = {"variation": {}, "pressure": {}, "state": {}, "sold": {}}
	return stations[station_id]


## Precio sin redondear de la siguiente unidad que te compra la estación.
func _unit(station: StationData, id: String) -> float:
	var it := content.item(id)
	if it == null:
		return 0.0
	var st := _state(station.id)
	return it.base_price * _factor(station, it) * float(st.variation.get(id, 1.0)) * float(st.pressure.get(id, 1.0))


## Factor fijo de la estación para ese objeto: tipo de estación o distancia (exclusivas).
func _factor(station: StationData, it: ItemData) -> float:
	if it.group == "exclusiva":
		return galaxy.exclusive_factor(it, content.station_system(station.id)) if galaxy else 1.0
	var k := 1.0
	if it.group in station.produces:
		k = PRODUCE_FACTOR
	elif it.group in station.needs:
		k = NEED_FACTOR
	var state: Dictionary = _state(station.id).state
	if not state.is_empty() and state.group == it.group:
		k *= SCARCITY_FACTOR if state.kind == "escasez" else SURPLUS_FACTOR
	return k


func _push(station: StationData, id: String, k: float) -> void:
	var st := _state(station.id)
	st.pressure[id] = clampf(float(st.pressure.get(id, 1.0)) * k, MIN_PRESSURE, MAX_PRESSURE)


func _buy(station: StationData, id: String, qty: int, apply: bool) -> int:
	if not sells(station, id):
		return 0
	var it := content.item(id)
	if it.category == "semilla":
		return it.base_price * qty
	var st := _state(station.id)
	if it.group == "exclusiva":
		# Existencias limitadas en vez de precio que sube.
		var n := mini(qty, stock_left(station, id))
		if apply:
			st.sold[id] = int(st.sold.get(id, 0)) + n
		return roundi(_unit(station, id) * BUY_MARGIN) * n
	var before: float = float(st.pressure.get(id, 1.0))
	var total := 0
	for i in qty:
		# Si acabas de hundir el precio vendiendo, recomprar no sale más barato de lo normal.
		var p := float(st.pressure.get(id, 1.0))
		total += roundi(_unit(station, id) / p * maxf(p, 1.0) * BUY_MARGIN)
		_push(station, id, BUY_PRESSURE)
	if not apply:
		st.pressure[id] = before
	return total
