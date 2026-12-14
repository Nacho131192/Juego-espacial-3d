class_name Balance
extends RefCounted
## Hoja de equilibrado: cuánto da cada actividad en un día de juego bien jugado.
## No se usa en la partida: la usan las pruebas y docs/equilibrado.md.

const PLOTS := 18
const HOLD := 20
## Viajes de minería que caben en un día (ir al cinturón, llenar la bodega y volver).
const MINING_TRIPS := 3
## Un viaje de comercio de ida y vuelta al día.
const TRADE_TRIPS := 1


## Créditos por día con todo el huerto plantado de un cultivo, regado y vendido a precio base.
static func farm_per_day(db: ContentDB, crop_id: String) -> float:
	var c := db.crop(crop_id)
	var harvest := float(db.item(c.harvest_id).base_price * c.harvest_qty)
	if c.regrows:
		# A la larga, una cosecha cada regrow_days sin volver a comprar semilla.
		return PLOTS * harvest / c.regrow_days
	return PLOTS * (harvest - db.item(c.seed_id).base_price) / c.days_to_grow


static func best_farm_per_day(db: ContentDB) -> float:
	var best := 0.0
	for id: String in db.crops:
		best = maxf(best, farm_per_day(db, id))
	return best


## Valor medio de un fragmento de un cinturón.
static func ore_value(db: ContentDB, b: BeltData) -> float:
	var rare_share := b.rare_chance * 0.3
	return (1.0 - rare_share) * db.item(b.common_id).base_price + rare_share * db.item(b.rare_id).base_price


## Minería en casa (Brasa): cinturón 0 = el seguro, 1 = la zona peligrosa.
static func home_mining_per_day(db: ContentDB, belt: int) -> float:
	return MINING_TRIPS * HOLD * ore_value(db, db.system("brasa").belts[belt])


## Mejor destino a un salto para una exclusiva: {"to": sistema, "profit": beneficio del viaje}.
## Compra todas las existencias en origen, las vende en destino y paga las células de ida y vuelta.
static func best_route(db: ContentDB, galaxy: Galaxy, item_id: String) -> Dictionary:
	var it := db.item(item_id)
	var best := {"to": "", "profit": -INF}
	var origin_station: StationData = null
	for st: StationData in db.system(it.exclusive_origin).stations:
		if item_id in st.sells_items:
			origin_station = st
	if origin_station == null:
		return best
	for to: String in galaxy.neighbors(it.exclusive_origin, Galaxy.BASE_RANGE):
		for dest: StationData in db.system(to).stations:
			var m := Market.new()
			m.content = db
			m.galaxy = galaxy
			m.variation_range = 0.0
			var qty := mini(m.stock_left(origin_station, item_id), HOLD)
			var cost := m.buy(origin_station, item_id, qty)
			var income := m.sell(dest, item_id, qty)
			var fuel := 2 * galaxy.jump_cost(it.exclusive_origin, to) * db.item("celula_energia").base_price
			var profit := float(income - cost - fuel)
			if profit > best.profit:
				best = {"to": to, "profit": profit}
	return best


static func best_trade_per_day(db: ContentDB, galaxy: Galaxy) -> float:
	var best := -INF
	for it: ItemData in db.items.values():
		if it.group == "exclusiva":
			best = maxf(best, float(best_route(db, galaxy, it.id).profit) * TRADE_TRIPS)
	return best


## Tabla en Markdown con todas las cifras.
static func report(db: ContentDB, galaxy: Galaxy) -> String:
	var lines: Array[String] = ["| Actividad | Créditos por día |", "|---|---|"]
	var crops := db.crops.keys()
	crops.sort()
	for id: String in crops:
		lines.append("| Granja: %s | %d |" % [db.item(db.crop(id).harvest_id).display_name, roundi(farm_per_day(db, id))])
	lines.append("| Minería en el cinturón de Brasa | %d |" % roundi(home_mining_per_day(db, 0)))
	lines.append("| Minería en la zona peligrosa de Brasa | %d |" % roundi(home_mining_per_day(db, 1)))
	var items := db.items.keys()
	items.sort()
	for id: String in items:
		if db.item(id).group == "exclusiva":
			var r := best_route(db, galaxy, id)
			lines.append("| Comercio: %s → %s | %d |" % [db.item(id).display_name,
				db.system(r.to).display_name if r.to != "" else "–", roundi(r.profit)])
	return "\n".join(lines)
