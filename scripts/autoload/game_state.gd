extends Node
## Estado de la partida y reglas del juego (autoload "GameState").
## Las escenas leen y modifican este estado; él hace avanzar el tiempo.

## La nave equipada ha cambiado (módulos montados o desmontados) o el reparto de potencia.
signal ship_changed
signal shield_changed(value: float, max_value: float)
signal day_started(day: int)
signal passed_out
signal credits_changed(value: int)
signal hull_changed(value: int, max_value: int)

const START_CREDITS := 500
const HOLD_START := 20
const START_SHIP := "caza"
## Escudo: empieza a recargarse tras 6 s sin daño, a un 10 % de su máximo por segundo.
const SHIELD_DELAY := 6.0
const SHIELD_REGEN := 0.10
## Reparto de potencia (tecla V).
const POWER_MODES := ["equilibrado", "motores", "escudo"]
const POWER_NAMES := {"equilibrado": "Equilibrado", "motores": "Motores", "escudo": "Escudo"}
## Lo que se devuelve al vender un módulo guardado.
const MODULE_RESALE := 0.8
## Partidas de la versión 3: cada mejora comprada pasa a ser un módulo montado.
const UPGRADE_MIGRATION := {
	"bodega_ampliada": ["int_1", "bodega_3"],
	"escudo_reforzado": ["int_2", "blindaje_1"],
	"laser_minero_mk2": ["tool_1", "laser_minero_mk2_1"],
	"motor_salto": ["core_salto", "salto_2a"],
}
const BACKPACK := 30
const STORAGE_START := 200
const STORAGE_REPAIRED := 500
const REPAIR_PLATES := 10
const DEATH_REPAIR_COST := 300
const PASS_OUT_PERCENT := 0.05
const PASS_OUT_MAX := 500
## Créditos por punto de casco reparado en la estación.
const HULL_REPAIR_PER_POINT := 3
const START_ITEMS := {"semilla_brote": 10, "semilla_calabaza": 4}
## Con qué empieza la bodega de la nave: células para el primer viaje.
const START_HOLD := {"celula_energia": 2}
## Días que guarda el libro de cuentas.
const LEDGER_DAYS := 7
const LEDGER_KINDS := ["granja", "mineria", "comercio", "piratas"]
const LEDGER_NAMES := {"granja": "Granja y fábrica", "mineria": "Minería", "comercio": "Comercio", "piratas": "Piratas"}
const HOME_SYSTEM := "brasa"
const HOME_STATION := "ojo_de_ambar"
## Precio de los rumores y de cuántos sistemas hablan.
const RUMOR_PRICE := 50
const RUMOR_SYSTEMS := 3
## Frescura: lo que pierde un fresco por día pasado y su valor mínimo.
const STALE_PER_DAY := 0.1
const MIN_FRESHNESS := 0.4
const CELL_ID := "celula_energia"
## Minutos de juego junto a una estrella para recargar una célula.
const RECHARGE_MINUTES_PER_CELL := 120.0

var content: ContentDB
var clock: GameClock
var farm: Farm
var factory: Factory
var market: Market
var galaxy: Galaxy
var backpack: Inventory
var hold: Inventory
var storage: Inventory

var player_name := ""
var credits := 0
var hull := 100
var max_hull := 100
var mining_power := 1.0
## La nave que usas, con sus módulos (ver scripts/core/loadout.gd).
var ship: Loadout
## Módulos desmontados que tienes guardados (se montan desde cualquier Taller).
var stored_modules: Array[String] = []
## Naves guardadas en la base (las que no usas): id de nave -> {"ship", "hold", "hull"}.
var hangar: Dictionary = {}
## Puntos de escudo que quedan.
var shield := 0.0
## Reparto de potencia actual. No se guarda: cada partida empieza en equilibrado.
var power_mode := "equilibrado"
var _since_damage := 999.0
var flags: Dictionary = {}
## "base" o "space": dónde aparece el jugador al cargar.
var location := "base"
var ship_position := Vector3.ZERO
## De dónde viene la nave al entrar al espacio: "base", "station" o "" (no se guarda).
var arrival := ""
## El reloj solo corre cuando es true (en partida, no en el menú).
var running := false
## La escena de espacio lo registra para guardar la posición de la nave al dormir.
var location_provider: Callable
var rng := RandomNumberGenerator.new()
var save: Node
## Lo que pasó mientras dormías (se vacía al empezar a dormir y se muestra al despertar).
var night_report: Array[String] = []

## Sistema donde está la nave y estación donde está atracada (si lo está).
var system_id := HOME_SYSTEM
var station_id := ""
var visited: Array[String] = []
## Lo que debes (por un remolque); se descuenta solo de lo que ganas.
var debt := 0
## Semilla de la partida: varía los detalles de cada sistema.
var galaxy_seed := 1
var recharge_minutes := 0.0
## Piratas derribados hoy en cada sistema: id → {"day": int, "count": int}.
var pirates_down: Dictionary = {}
## Alcance extra del motor (mejoras, parte 2).
## Lo que sabes del mercado de cada estación: id → {"day": int, "state": String}.
## Se aprende al atracar o comprando rumores.
var known: Dictionary = {}
## Libro de cuentas: día → {"granja", "mineria", "comercio", "piratas"}.
var ledger: Dictionary = {}
## Unidades compradas en estaciones que aún no has vendido (id → cantidad).
var bought: Dictionary = {}


