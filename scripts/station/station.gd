extends Control
## Menú de la estación donde estás atracado: vender carga, comprar semillas,
## células (si la estación las vende) y mejoras.

## Partidas antiguas atracadas sin estación guardada: estaban en Ojo de Ámbar.
const DEFAULT_STATION := "ojo_de_ambar"

@onready var header: Label = %Header
@onready var sell_list: VBoxContainer = %SellList
@onready var buy_list: VBoxContainer = %BuyList
@onready var upgrade_list: VBoxContainer = %UpgradeList
@onready var undock_button: Button = %UndockButton
@onready var info: Label = %Info


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if GameState.current_station() == null:
		GameState.station_id = DEFAULT_STATION
	GameState.location = "space"
	GameState.location_provider = _capture_location
	GameState.passed_out.connect(_on_passed_out)
	undock_button.pressed.connect(_undock)
	info.text = "Pulsa H para ver los controles."
	_refresh()


func _exit_tree() -> void:
	if GameState.location_provider == Callable(self, "_capture_location"):
		GameState.location_provider = Callable()


func _process(_delta: float) -> void:
	var st := GameState.current_station()
	var text := "%s\nDÍA %d · %s      CRÉDITOS %d      BODEGA %d / %d      CÉLULAS %d" % [
		st.display_name if st else "", GameState.clock.day, GameState.clock.time_string(),
		GameState.credits, GameState.hold.total(), GameState.hold.capacity, GameState.cells()]
	if GameState.debt > 0:
		text += "      DEUDA %d" % GameState.debt
	header.text = text


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cerrar") and not SceneManager.busy:
		_undock()


func _capture_location() -> void:
	# Al dormir aquí, despiertas atracado: la nave sale junto a la estación.
	GameState.location = "space"


func _undock() -> void:
	if SceneManager.busy:
		return
	GameState.arrival = "station"
	GameState.location = "space"
	SceneManager.go_to_saved_location()


func _on_passed_out() -> void:
	SceneManager.flash_message("Te has quedado dormido de agotamiento en la estación.\nHas perdido algunos créditos.")
	_refresh()


func _refresh() -> void:
	_fill_sell()
	_fill_buy()
	_fill_upgrades()


func _fill_sell() -> void:
	_clear(sell_list)
	var ids := GameState.hold.items.keys()
	ids.sort()
	var any := false
	for id: String in ids:
		if not GameState.market.can_sell(id):
			continue
		any = true
		var it := GameState.content.item(id)
		var n := GameState.hold.count(id)
		var row := _row("%s  ×%d" % [it.display_name, n], "%d cr/u" % GameState.market.sell_price(id))
		row.add_child(_button("Vender 1", func(): _sell(id, 1)))
		row.add_child(_button("Vender todo", func(): _sell(id, GameState.hold.count(id))))
		sell_list.add_child(row)
	if not any:
		sell_list.add_child(_note("No llevas nada que vender en la bodega."))


func _fill_buy() -> void:
	_clear(buy_list)
	var st := GameState.current_station()
	if st and st.sells_cells:
		var cell := GameState.content.item(GameState.CELL_ID)
		var row := _row(cell.display_name + " · combustible de salto", "%d cr" % GameState.cell_price(st))
		row.add_child(_button("Comprar 1", func(): _buy_cells(1)))
		row.add_child(_button("Comprar 5", func(): _buy_cells(5)))
		buy_list.add_child(row)
	for id: String in GameState.content.items:
		var price := GameState.market.buy_price(id)
		if price < 0:
			continue
		var it := GameState.content.item(id)
		var crop := GameState.content.crop_for_seed(id)
		var days := " · %d días" % crop.days_to_grow if crop else ""
		var row := _row(it.display_name + days, "%d cr" % price)
		row.add_child(_button("Comprar 1", func(): _buy(id, 1)))
		row.add_child(_button("Comprar 10", func(): _buy(id, 10)))
		buy_list.add_child(row)
	buy_list.add_child(_note("Las semillas van a la bodega de tu nave."))


func _fill_upgrades() -> void:
	_clear(upgrade_list)
	var repair := _row("Reparar casco (%d / %d) — %d cr por punto" % [
		GameState.hull, GameState.max_hull, GameState.HULL_REPAIR_PER_POINT],
		"%d cr" % GameState.hull_repair_cost())
	var rb := _button("Reparar", _repair_hull)
	rb.disabled = GameState.hull >= GameState.max_hull or GameState.credits < GameState.HULL_REPAIR_PER_POINT
	repair.add_child(rb)
	upgrade_list.add_child(repair)
	for id: String in GameState.content.upgrades:
		var u := GameState.content.upgrade(id)
		var owned := id in GameState.upgrades
		var row := _row("%s — %s" % [u.display_name, u.description], "INSTALADA" if owned else "%d cr" % u.price)
		var b := _button("Comprar", func(): _buy_upgrade(id))
		b.disabled = owned or GameState.credits < u.price
		row.add_child(b)
		upgrade_list.add_child(row)


func _sell(id: String, qty: int) -> void:
	var debt_before := GameState.debt
	var got := GameState.sell(id, qty, GameState.hold)
	if got > 0:
		info.text = "Vendido por %d créditos." % got
		var paid := debt_before - GameState.debt
		if paid > 0:
			info.text += " %d fueron a pagar tu deuda" % paid
			info.text += (" (te quedan %d por pagar)." % GameState.debt) if GameState.debt > 0 else " (deuda saldada)."
	_refresh()


func _buy(id: String, qty: int) -> void:
	if GameState.buy(id, qty, GameState.hold):
		info.text = "Comprado."
	else:
		info.text = "No tienes créditos o espacio en la bodega suficiente."
	_refresh()


func _buy_cells(qty: int) -> void:
	if GameState.buy_cells(qty):
		info.text = "Células compradas."
	else:
		info.text = "No tienes créditos o espacio en la bodega suficiente."
	_refresh()


func _repair_hull() -> void:
	if GameState.repair_hull():
		info.text = "Casco reparado (%d / %d)." % [GameState.hull, GameState.max_hull]
	_refresh()


func _buy_upgrade(id: String) -> void:
	if GameState.buy_upgrade(id):
		info.text = "Mejora instalada."
	_refresh()


func _row(title: String, price: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.text = title
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(l)
	var p := Label.new()
	p.text = price
	p.custom_minimum_size.x = 110
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	p.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	row.add_child(p)
	return row


func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.x = 120
	b.pressed.connect(action)
	return b


func _note(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", Color(1, 1, 1, 0.55))
	return l


func _clear(box: Node) -> void:
	for c in box.get_children():
		c.queue_free()
