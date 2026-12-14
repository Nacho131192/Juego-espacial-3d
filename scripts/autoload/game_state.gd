extends Node
## Estado de la partida y reglas del juego (autoload "GameState").
## Las escenas leen y modifican este estado; él hace avanzar el tiempo.

signal day_started(day: int)
signal passed_out
signal credits_changed(value: int)
signal hull_changed(value: int, max_value: int)

const START_CREDITS := 500
const HOLD_START := 20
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
const HOME_SYSTEM := "brasa"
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
var upgrades: Array[String] = []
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
var jump_range_bonus := 0.0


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
	backpack = Inventory.new(BACKPACK)
	hold = Inventory.new(HOLD_START)
	storage = Inventory.new(STORAGE_START)
	player_name = ""
	credits = START_CREDITS
	hull = 100
	max_hull = 100
	mining_power = 1.0
	upgrades = []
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
	jump_range_bonus = 0.0


func new_game(name: String) -> void:
	reset()
	player_name = name
	galaxy_seed = maxi(rng.randi() & 0x7fffffff, 1)
	for id in START_ITEMS:
		storage.add(id, START_ITEMS[id])
	market.advance_day(rng)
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
	if location_provider.is_valid():
		location_provider.call()
	factory.advance(clock.minutes_until_morning())
	farm.advance_day()
	market.advance_day(rng)
	clock.start_next_day()
	day_started.emit(clock.day)
	if save:
		save.save_game(to_dict())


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
	location = "base"
	system_id = HOME_SYSTEM
	station_id = ""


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
	return galaxy.jump_range(Galaxy.BASE_RANGE + jump_range_bonus, fill)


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
	var route := galaxy.hops_to_cells(system_id, galaxy.jump_range(Galaxy.BASE_RANGE + jump_range_bonus, 0.0))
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


func cell_price(station: StationData) -> int:
	return roundi(content.item(CELL_ID).base_price * station.cell_price_factor)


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


func sell(id: String, qty: int, from: Inventory) -> int:
	if not market.can_sell(id) or qty <= 0 or not from.remove(id, qty):
		return 0
	var total := market.sell(id, qty)
	add_credits(total)
	return total


func buy(id: String, qty: int, into: Inventory) -> bool:
	var price := market.buy_price(id)
	if price < 0 or qty <= 0 or credits < price * qty or into.free_space() < qty:
		return false
	into.add(id, qty)
	add_credits(-price * qty)
	return true


func buy_upgrade(id: String) -> bool:
	var u := content.upgrade(id)
	if u == null or id in upgrades or credits < u.price:
		return false
	add_credits(-u.price)
	upgrades.append(id)
	_apply_upgrade(u)
	return true


## Consume de la mochila y después del almacén. Todo o nada.
func take_from_base(req: Dictionary) -> bool:
	for k in req:
		if backpack.count(k) + storage.count(k) < int(req[k]):
			return false
	for k in req:
		var need := int(req[k])
		var from_bag := mini(backpack.count(k), need)
		if from_bag > 0:
			backpack.remove(k, from_bag)
		if need - from_bag > 0:
			storage.remove(k, need - from_bag)
	return true


## Cuántas veces se puede hacer una receta con lo que hay en la mochila y el almacén.
func max_batches(recipe_id: String) -> int:
	var r := content.recipe(recipe_id)
	if r == null:
		return 0
	var n := 1 << 30
	for k in r.inputs:
		n = mini(n, (backpack.count(k) + storage.count(k)) / int(r.inputs[k]))
	return n


## Arranca una receta "times" veces, con ingredientes de la mochila y del almacén.
func start_factory(recipe_id: String, times := 1) -> bool:
	var r := content.recipe(recipe_id)
	if r == null or times < 1 or factory.is_busy():
		return false
	var req := {}
	for k in r.inputs:
		req[k] = int(r.inputs[k]) * times
	if not take_from_base(req):
		return false
	var temp := Inventory.new()
	for k in req:
		temp.add(k, req[k])
	return factory.start(recipe_id, temp, times)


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


func _apply_upgrade(u: UpgradeData) -> void:
	match u.stat:
		"hold_capacity":
			hold.capacity = int(u.value)
		"mining_power":
			mining_power = u.value
		"max_hull":
			max_hull = int(u.value)
			set_hull(max_hull)


func to_dict() -> Dictionary:
	return {
		"version": 2,
		"player_name": player_name,
		"credits": credits,
		"hull": hull,
		"upgrades": upgrades.duplicate(),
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
	for id in d.get("upgrades", []):
		var u := content.upgrade(str(id))
		if u:
			upgrades.append(u.id)
			_apply_upgrade(u)
	hull = clampi(int(d.get("hull", max_hull)), 1, max_hull)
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
	var arr := str(d.get("arrival", ""))
	arrival = arr if arr in ["jump", "station"] else ""
	if d.has("galaxy_seed"):
		galaxy_seed = maxi(int(d.galaxy_seed), 1)
	recharge_minutes = maxf(float(d.get("recharge_minutes", 0.0)), 0.0)
	pirates_down = {}
	var pd = d.get("pirates_down", {})
	if pd is Dictionary:
		for k in pd:
			if pd[k] is Dictionary:
				pirates_down[str(k)] = {"day": int(pd[k].get("day", -1)), "count": int(pd[k].get("count", 0))}