func _ready() -> void:
	if content == null:
		content = ContentDB.new()
		content.load_all()
	galaxy = Galaxy.new()
	galaxy.content = content
	if save == null:
		var tree := Engine.get_main_loop() as SceneTree
		if tree and tree.root:
			save = tree.root.get_node_or_null("SaveManager")
	rng.randomize()
	reset()


func _process(delta: float) -> void:
	tick(delta)


func reset() -> void:
	clock = GameClock.new()
	farm = Farm.new()
	farm.content = content
	factory = Factory.new()
	factory.content = content
	market = Market.new()
	market.content = content
	market.galaxy = galaxy
	backpack = Inventory.new(BACKPACK)
	hold = Inventory.new(HOLD_START)
	ship = Loadout.from_ship(content, START_SHIP)
	stored_modules = []
	hangar = {"mula": _new_hangar_entry("mula", START_HOLD)}
	shield = 0.0
	power_mode = "equilibrado"
	_since_damage = 999.0
	storage = Inventory.new(STORAGE_START)
	player_name = ""
	credits = START_CREDITS
	hull = 100
	max_hull = 100
	mining_power = 1.0
	flags = {}
	location = "base"
	ship_position = Vector3.ZERO
	location_provider = Callable()
	system_id = HOME_SYSTEM
	station_id = ""
	visited = [HOME_SYSTEM]
	debt = 0
	galaxy_seed = 1
	recharge_minutes = 0.0
	pirates_down = {}
	known = {}
	ledger = {}
	bought = {}
	apply_ship()


func new_game(name: String) -> void:
	reset()
	player_name = name
	galaxy_seed = maxi(rng.randi() & 0x7fffffff, 1)
	for id in START_ITEMS:
		storage.add(id, START_ITEMS[id])
	for id in START_HOLD:
		hold.add(id, START_HOLD[id])
	market.advance_day(clock.day, galaxy_seed)
	running = true


func tick(real_seconds: float) -> void:
	if not running:
		return
	var minutes := clock.tick(real_seconds)
	factory.advance(minutes)
	if clock.is_over():
		pass_out()


## Pasa al día siguiente y guarda.
func sleep() -> void:
	night_report.clear()
	if location_provider.is_valid():
		location_provider.call()
	var was_ready := factory.output_ready
	factory.advance(clock.minutes_until_morning())
	if factory.output_ready and not was_ready:
		night_report.append("La fábrica terminó: %s ×%d" % [content.label(factory.output_key()), factory.batches])
	farm.advance_day()
	clock.start_next_day()
	market.advance_day(clock.day, galaxy_seed)
	day_started.emit(clock.day)
	if save:
		save.save_game(to_dict())
		night_report.push_front("Partida guardada")


## Agotamiento: pierdes el 5 % de los créditos (máx. 500) y duermes donde estés.
func pass_out() -> void:
	add_credits(-mini(floori(credits * PASS_OUT_PERCENT), PASS_OUT_MAX))
	passed_out.emit()
	sleep()


## La nave fue destruida: pierdes la carga y pagas la reparación. No guarda.
func ship_destroyed() -> void:
	hold.clear()
	add_credits(-mini(credits, DEATH_REPAIR_COST))
	set_hull(max_hull)
	shield = ship.shield_max()
	location = "base"
	system_id = HOME_SYSTEM
	station_id = ""
	bought = {}


func set_hull(value: int) -> void:
	hull = clampi(value, 0, max_hull)
	hull_changed.emit(hull, max_hull)


## Lo que ganas paga primero la deuda.
func add_credits(n: int) -> void:
	if n > 0 and debt > 0:
		var paid := mini(n, debt)
		debt -= paid
		n -= paid
	credits = maxi(credits + n, 0)
	credits_changed.emit(credits)


func add_debt(n: int) -> void:
	debt = maxi(debt + n, 0)


# ---------------------------------------------------------------- Galaxia

func current_system() -> SystemData:
	return content.system(system_id)


func current_station() -> StationData:
	return content.station(station_id)


func cells() -> int:
	return hold.count(CELL_ID)


## Alcance de salto con la carga actual (las células también cuentan).
func current_range() -> float:
	var fill := float(hold.total()) / maxi(hold.capacity, 1)
	return galaxy.jump_range(ship.jump_base(), fill)


func can_jump(to: String) -> bool:
	if content.system(to) == null or to == system_id:
		return false
	return galaxy.distance(system_id, to) <= current_range() and cells() >= galaxy.jump_cost(system_id, to)


## Salta a otro sistema gastando células. La escena la cambia quien llama.
func jump(to: String) -> bool:
	if not can_jump(to):
		return false
	hold.remove(CELL_ID, galaxy.jump_cost(system_id, to))
	system_id = to
	station_id = ""
	if not to in visited:
		visited.append(to)
	arrival = "jump"
	location = "space"
	ship_position = Vector3.ZERO
	recharge_minutes = 0.0
	return true


