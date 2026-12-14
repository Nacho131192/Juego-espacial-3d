extends Control
## Menú de la estación donde estás atracado (maquetas 04–06): vender carga, comprar
## semillas, células (si la estación las vende), rumores, reparar y mejorar la nave.
## La pantalla se monta por código con el estilo C.

## Partidas antiguas atracadas sin estación guardada: estaban en Ojo de Ámbar.
const DEFAULT_STATION := "ojo_de_ambar"
const Modal := preload("res://scripts/ui/modal_panel.gd")

const TREND_ARROWS := {-1: "▼", 0: "＝", 1: "▲"}
const TREND_COLORS := {-1: UiStyle.RED, 0: UiStyle.LABEL, 1: UiStyle.GREEN}
const KIND_NAMES := {
	"comercial": "comercial", "agricola": "agrícola", "cientifica": "científica",
	"independiente": "independiente", "industrial": "industrial", "minera": "minera", "pirata": "pirata",
}
const UPGRADE_ICONS := {
	"hold_capacity": "bodega", "max_hull": "escudo", "mining_power": "laser_minero", "jump_range": "motor",
}
const TABS := ["Vender", "Comprar", "Taller"]

## Nombre grande de la estación.
var header: Label
var eyebrow: Label
## Chips de la cabecera: créditos, bodega, células y día.
var header_chips: HBoxContainer
var sell_list: VBoxContainer
var buy_list: VBoxContainer
var upgrade_list: VBoxContainer
var undock_button: Button
## Mensaje de lo último que ha pasado (abajo a la izquierda).
var info: Label
## Placa con el estado del mercado (escasez o excedente).
var state_plate: PanelContainer
var state_label: Label
## Libro de cuentas: lo ganado hoy y ayer, por actividad.
var ledger_plate: PanelContainer
var ledger_table: GridContainer
var debt_plate: PanelContainer
var debt_label: Label
var rumors_plate: PanelContainer
var hold_slots: GridContainer
var hold_slots_label: Label
var repair_bar: UiStyle.FillBar
var repair_value: Label
var repair_text: Label
var repair_button: Button
var ship_table: GridContainer

var _tab_buttons: Array[Button] = []
var _pages: Array[Control] = []
var _chip_values: Array[Label] = []
var _chip_captions: Array[Label] = []
var _tab := 0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if GameState.current_station() == null:
		GameState.station_id = DEFAULT_STATION
	GameState.location = "space"
	GameState.location_provider = _capture_location
	GameState.passed_out.connect(_on_passed_out)
	_build()
	info.text = "Pulsa H para ver los controles."
	show_tab(0)
	_refresh()


func _exit_tree() -> void:
	if GameState.location_provider == Callable(self, "_capture_location"):
		GameState.location_provider = Callable()


# --- Montaje -----------------------------------------------------------------

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#0D1222")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var outer := MarginContainer.new()
	outer.set_anchors_preset(Control.PRESET_FULL_RECT)
	var screen := get_viewport_rect().size
	var mx := clampi(int(screen.x * 0.0375), 16, 60)
	var my := clampi(int(screen.y * 0.05), 12, 44)
	for side in ["left", "right"]:
		outer.add_theme_constant_override("margin_" + side, mx)
	for side in ["top", "bottom"]:
		outer.add_theme_constant_override("margin_" + side, my)
	add_child(outer)
	var plate := PanelContainer.new()
	var ps := UiStyle.plate(UiStyle.PLATE, 10)
	ps.set_content_margin_all(0)
	plate.add_theme_stylebox_override("panel", ps)
	outer.add_child(plate)
	var frame := VBoxContainer.new()
	frame.add_theme_constant_override("separation", 0)
	plate.add_child(frame)
	frame.add_child(UiStyle.hazard_stripe(8, 10))
	var margin := MarginContainer.new()
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 24)
	frame.add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	margin.add_child(col)
	_build_header(col)
	_build_tabs(col)
	var pages := Control.new()
	pages.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(pages)
	_pages = [_build_sell(), _build_buy(), _build_workshop()]
	for p in _pages:
		p.set_anchors_preset(Control.PRESET_FULL_RECT)
		pages.add_child(p)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 16)
	col.add_child(bottom)
	info = UiStyle.label("", 15, UiStyle.TEXT_2)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(info)
	undock_button = UiStyle.button("Desatracar · Esc", "secondary")
	(undock_button.get_theme_stylebox("normal") as StyleBoxFlat).bg_color = UiStyle.CHIP
	undock_button.add_theme_font_size_override("font_size", 17)
	undock_button.pressed.connect(_undock)
	bottom.add_child(undock_button)