## Si estás tirado, te remolcan a la estación más cercana que vende células.
## Pagas lo que puedas y el resto queda como deuda. {} si no hace falta.
func tow() -> Dictionary:
	var route := tow_route()
	if route.is_empty():
		return {}
	var cost := galaxy.tow_cost(route.size() - 1)
	var paid := mini(credits, cost)
	add_credits(-paid)
	add_debt(cost - paid)
	system_id = route[-1]
	if not system_id in visited:
		visited.append(system_id)
	station_id = galaxy.cell_station(system_id).id
	arrival = "station"
	location = "space"
	ship_position = Vector3.ZERO
	recharge_minutes = 0.0
	return {"to": system_id, "cost": cost}


## Ruta del remolque (origen incluido), o vacía si no hace falta remolque.
func tow_route() -> Array[String]:
	var none: Array[String] = []
	if galaxy.sells_cells(system_id) or _can_jump_anywhere():
		return none
	var route := galaxy.hops_to_cells(system_id, galaxy.jump_range(ship.jump_base(), 0.0))
	return route if route.size() >= 2 else none


func _can_jump_anywhere() -> bool:
	for id in content.systems:
		if can_jump(id):
			return true
	return false


## Suma minutos de recarga junto a la estrella; devuelve las células añadidas.
func add_recharge(game_minutes: float) -> int:
	if not galaxy.can_recharge(system_id) or hold.free_space() <= 0:
		return 0
	recharge_minutes += game_minutes
	var added := 0
	while recharge_minutes >= RECHARGE_MINUTES_PER_CELL and hold.free_space() > 0:
		recharge_minutes -= RECHARGE_MINUTES_PER_CELL
		hold.add(CELL_ID, 1)
		added += 1
	return added


func pirates_alive(total: int) -> int:
	var d: Dictionary = pirates_down.get(system_id, {})
	if int(d.get("day", -1)) != clock.day:
		return total
	return maxi(total - int(d.get("count", 0)), 0)


func record_pirate_down() -> void:
	var d: Dictionary = pirates_down.get(system_id, {})
	if int(d.get("day", -1)) != clock.day:
		d = {"day": clock.day, "count": 0}
	d.count = int(d.count) + 1
	pirates_down[system_id] = d


## Precio de una célula en la estación: nunca por debajo de lo que la propia
## estación paga por ellas más el margen (si no, se podrían revender allí mismo).
func cell_price(station: StationData) -> int:
	var listed := roundi(content.item(CELL_ID).base_price * station.cell_price_factor)
	return maxi(listed, ceili(market.price(station, CELL_ID) * Market.BUY_MARGIN))


## Compra células en la estación donde estás atracado.
func buy_cells(qty: int) -> bool:
	var st := current_station()
	if st == null or not st.sells_cells or qty <= 0:
		return false
	var price := cell_price(st) * qty
	if credits < price or hold.free_space() < qty:
		return false
	hold.add(CELL_ID, qty)
	add_credits(-price)
	return true


## Apunta lo que se sabe hoy del mercado de una estación.
func learn_station(id: String) -> void:
	if content.station(id) == null:
		return
	known[id] = {"day": clock.day, "state": market.state_text(id)}


## Compra rumores: el mercado de las estaciones de otros 3 sistemas.
## Devuelve los nombres de esos sistemas, o [] si no se pudo.
func buy_rumors() -> Array[String]:
	var names: Array[String] = []
	var st := current_station()
	if st == null or not st.sells_rumors or credits < RUMOR_PRICE:
		return names
	var candidates: Array = []
	var ids := content.systems.keys()
	ids.sort()
	for id: String in ids:
		if id != system_id and not content.system(id).stations.is_empty():
			candidates.append(id)
	var pick := RandomNumberGenerator.new()
	pick.seed = hash([galaxy_seed, clock.day, "rumores"])
	while names.size() < RUMOR_SYSTEMS and not candidates.is_empty():
		var id: String = candidates.pop_at(pick.randi() % candidates.size())
		for other: StationData in content.system(id).stations:
			learn_station(other.id)
		names.append(content.system(id).display_name)
	add_credits(-RUMOR_PRICE)
	return names


## Estación con la que comercias: donde estás atracado o, si no consta, la de casa.
func trade_station() -> StationData:
	var st := current_station()
	return st if st != null else content.station(HOME_STATION)


## Frescura de un montón: 1 si no caduca o no consta cuándo se cosechó; si no,
## pierde un 10 % por cada día pasado de su aguante, hasta quedarse en el 40 %.
func freshness(key: String, inv: Inventory) -> float:
	var it := content.item(key)
	var born_day := inv.born_of(key)
	if it == null or it.fresh_days <= 0 or is_nan(born_day):
		return 1.0
	var late := maxf(clock.day - born_day - it.fresh_days, 0.0)
	return maxf(MIN_FRESHNESS, 1.0 - STALE_PER_DAY * late)


## "pasado: −30 %" o "" si está fresco.
func freshness_text(key: String, inv: Inventory) -> String:
	var f := freshness(key, inv)
	return "" if f >= 0.999 else "pasado: −%d %%" % roundi((1.0 - f) * 100.0)


## Lo que vale más o menos un montón concreto: por su calidad y su frescura.
func sale_multiplier(key: String, inv: Inventory) -> float:
	return Stack.QUALITY_FACTOR[Stack.quality_of(key)] * freshness(key, inv)


## Precio que te pagan ahora por la siguiente unidad de ese montón.
func unit_price(key: String, inv: Inventory) -> int:
	return market.sell_preview(trade_station(), Stack.id_of(key), sale_multiplier(key, inv))


## Vende en la estación donde estás. "key" puede llevar calidad. Devuelve lo cobrado.
func sell(key: String, qty: int, from: Inventory) -> int:
	var id := Stack.id_of(key)
	if not market.can_sell(id) or qty <= 0 or from.count(key) < qty:
		return 0
	var k := sale_multiplier(key, from)
	from.remove(key, qty)
	var total := market.sell(trade_station(), id, qty, k)
	add_credits(total)
	_record_sale(id, qty, total)
	return total


## Compra a la estación donde estás, si lo vende y te llega el dinero y el sitio.
func buy(id: String, qty: int, into: Inventory) -> bool:
	var st := trade_station()
	var stock := market.stock_left(st, id)
	if stock >= 0:
		qty = mini(qty, stock)
	if qty <= 0 or not market.sells(st, id) or into.free_space() < qty:
		return false
	if credits < market.buy_cost(st, id, qty):
		return false
	add_credits(-market.buy(st, id, qty))
	into.add(id, qty, float(clock.day))
	if market.can_sell(id):
		bought[id] = int(bought.get(id, 0)) + qty
	return true


# ---------------------------------------------------------------- Huerto en bloque

## Qué hay terminado en la base: "Listo: 4 parcelas · fábrica", o "".
func ready_text() -> String:
	var parts: Array[String] = []
	var n := farm.ready_count()
	if n > 0:
		parts.append("%d %s" % [n, "parcela" if n == 1 else "parcelas"])
	if factory.output_ready:
		parts.append("fábrica")
	return "" if parts.is_empty() else "Listo: " + " · ".join(parts)


## Hace en todas las parcelas lo que la tecla E haría en una: si hay parcelas listas,
## las cosecha; si no, usa la herramienta elegida donde tenga sentido.
## Devuelve un resumen para mostrar al jugador.
func bulk_farm(tool: String, seed_id: String, rng: RandomNumberGenerator = null) -> String:
	if farm.ready_count() > 0:
		var done := 0
		var left := 0
		for i in farm.unlocked:
			if not farm.is_ready(i):
				continue
			if farm.harvest(i, backpack, clock.day, rng) != "":
				done += 1
			else:
				left += 1
		if done == 0:
			return "La mochila está llena"
		var text := _plots_text("Cosechada", done)
		return text if left == 0 else "%s · %d no caben en la mochila" % [text, left]
	var n := 0
	match tool:
		"hoe":
			for i in farm.unlocked:
				if farm.till(i):
					n += 1
			return _plots_text("Labrada", n) if n > 0 else "Nada que hacer con la azada"
		"water":
			for i in farm.unlocked:
				if farm.plots[i].state == Farm.PlotState.PLANTED and not farm.plots[i].watered and farm.water(i):
					n += 1
			return _plots_text("Regada", n) if n > 0 else "Nada que hacer con la regadera"
		"seed":
			if seed_id == "" or backpack.count(seed_id) == 0:
				return "No llevas semillas en la mochila"
			for i in farm.unlocked:
				if backpack.count(seed_id) > 0 and farm.plant(i, seed_id, backpack):
					n += 1
			return _plots_text("Plantada", n) if n > 0 else "No hay tierra labrada libre"
		"fertilizer":
			if backpack.count(Farm.FERTILIZER_ID) == 0:
				return "No llevas abono en la mochila"
			for i in farm.unlocked:
				if backpack.count(Farm.FERTILIZER_ID) > 0 and farm.fertilize(i, backpack):
					n += 1
			return _plots_text("Abonada", n) if n > 0 else "No hay parcelas plantadas sin abono"
	return ""


## "Regadas 3 parcelas" / "Regada 1 parcela".
static func _plots_text(verb: String, n: int) -> String:
	return "%s 1 parcela" % verb if n == 1 else "%ss %d parcelas" % [verb, n]


# ---------------------------------------------------------------- Libro de cuentas

## Ingreso que no es una venta (recompensas): suma créditos y lo apunta.
func add_income(kind: String, amount: int) -> void:
	add_credits(amount)
	_ledger_add(kind, amount)


## Resumen de lo ganado un día, o "" si no hay nada apuntado.
func ledger_text(day: int) -> String:
	if not ledger.has(day):
		return ""
	var parts: Array[String] = []
	var total := 0
	for kind in LEDGER_KINDS:
		var v := int(ledger[day].get(kind, 0))
		total += v
		if v > 0:
			parts.append("%s %d" % [LEDGER_NAMES[kind], v])
	return "Día %d: %d cr (%s)" % [day, total, ", ".join(parts)] if total > 0 else ""