func _build_header(col: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	col.add_child(row)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(names)
	eyebrow = UiStyle.eyebrow("")
	names.add_child(eyebrow)
	header = UiStyle.label("", 42, Color.WHITE, true)
	header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	names.add_child(header)
	header_chips = HBoxContainer.new()
	header_chips.add_theme_constant_override("separation", 10)
	header_chips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(header_chips)
	for caption in ["CRÉDITOS", "BODEGA", "CÉLULAS", "DÍA"]:
		var chip := PanelContainer.new()
		var s := UiStyle.plate(UiStyle.CHIP, 6)
		s.content_margin_left = 16
		s.content_margin_right = 16
		s.content_margin_top = 8
		s.content_margin_bottom = 8
		chip.add_theme_stylebox_override("panel", s)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 0)
		chip.add_child(box)
		var c := UiStyle.label(caption, 12, UiStyle.LABEL)
		c.add_theme_font_override("font", UiStyle.font(600))
		box.add_child(c)
		var v := UiStyle.label("", 22, UiStyle.PEACH if caption == "CRÉDITOS" else UiStyle.TEXT, true)
		box.add_child(v)
		_chip_captions.append(c)
		_chip_values.append(v)
		header_chips.add_child(chip)


func _build_tabs(col: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	col.add_child(row)
	var seg := PanelContainer.new()
	var ss := UiStyle.plate(UiStyle.SUNK, 6)
	ss.set_content_margin_all(4)
	seg.add_theme_stylebox_override("panel", ss)
	row.add_child(seg)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	seg.add_child(tabs)
	for i in TABS.size():
		var b := Button.new()
		b.text = TABS[i]
		b.add_theme_font_size_override("font_size", 17)
		b.pressed.connect(show_tab.bind(i))
		tabs.add_child(b)
		_tab_buttons.append(b)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	state_plate = PanelContainer.new()
	var st := UiStyle.accent_plate(UiStyle.WARM, UiStyle.ORANGE, SIDE_LEFT, 6)
	st.content_margin_left = 16
	st.content_margin_right = 16
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	state_plate.add_theme_stylebox_override("panel", st)
	state_label = UiStyle.label("", 15)
	state_label.add_theme_font_override("font", UiStyle.font(600))
	state_plate.add_child(state_label)
	row.add_child(state_plate)


## Página de dos columnas (lista a la izquierda, placas a la derecha). Devuelve
## [página, lista, columna derecha].
func _page(caption: String) -> Array:
	var page := HBoxContainer.new()
	page.add_theme_constant_override("separation", 22)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.7
	left.add_theme_constant_override("separation", 8)
	page.add_child(left)
	left.add_child(UiStyle.eyebrow(caption))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	# La columna derecha también se desplaza: en pantallas bajas no pisa la fila de abajo.
	var right_scroll := ScrollContainer.new()
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(right_scroll)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	right_scroll.add_child(right)
	return [page, list, right]


## Placa de la columna derecha con su rótulo. Devuelve [placa, caja].
func _side_plate(parent: Control, caption: String, warm := false) -> Array:
	var p := PanelContainer.new()
	var s := UiStyle.accent_plate(UiStyle.WARM, UiStyle.ORANGE, SIDE_TOP, 8) if warm else UiStyle.plate(UiStyle.ROW, 8)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 16 if not warm else 14
	s.content_margin_bottom = 16 if not warm else 14
	p.add_theme_stylebox_override("panel", s)
	parent.add_child(p)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	p.add_child(box)
	var e := UiStyle.eyebrow(caption)
	if warm:
		e.add_theme_color_override("font_color", Color("#FFB07C"))
	box.add_child(e)
	return [p, box]


func _build_sell() -> Control:
	var parts := _page("En tu bodega")
	sell_list = parts[1]
	var right: VBoxContainer = parts[2]
	var l := _side_plate(right, "Libro de cuentas")
	ledger_plate = l[0]
	ledger_table = GridContainer.new()
	ledger_table.columns = 3
	ledger_table.add_theme_constant_override("h_separation", 18)
	ledger_table.add_theme_constant_override("v_separation", 6)
	l[1].add_child(ledger_table)
	var d := _side_plate(right, "Deuda de remolque", true)
	debt_plate = d[0]
	debt_label = UiStyle.label("", 15)
	debt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d[1].add_child(debt_label)
	return parts[0]


func _build_buy() -> Control:
	var parts := _page("A la venta · va a la bodega de tu nave")
	buy_list = parts[1]
	var right: VBoxContainer = parts[2]
	var r := _side_plate(right, "Rumores del mercado")
	rumors_plate = r[0]
	var h := _side_plate(right, "Espacio en la bodega")
	hold_slots = GridContainer.new()
	hold_slots.columns = 20
	hold_slots.add_theme_constant_override("h_separation", 3)
	hold_slots.add_theme_constant_override("v_separation", 3)
	h[1].add_child(hold_slots)
	hold_slots_label = UiStyle.label("", 14, UiStyle.TEXT_2)
	h[1].add_child(hold_slots_label)
	return parts[0]


func _build_workshop() -> Control:
	var parts := _page("Mejoras de nave")
	upgrade_list = parts[1]
	var right: VBoxContainer = parts[2]
	var r := _side_plate(right, "Reparar casco")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	r[1].add_child(row)
	repair_bar = UiStyle.bar(0.0, UiStyle.BLUE, 10) as UiStyle.FillBar
	repair_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(repair_bar)
	repair_value = UiStyle.label("", 15)
	repair_value.add_theme_font_override("font", UiStyle.font(700))
	row.add_child(repair_value)
	repair_text = UiStyle.label("", 14, UiStyle.TEXT_2)
	repair_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r[1].add_child(repair_text)
	repair_button = UiStyle.button("Reparar", "primary")
	repair_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	repair_button.pressed.connect(_repair_hull)
	r[1].add_child(repair_button)
	var n := _side_plate(right, "Tu nave")
	ship_table = GridContainer.new()
	ship_table.columns = 2
	ship_table.add_theme_constant_override("h_separation", 12)
	ship_table.add_theme_constant_override("v_separation", 6)
	n[1].add_child(ship_table)
	return parts[0]


## Cambia de pestaña (0 Vender, 1 Comprar, 2 Taller). La activa va en naranja.
func show_tab(index: int) -> void:
	_tab = clampi(index, 0, _pages.size() - 1)
	for i in _pages.size():
		_pages[i].visible = i == _tab
		var b := _tab_buttons[i]
		var on := i == _tab
		var s := UiStyle.plate(UiStyle.ORANGE if on else Color(0, 0, 0, 0), 4)
		s.content_margin_left = 22
		s.content_margin_right = 22
		s.content_margin_top = 8
		s.content_margin_bottom = 8
		var hover := s.duplicate() as StyleBoxFlat
		if not on:
			hover.bg_color = UiStyle.ROW
		for k in ["normal", "pressed", "hover_pressed", "focus"]:
			b.add_theme_stylebox_override(k, s)
		b.add_theme_stylebox_override("hover", hover)
		var fg := Color("#1A0E06") if on else UiStyle.LABEL
		for k in ["font_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(k, fg)
		b.add_theme_color_override("font_hover_color", fg if on else UiStyle.TEXT)
		b.add_theme_font_override("font", UiStyle.font(700 if on else 600))


# --- Cada fotograma ----------------------------------------------------------

func _process(_delta: float) -> void:
	var st := GameState.current_station()
	header.text = st.display_name if st else ""
	var sys := GameState.current_system()
	var kind: String = KIND_NAMES.get(st.kind, st.kind) if st else ""
	eyebrow.text = ("%s · estación %s" % [sys.display_name if sys else "", kind]).to_upper()
	_chip_values[0].text = UiStyle.thousands(GameState.credits)
	_chip_values[1].text = "%d / %d" % [GameState.hold.total(), GameState.hold.capacity]
	_chip_values[2].text = str(GameState.cells())
	_chip_captions[3].text = "DÍA %d" % GameState.clock.day
	_chip_values[3].text = GameState.clock.time_string()
	debt_plate.visible = GameState.debt > 0
	debt_label.text = "Te quedan %s cr. Se descuentan solos de lo que vendas." % UiStyle.thousands(GameState.debt)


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


# --- Contenido ---------------------------------------------------------------

func _refresh() -> void:
	_process(0.0)
	var trade := GameState.trade_station()
	GameState.learn_station(trade.id)
	var state_text := GameState.market.state_text(trade.id)
	var state := GameState.market.state_of(trade.id)
	if state_text != "" and int(state.get("days_left", 0)) > 0:
		var days := int(state.days_left)
		state_text += " · %d %s" % [days, "día" if days == 1 else "días"]
	state_label.text = state_text
	state_plate.visible = state_text != ""
	_fill_ledger()
	_fill_sell()
	_fill_buy()
	_fill_rumors()
	_fill_hold_slots()
	_fill_upgrades()
	_fill_repair()
	_fill_ship()


func _fill_ledger() -> void:
	_clear(ledger_table)
	var day := GameState.clock.day
	var today: Dictionary = GameState.ledger.get(day, {})
	var yesterday: Dictionary = GameState.ledger.get(day - 1, {})
	ledger_plate.visible = GameState.ledger_text(day) != "" or GameState.ledger_text(day - 1) != ""
	for h in ["Actividad", "Hoy", "Ayer"]:
		var l := UiStyle.label(h, 15, UiStyle.LABEL)
		l.add_theme_font_override("font", UiStyle.font(700))
		ledger_table.add_child(l)
	for kind: String in GameState.LEDGER_KINDS:
		var n := UiStyle.label(GameState.LEDGER_NAMES[kind], 15)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ledger_table.add_child(n)
		var t := UiStyle.label(UiStyle.thousands(int(today.get(kind, 0))), 15)
		t.add_theme_font_override("font", UiStyle.font(700))
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ledger_table.add_child(t)
		var y := UiStyle.label(UiStyle.thousands(int(yesterday.get(kind, 0))), 15, UiStyle.TEXT_2)
		y.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ledger_table.add_child(y)


## Fila de lista con título, subtítulo, columnas de la derecha y botones.
func _row(title: String, subtitle: String, dimmed := false) -> PanelContainer:
	var row := Modal.make_row(title, subtitle, UiStyle.ROW if not dimmed else Color("#1C2230"), dimmed)
	var title_label := (Modal.row_box(row).get_child(0) as VBoxContainer).get_child(0) as Label
	title_label.add_theme_font_size_override("font_size", 17)
	return row


func _price(text: String) -> Label:
	var p := UiStyle.label(text, 19, UiStyle.PEACH, true)
	p.custom_minimum_size.x = 110
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return p


func _why(text: String) -> Label:
	var l := UiStyle.label(text, 13, UiStyle.RED)
	l.add_theme_font_override("font", UiStyle.font(600))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 140
	return l


func _fill_sell() -> void:
	_clear(sell_list)
	var ids := GameState.hold.items.keys()
	ids.sort()
	var any := false
	var st := GameState.trade_station()
	for id: String in ids:
		if not GameState.market.can_sell(id):
			continue
		any = true
		var n := GameState.hold.count(id)
		var sub := Modal.item_subtitle(id, GameState.hold)
		var it := GameState.content.item(Stack.id_of(id))
		if it and it.exclusive_origin != "":
			var f := GameState.galaxy.exclusive_factor(it, GameState.system_id)
			var origin := GameState.content.system(it.exclusive_origin)
			var extra := "exclusiva de %s" % (origin.display_name if origin else it.exclusive_origin)
			if f > 1.0:
				extra += " · +%d %% por distancia" % roundi((f - 1.0) * 100.0)
			sub = extra if sub == "" else sub + " · " + extra
		var row := _row(Modal.item_title(id), sub)
		var r := Modal.row_box(row)
		var count := UiStyle.label("×%d" % n, 16, UiStyle.TEXT_2)
		count.add_theme_font_override("font", UiStyle.font(600))
		count.custom_minimum_size.x = 56
		r.add_child(count)
		var trend := GameState.market.trend(st, Stack.id_of(id))
		var price_box := HBoxContainer.new()
		price_box.add_theme_constant_override("separation", 6)
		price_box.custom_minimum_size.x = 130
		price_box.alignment = BoxContainer.ALIGNMENT_END
		var p := UiStyle.label("%d cr/u" % GameState.unit_price(id, GameState.hold), 19, UiStyle.PEACH, true)
		price_box.add_child(p)
		price_box.add_child(UiStyle.label(TREND_ARROWS[trend], 15, TREND_COLORS[trend]))
		r.add_child(price_box)
		r.add_child(_button("Vender 1", func(): _sell(id, 1), "secondary"))
		r.add_child(_button("Vender todo", func(): _sell(id, GameState.hold.count(id))))
		sell_list.add_child(row)
	if not any:
		sell_list.add_child(_note("No llevas nada que vender en la bodega."))
	sell_list.add_child(_note("▲ ▼ = precio por encima o por debajo de lo normal."))


func _fill_buy() -> void:
	_clear(buy_list)
	var st := GameState.current_station()
	var trade := GameState.trade_station()
	if st and st.sells_cells:
		var cell := GameState.content.item(GameState.CELL_ID)
		var row := _row(cell.display_name, "Combustible de salto · ocupa 1 hueco")
		var r := Modal.row_box(row)
		r.add_child(_price("%d cr" % GameState.cell_price(st)))
		r.add_child(_button("Comprar 1", func(): _buy_cells(1), "secondary"))
		r.add_child(_button("Comprar 5", func(): _buy_cells(5)))
		buy_list.add_child(row)
	for id: String in GameState.market.goods(trade):
		var price := GameState.market.buy_price(trade, id)
		var it := GameState.content.item(id)
		var crop := GameState.content.crop_for_seed(id)
		var parts: Array[String] = []
		if crop:
			parts.append("%d días" % crop.days_to_grow)
		var stock := GameState.market.stock_left(trade, id)
		if stock > 0:
			parts.append("solo se vende aquí, vale más lejos · quedan %d" % stock)
		elif stock == 0:
			parts.append("solo se vende aquí")
		var sub := " · ".join(parts)
		var row := _row(it.display_name, sub.left(1).to_upper() + sub.substr(1))
		var r := Modal.row_box(row)
		if stock >= 0:
			var title_row := (r.get_child(0) as VBoxContainer)
			var name_label := title_row.get_child(0) as Label
			var line := HBoxContainer.new()
			line.add_theme_constant_override("separation", 8)
			title_row.add_child(line)
			title_row.move_child(line, 0)
			name_label.reparent(line)
			name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
			line.add_child(_badge("EXCLUSIVA"))
		r.add_child(_price("%d cr" % price if price >= 0 else "agotado hoy"))
		if price < 0:
			r.add_child(_why("Agotado hoy: vuelve mañana"))
		else:
			r.add_child(_button("Comprar 1", func(): _buy(id, 1), "secondary"))
			r.add_child(_button("Comprar 10", func(): _buy(id, 10)))
		buy_list.add_child(row)


func _badge(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	var s := UiStyle.plate(Color("#3A2A55"), 4)
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	p.add_theme_stylebox_override("panel", s)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var l := UiStyle.label(text, 12, Color("#D9C2FF"))
	l.add_theme_font_override("font", UiStyle.font(700))
	p.add_child(l)
	return p


func _fill_rumors() -> void:
	var st := GameState.current_station()
	rumors_plate.visible = st != null and st.sells_rumors
	var box := rumors_plate.get_child(0) as VBoxContainer
	while box.get_child_count() > 1:
		var c := box.get_child(1)
		box.remove_child(c)
		c.queue_free()
	if not rumors_plate.visible:
		return
	var t := UiStyle.label("Qué compran y venden las estaciones de otros 3 sistemas. "
		+ "Se apunta en el mapa (M) con el día.", 15, Color("#D5DBE6"))
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(t)
	var row := HBoxContainer.new()
	box.add_child(row)
	var p := UiStyle.label("%d cr" % GameState.RUMOR_PRICE, 19, UiStyle.PEACH, true)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(p)
	if GameState.credits < GameState.RUMOR_PRICE:
		row.add_child(_why("Te faltan %d cr" % (GameState.RUMOR_PRICE - GameState.credits)))
	else:
		row.add_child(_button("Comprar rumores", _buy_rumors))


func _fill_hold_slots() -> void:
	_clear(hold_slots)
	var cap := GameState.hold.capacity
	var used := GameState.hold.total()
	hold_slots.columns = clampi(cap, 1, 20)
	for i in cap:
		var c := ColorRect.new()
		c.custom_minimum_size = Vector2(0, 14)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.color = Color("#C9D2E3") if i < used else UiStyle.DISABLED_BG
		hold_slots.add_child(c)
	hold_slots_label.text = "%d ocupados · %d libres" % [used, maxi(cap - used, 0)]


func _fill_upgrades() -> void:
	_clear(upgrade_list)
	var for_sale := GameState.upgrades_for_sale()
	for id: String in for_sale:
		var u: UpgradeData = for_sale[id]
		var owned := id in GameState.upgrades
		var needs: Array[String] = []
		for k in u.requires:
			needs.append("%d× %s (llevas %d)" % [int(u.requires[k]), GameState.content.label(k), GameState.hold_count(k)])
		var has_mats := GameState.hold_has(u.requires)
		var plate := PanelContainer.new()
		var s := UiStyle.plate(UiStyle.ROW, 8)
		s.content_margin_left = 18
		s.content_margin_right = 18
		s.content_margin_top = 14
		s.content_margin_bottom = 14
		plate.add_theme_stylebox_override("panel", s)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		plate.add_child(row)
		row.add_child(UiStyle.icon_rect(UPGRADE_ICONS.get(u.stat, "caja"),
			UiStyle.BLUE if owned else UiStyle.LABEL, 36))
		var texts := VBoxContainer.new()
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		texts.add_theme_constant_override("separation", 4)
		row.add_child(texts)
		texts.add_child(UiStyle.label(u.display_name, 20, UiStyle.TEXT, true))
		var d := UiStyle.label(u.description, 14, UiStyle.TEXT_2)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texts.add_child(d)
		if not needs.is_empty():
			var m := UiStyle.label("Materiales en la bodega: " + ", ".join(needs), 14,
				UiStyle.GREEN if has_mats else UiStyle.RED)
			m.add_theme_font_override("font", UiStyle.font(600))
			m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			texts.add_child(m)
		var side := VBoxContainer.new()
		side.add_theme_constant_override("separation", 6)
		side.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(side)
		var p := _price("INSTALADA" if owned else "%s cr" % UiStyle.thousands(u.price))
		side.add_child(p)
		if not owned:
			if GameState.credits < u.price:
				side.add_child(_why("Te faltan %s cr" % UiStyle.thousands(u.price - GameState.credits)))
			elif not has_mats:
				side.add_child(_why("Faltan materiales"))
			else:
				var b := _button("Comprar", func(): _buy_upgrade(id))
				b.size_flags_horizontal = Control.SIZE_SHRINK_END
				side.add_child(b)
		upgrade_list.add_child(plate)


func _fill_repair() -> void:
	repair_bar.fraction = float(GameState.hull) / maxf(GameState.max_hull, 1)
	repair_value.text = "%d / %d" % [GameState.hull, GameState.max_hull]
	var cost := GameState.hull_repair_cost()
	repair_text.text = "%d cr por punto · reparar todo cuesta %s cr" % [
		GameState.HULL_REPAIR_PER_POINT, UiStyle.thousands(cost)]
	repair_button.text = "Reparar · %s cr" % UiStyle.thousands(cost)
	var full := GameState.hull >= GameState.max_hull
	var poor := GameState.credits < GameState.HULL_REPAIR_PER_POINT
	repair_button.disabled = full or poor
	if full:
		repair_text.text = "El casco está entero."
		repair_button.text = "Reparar"
	elif poor:
		repair_text.text += "\nTe faltan créditos: necesitas al menos %d cr." % GameState.HULL_REPAIR_PER_POINT


func _fill_ship() -> void:
	_clear(ship_table)
	var rows := [
		["Bodega", "%d huecos" % GameState.hold.capacity],
		["Casco máximo", str(GameState.max_hull)],
		["Alcance de salto", "%s al" % str(snappedf(GameState.current_range(), 0.1)).trim_suffix(".0")],
		["Armas", "Láser de combate"],
	]
	for pair in rows:
		var k := UiStyle.label(pair[0], 15, UiStyle.TEXT_2)
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ship_table.add_child(k)
		var v := UiStyle.label(pair[1], 15)
		v.add_theme_font_override("font", UiStyle.font(700))
		ship_table.add_child(v)


# --- Acciones ----------------------------------------------------------------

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


func _buy_rumors() -> void:
	var names := GameState.buy_rumors()
	if names.is_empty():
		info.text = "No tienes créditos suficientes."
	else:
		info.text = "Te cuentan cómo está el mercado en %s. Míralo en el mapa (M)." % ", ".join(names)
	_refresh()


func _repair_hull() -> void:
	if GameState.repair_hull():
		info.text = "Casco reparado (%d / %d)." % [GameState.hull, GameState.max_hull]
	_refresh()


func _buy_upgrade(id: String) -> void:
	if GameState.buy_upgrade(id):
		info.text = "Mejora instalada."
	_refresh()


func _button(text: String, action: Callable, kind := "primary") -> Button:
	var b := UiStyle.button(text, kind)
	b.add_theme_font_size_override("font_size", 15)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(action)
	return b


func _note(text: String) -> Label:
	var l := UiStyle.label(text, 13, Color("#7F8AA0"))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _clear(box: Node) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