## Apunta una venta: lo que compraste para revender es comercio; lo demás, según el grupo.
func _record_sale(id: String, qty: int, total: int) -> void:
	var traded := mini(qty, int(bought.get(id, 0)))
	if traded > 0:
		bought[id] = int(bought[id]) - traded
		if bought[id] <= 0:
			bought.erase(id)
	var trade_part := roundi(total * float(traded) / qty)
	_ledger_add("comercio", trade_part)
	var it := content.item(id)
	_ledger_add("mineria" if it and it.group in ["minerales", "piezas"] else "granja", total - trade_part)


func _ledger_add(kind: String, amount: int) -> void:
	if amount <= 0:
		return
	if not ledger.has(clock.day):
		ledger[clock.day] = {"granja": 0, "mineria": 0, "comercio": 0, "piratas": 0}
	ledger[clock.day][kind] = int(ledger[clock.day].get(kind, 0)) + amount
	for day in ledger.keys():
		if int(day) <= clock.day - LEDGER_DAYS:
			ledger.erase(day)


## Unidades de un objeto en la bodega, contando todas las calidades.
func hold_count(id: String) -> int:
	return _count_any([hold], id)


func hold_has(req: Dictionary) -> bool:
	for k in req:
		if hold_count(k) < int(req[k]):
			return false
	return true


func _count_any(invs: Array, id: String) -> int:
	var n := 0
	for q in Stack.MAX_QUALITY + 1:
		for inv: Inventory in invs:
			n += inv.count(Stack.key(id, q))
	return n


## Quita n unidades de un objeto de esos inventarios, de cualquier calidad (primero la más baja).
func _take_any(invs: Array, id: String, n: int) -> void:
	for q in Stack.MAX_QUALITY + 1:
		for inv: Inventory in invs:
			var take := mini(inv.count(Stack.key(id, q)), n)
			if take > 0:
				inv.remove(Stack.key(id, q), take)
				n -= take


# ---------------------------------------------------------------- Hangar

## Naves que tienes: la que usas primero y después las guardadas en la base.
func owned_ship_ids() -> Array[String]:
	var out: Array[String] = [ship.ship_id]
	var rest: Array = hangar.keys()
	rest.sort()
	for id in rest:
		if not str(id) in out:
			out.append(str(id))
	return out


## Una nave nueva tal como sale de fábrica, lista para guardar en el hangar.
## cargo: lo que lleva en la bodega (las células de energía, para poder saltar).
func _new_hangar_entry(id: String, cargo := {}) -> Dictionary:
	var l := Loadout.from_ship(content, id)
	return {"ship": l.to_dict(), "hold": {"capacity": l.hold_capacity(), "items": cargo.duplicate()},
		"hull": l.max_hull()}


## "" si se puede cambiar a esa nave; si no, el motivo.
func why_not_switch(id: String) -> String:
	if location != "base":
		return "Solo puedes cambiar de nave en tu base"
	if id == ship.ship_id:
		return "Ya estás usando esa nave"
	if not hangar.has(id):
		return "No tienes esa nave"
	return ""


## Deja la nave en uso en el hangar (con su carga y su casco) y saca la otra.
## Devuelve "" si se hizo; si no, el motivo.
func switch_ship(id: String) -> String:
	var why := why_not_switch(id)
	if why != "":
		return why
	var entry: Dictionary = hangar[id]
	hangar.erase(id)
	hangar[ship.ship_id] = {"ship": ship.to_dict(), "hold": hold.to_dict(), "hull": hull}
	ship = Loadout.from_dict(content, entry.get("ship", {"ship_id": id}))
	hold.load_dict(entry.get("hold", {}))
	max_hull = ship.max_hull()
	hull = clampi(int(entry.get("hull", max_hull)), 1, max_hull)
	shield = ship.shield_max()
	apply_ship()
	return ""


# ---------------------------------------------------------------- Módulos

## Pone en la partida lo que sale de la nave equipada: bodega, casco, minería y escudo.
func apply_ship() -> void:
	hold.capacity = ship.hold_capacity()
	max_hull = ship.max_hull()
	if hull > max_hull:
		hull = max_hull
	mining_power = ship.mining_power()
	shield = clampf(shield, 0.0, ship.shield_max())
	hull_changed.emit(hull, max_hull)
	ship_changed.emit()


## Cambia la nave y aplica el resultado. Con top_up (al comprar), lo que sube el
## casco máximo o el escudo máximo llega cargado: un blindaje o un escudo nuevos
## vienen enteros. Montar uno guardado no repara nada.
func _change_ship(change: Callable, top_up := false) -> void:
	var old_hull := ship.max_hull()
	var old_shield := ship.shield_max()
	change.call()
	apply_ship()
	if not top_up:
		return
	if ship.max_hull() > old_hull:
		set_hull(hull + ship.max_hull() - old_hull)
	if ship.shield_max() > old_shield:
		shield = minf(shield + ship.shield_max() - old_shield, ship.shield_max())


## Módulos que vende la estación donde estás. Todas venden los módulos sin calidad
## (bodega, blindaje, pasaje, láseres) y los de calidad C y B hasta tamaño 2; las
## industriales, todo. Los que tienen sold_at_kinds solo se venden en esos tipos.
func modules_for_sale() -> Array[String]:
	var out: Array[String] = []
	var st := trade_station()
	if st == null:
		return out
	for id: String in content.modules:
		var m: ModuleData = content.modules[id]
		var ok := false
		if not m.sold_at_kinds.is_empty():
			ok = st.kind in m.sold_at_kinds
		elif st.kind == "industrial":
			ok = true
		else:
			ok = m.rating == "" or (m.size <= 2 and m.rating in ["C", "B"])
		if ok:
			out.append(id)
	out.sort()
	return out


## Daño a la nave: primero al escudo y el sobrante al casco.
func damage_ship(amount: int) -> void:
	_since_damage = 0.0
	var dmg := float(amount)
	if shield > 0.0:
		# Con la potencia en el escudo, aguanta un 20 % más.
		var factor := 1.0 / 1.2 if power_mode == "escudo" else 1.0
		var absorbed := minf(shield, dmg * factor)
		shield -= absorbed
		dmg -= absorbed / factor
		shield_changed.emit(shield, ship.shield_max())
	var to_hull := roundi(dmg)
	if to_hull > 0:
		set_hull(hull - to_hull)


## Recarga del escudo: solo cuenta el tiempo que pasa de SHIELD_DELAY sin daño.
func tick_shield(delta: float) -> void:
	var before := _since_damage
	_since_damage += delta
	var top := ship.shield_max()
	if shield >= top:
		return
	var regen_time := maxf(0.0, _since_damage - maxf(before, SHIELD_DELAY))
	if regen_time <= 0.0:
		return
	var rate := {"motores": 0.5, "escudo": 2.0}.get(power_mode, 1.0) as float
	shield = minf(top, shield + top * SHIELD_REGEN * rate * regen_time)
	shield_changed.emit(shield, top)


## Pasa al siguiente reparto de potencia y devuelve su nombre interno.
func cycle_power() -> String:
	power_mode = POWER_MODES[(POWER_MODES.find(power_mode) + 1) % POWER_MODES.size()]
	ship_changed.emit()
	return power_mode


## Velocidades según el reparto de potencia.
func power_speed_mult() -> float:
	return {"motores": 1.1, "escudo": 0.9}.get(power_mode, 1.0) as float


## Plazas de pasaje ocupadas (los encargos de pasajeros las rellenarán).
func seats_taken() -> int:
	return 0


## Huecos de bodega que quedarían si en el hueco "key" estuviera "module_id" ("" = vacío).
func _hold_after(key: String, module_id: String) -> int:
	var old := ship.module_at(key)
	var new := content.module(module_id)
	var cap := ship.hold_capacity()
	if old and old.kind == "bodega":
		cap -= roundi(old.value)
	if new and new.kind == "bodega":
		cap += roundi(new.value)
	return cap


func _cargo_reason(key: String, module_id: String) -> String:
	if _hold_after(key, module_id) < hold.total():
		return "La bodega llevaría más carga de la que cabe: vacíala antes"
	var old := ship.module_at(key)
	if old and old.kind == "pasaje" and seats_taken() > 0:
		return "No puedes desmontar el módulo de pasaje con pasajeros a bordo"
	return ""


## "" si se puede comprar y montar el módulo en el hueco; si no, el motivo.
func why_not_buy(key: String, module_id: String) -> String:
	var m := content.module(module_id)
	if m == null or not module_id in modules_for_sale():
		return "Aquí no se vende ese módulo"
	var fit := ship.why_not_fit(key, module_id)
	if fit != "":
		return fit
	if credits < m.price:
		return "Te faltan %d créditos" % (m.price - credits)
	if not hold_has(m.requires):
		var parts: Array[String] = []
		for k in m.requires:
			parts.append("%d× %s (llevas %d)" % [int(m.requires[k]), content.label(k), hold_count(k)])
		return "Faltan materiales en la bodega: " + ", ".join(parts)
	return _cargo_reason(key, module_id)


## Compra el módulo y lo monta; el que había va a tus módulos guardados.
## Devuelve "" si se hizo; si no, el motivo.
func buy_module(key: String, module_id: String) -> String:
	var why := why_not_buy(key, module_id)
	if why != "":
		return why
	var m := content.module(module_id)
	for k in m.requires:
		_take_any([hold], k, int(m.requires[k]))
	add_credits(-m.price)
	_change_ship(func() -> void:
		var old := ship.mount(key, module_id)
		if old != "":
			stored_modules.append(old), true)
	return ""


func why_not_unmount(key: String) -> String:
	if ship.slot_type(key) == "core":
		return "Las piezas básicas no se desmontan: cámbialas por otra"
	if ship.module_at(key) == null:
		return "El hueco está vacío"
	return _cargo_reason(key, "")


## Desmonta el módulo y lo guarda. Devuelve "" si se hizo; si no, el motivo.
func unmount_module(key: String) -> String:
	var why := why_not_unmount(key)
	if why != "":
		return why
	_change_ship(func() -> void:
		stored_modules.append(ship.unmount(key)))
	return ""


## Monta un módulo guardado; el que había pasa a guardados.
func mount_stored(key: String, module_id: String) -> String:
	if not module_id in stored_modules:
		return "No tienes ese módulo guardado"
	var why := ship.why_not_fit(key, module_id)
	if why == "":
		why = _cargo_reason(key, module_id)
	if why != "":
		return why
	_change_ship(func() -> void:
		stored_modules.erase(module_id)
		var old := ship.mount(key, module_id)
		if old != "":
			stored_modules.append(old))
	return ""


## Vende un módulo guardado por el 80 % de su precio. Devuelve lo cobrado.
func sell_stored(module_id: String) -> int:
	var m := content.module(module_id)
	if m == null or not module_id in stored_modules:
		return 0
	stored_modules.erase(module_id)
	var got := roundi(m.price * MODULE_RESALE)
	add_credits(got)
	return got


## Unidades de un objeto en la mochila y el almacén, contando todas las calidades.
func base_count(id: String) -> int:
	return _count_any([backpack, storage], id)


## Consume de la mochila y después del almacén. Todo o nada.
func take_from_base(req: Dictionary) -> bool:
	return take_quality(req) >= 0


## Como take_from_base, pero dice con qué calidad salió: gasta primero lo mejor y
## devuelve la calidad más baja usada (los minerales no cuentan; 0 si solo hay minerales).
## -1 si no había bastante: entonces no se gasta nada.
func take_quality(req: Dictionary) -> int:
	for k in req:
		if base_count(k) < int(req[k]):
			return -1
	var lowest := Stack.MAX_QUALITY
	var graded := false
	for k in req:
		var need := int(req[k])
		var it := content.item(k)
		for q in range(Stack.MAX_QUALITY, -1, -1):
			var key := Stack.key(k, q)
			for inv: Inventory in [backpack, storage]:
				var n := mini(inv.count(key), need)
				if n <= 0:
					continue
				inv.remove(key, n)
				need -= n
				if it != null and it.group != "minerales":
					graded = true
					lowest = mini(lowest, q)
	return lowest if graded else 0


## Calidad con la que saldría una receta ahora (sin gastar nada): la más baja de los
## mejores ingredientes cultivados que se usarían. 0 si faltan ingredientes o solo hay minerales.
func expected_quality(req: Dictionary) -> int:
	var lowest := Stack.MAX_QUALITY
	var graded := false
	for k in req:
		var it := content.item(k)
		if it == null or it.group == "minerales":
			continue
		var need := int(req[k])
		if base_count(k) < need:
			return 0
		for q in range(Stack.MAX_QUALITY, -1, -1):
			var have := backpack.count(Stack.key(k, q)) + storage.count(Stack.key(k, q))
			if have > 0 and need > 0:
				graded = true
				lowest = mini(lowest, q)
				need -= have
	return lowest if graded else 0


## Cuántas veces se puede hacer una receta con lo que hay en la mochila y el almacén.
func max_batches(recipe_id: String) -> int:
	var r := content.recipe(recipe_id)
	if r == null:
		return 0
	var n := 1 << 30
	for k in r.inputs:
		n = mini(n, base_count(k) / int(r.inputs[k]))
	return n


## Arranca una receta "times" veces, con ingredientes de la mochila y del almacén.
## El producto sale con la calidad más baja de los ingredientes, ajustada por el modo.
func start_factory(recipe_id: String, times := 1, mode := "normal") -> bool:
	var r := content.recipe(recipe_id)
	if r == null or times < 1 or factory.is_busy() or not Factory.MODES.has(mode):
		return false
	var req := {}
	for k in r.inputs:
		req[k] = int(r.inputs[k]) * times
	var quality := take_quality(req)
	if quality < 0:
		return false
	var temp := Inventory.new()
	for k in req:
		temp.add(k, req[k])
	return factory.start(recipe_id, temp, times, mode, quality)


func hull_repair_cost() -> int:
	return (max_hull - hull) * HULL_REPAIR_PER_POINT


## Repara todo el casco que se pueda pagar. Devuelve false si no se reparó nada.
func repair_hull() -> bool:
	var points := mini(max_hull - hull, credits / HULL_REPAIR_PER_POINT)
	if points <= 0:
		return false
	add_credits(-points * HULL_REPAIR_PER_POINT)
	set_hull(hull + points)
	return true


## Recoge el producto al almacén (o a la mochila si el almacén está lleno).
func collect_factory() -> bool:
	return factory.collect(storage) or factory.collect(backpack)


func repair_base() -> bool:
	if flags.get("base_repaired", false):
		return false
	if not take_from_base({"placa_metal": REPAIR_PLATES}):
		return false
	farm.unlock_all()
	storage.capacity = STORAGE_REPAIRED
	flags["base_repaired"] = true
	return true


func to_dict() -> Dictionary:
	return {
		"version": 4,
		"player_name": player_name,
		"credits": credits,
		"hull": hull,
		"ship": ship.to_dict(),
		"stored_modules": stored_modules.duplicate(),
		"hangar": hangar.duplicate(true),
		"flags": flags.duplicate(),
		"location": location,
		"ship_position": [ship_position.x, ship_position.y, ship_position.z],
		"clock": clock.to_dict(),
		"farm": farm.to_dict(),
		"factory": factory.to_dict(),
		"market": market.to_dict(),
		"backpack": backpack.to_dict(),
		"hold": hold.to_dict(),
		"storage": storage.to_dict(),
		"system_id": system_id,
		"station_id": station_id,
		"visited": visited.duplicate(),
		"debt": debt,
		"galaxy_seed": galaxy_seed,
		"recharge_minutes": recharge_minutes,
		"pirates_down": pirates_down.duplicate(true),
		"known": known.duplicate(true),
		"ledger": ledger.duplicate(true),
		"bought": bought.duplicate(),
		# Solo si se guardó en pleno salto o remolque: dónde aparecer al cargar.
		"arrival": arrival if arrival in ["jump", "station"] else "",
	}


## Carga una partida; las claves que falten toman los valores de una partida nueva.
func load_dict(d: Dictionary) -> void:
	new_game(str(d.get("player_name", "")))
	running = false
	storage.clear()
	if not d.has("storage"):
		for id in START_ITEMS:
			storage.add(id, START_ITEMS[id])
	credits = int(d.get("credits", START_CREDITS))
	flags = d.get("flags", {}).duplicate()
	location = str(d.get("location", "base"))
	var p: Array = d.get("ship_position", [0, 0, 0])
	if p.size() == 3:
		ship_position = Vector3(p[0], p[1], p[2])
	if d.has("ship"):
		ship = Loadout.from_dict(content, d.ship)
	else:
		ship = Loadout.from_ship(content, START_SHIP)
		for id in d.get("upgrades", []):
			if UPGRADE_MIGRATION.has(str(id)):
				var to: Array = UPGRADE_MIGRATION[str(id)]
				ship.mount(str(to[0]), str(to[1]))
	stored_modules.clear()
	for id in d.get("stored_modules", []):
		if content.module(str(id)) != null:
			stored_modules.append(str(id))
	hangar = {}
	var hg = d.get("hangar", null)
	if hg is Dictionary:
		for id in hg:
			if content.ship(str(id)) != null and str(id) != ship.ship_id and hg[id] is Dictionary:
				hangar[str(id)] = (hg[id] as Dictionary).duplicate(true)
	elif ship.ship_id != "mula":
		# Partidas de antes del hangar: la Mula espera en la base.
		hangar["mula"] = _new_hangar_entry("mula", START_HOLD)
	apply_ship()
	if d.has("clock"): clock.load_dict(d.clock)
	if d.has("farm"): farm.load_dict(d.farm)
	if d.has("factory"): factory.load_dict(d.factory)
	if d.has("market"): market.load_dict(d.market)
	if d.has("backpack"): backpack.load_dict(d.backpack)
	if d.has("hold"): hold.load_dict(d.hold)
	if d.has("storage"): storage.load_dict(d.storage)
	# Galaxia (partidas de la Etapa 1: todo en Brasa).
	var sys := str(d.get("system_id", HOME_SYSTEM))
	system_id = sys if content.system(sys) != null else HOME_SYSTEM
	var st := str(d.get("station_id", ""))
	station_id = st if content.station(st) != null else ""
	visited = [HOME_SYSTEM]
	for v in d.get("visited", []):
		if content.system(str(v)) != null and not str(v) in visited:
			visited.append(str(v))
	if not system_id in visited:
		visited.append(system_id)
	debt = maxi(int(d.get("debt", 0)), 0)
	known = {}
	var kn = d.get("known", {})
	if kn is Dictionary:
		for k in kn:
			if content.station(str(k)) != null and kn[k] is Dictionary:
				known[str(k)] = {"day": int(kn[k].get("day", 1)), "state": str(kn[k].get("state", ""))}
	ledger = {}
	var lg = d.get("ledger", {})
	if lg is Dictionary:
		for day in lg:
			if lg[day] is Dictionary:
				var row := {}
				for kind in LEDGER_KINDS:
					row[kind] = int(lg[day].get(kind, 0))
				ledger[int(str(day))] = row
	bought = {}
	var bg = d.get("bought", {})
	if bg is Dictionary:
		for k in bg:
			if content.item(str(k)) != null and int(bg[k]) > 0:
				bought[str(k)] = int(bg[k])
	var arr := str(d.get("arrival", ""))
	arrival = arr if arr in ["jump", "station"] else ""
	if d.has("galaxy_seed"):
		galaxy_seed = maxi(int(d.galaxy_seed), 1)
	recharge_minutes = maxf(float(d.get("recharge_minutes", 0.0)), 0.0)
	# La nave manda sobre la capacidad guardada de la bodega.
	apply_ship()
	hull = clampi(int(d.get("hull", max_hull)), 1, max_hull)
	shield = ship.shield_max()
	pirates_down = {}
	var pd = d.get("pirates_down", {})
	if pd is Dictionary:
		for k in pd:
			if pd[k] is Dictionary:
				pirates_down[str(k)] = {"day": int(pd[k].get("day", -1)), "count": int(pd[k].get("count", 0))}
