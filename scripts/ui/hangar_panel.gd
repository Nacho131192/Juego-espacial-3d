extends "res://scripts/ui/modal_panel.gd"
## Hangar de la base (E junto a la nave posada): tus naves, con su carga y su equipo.
## Elegir otra cambia la nave de la pista; «Despegar» (o E) sale al espacio con ella.

## Se emite al pulsar «Despegar»: la base cierra la ventana y despega.
signal take_off_requested

const SPEED_NAMES := [[0.85, "lenta"], [1.05, "normal"], [99.0, "rápida"]]

var _cards_box: HBoxContainer
var _cards: Dictionary = {}
var _use_buttons: Dictionary = {}
var _status: Label


func _ready() -> void:
	super()
	set_panel_size(Vector2(1180, 640))
	set_eyebrow("Hangar · tu base")
	title_label.text = "Elige tu nave"
	_cards_box = HBoxContainer.new()
	_cards_box.add_theme_constant_override("separation", 16)
	_cards_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(_cards_box)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 14)
	body.add_child(bottom)
	_status = make_label("Solo una nave sale contigo; las demás esperan aquí con su carga.", UiStyle.TEXT_2, 14)
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(_status)
	var go := UiStyle.button("Despegar", "accent")
	go.add_theme_font_size_override("font_size", 18)
	go.custom_minimum_size.x = 200
	go.pressed.connect(_take_off)
	bottom.add_child(go)
	set_footer("Las naves guardadas conservan su carga, su casco y sus módulos.", [["E", "despegar"], ["Esc", "cerrar"]])
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		_take_off()
		return
	super(event)


## Ids de nave en el orden de las tarjetas (la que usas primero).
func ship_ids() -> Array[String]:
	return GameState.owned_ship_ids()


## Texto de la tarjeta de una nave (para las pruebas).
func card_text(id: String) -> String:
	var card: Control = _cards.get(id)
	if card == null:
		return ""
	var out := ""
	for l in card.find_children("*", "Label", true, false):
		out += (l as Label).text + "\n"
	for b in card.find_children("*", "Button", true, false):
		out += (b as Button).text + "\n"
	return out


func use_button(id: String) -> Button:
	return _use_buttons.get(id) as Button


func _refresh() -> void:
	for c in _cards_box.get_children():
		_cards_box.remove_child(c)
		c.queue_free()
	_cards.clear()
	_use_buttons.clear()
	for id in ship_ids():
		var card := _card(id)
		_cards[id] = card
		_cards_box.add_child(card)


func _card(id: String) -> PanelContainer:
	var in_use := id == GameState.ship.ship_id
	var data := GameState.content.ship(id)
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var st := UiStyle.accent_plate(UiStyle.ROW, UiStyle.ORANGE, SIDE_TOP, 8) if in_use else UiStyle.plate(UiStyle.ROW, 8)
	st.content_margin_left = 18
	st.content_margin_right = 18
	st.content_margin_top = 14
	st.content_margin_bottom = 14
	p.add_theme_stylebox_override("panel", st)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	p.add_child(box)
	var head := HBoxContainer.new()
	box.add_child(head)
	var name := UiStyle.label(data.display_name if data else id, 24, Color.WHITE, true)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(name)
	if in_use:
		var badge := UiStyle.label("En uso", 14, UiStyle.ORANGE)
		badge.add_theme_font_override("font", UiStyle.font(700))
		head.add_child(badge)
	if data:
		box.add_child(make_label(data.description, UiStyle.TEXT_2, 14))
	var l := _loadout(id)
	var cargo := _cargo(id)
	var hull := GameState.hull if in_use else int(GameState.hangar[id].get("hull", l.max_hull()))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 5)
	box.add_child(grid)
	var tools: Array[String] = []
	for key in l.slot_keys():
		if l.slot_type(key) == "tool" and l.module_at(key):
			tools.append(l.module_at(key).display_name)
	var rows := [
		["Casco", "%d / %d" % [hull, l.max_hull()]],
		["Bodega", "%d / %d" % [cargo, l.hold_capacity()]],
		["Escudo", "—" if l.shield_max() <= 0.0 else Loadout._num(l.shield_max())],
		["Velocidad", "%s (× %s)" % [_speed_name(l.speed_mult()), ("%.2f" % l.speed_mult()).replace(".", ",")]],
		["Alcance de salto", "%s al" % Loadout._num(l.jump_base())],
		["Herramientas", ", ".join(tools) if not tools.is_empty() else "ninguna"],
		["Huecos internos", " · ".join(_sizes(l, "internal"))],
	]
	for r in rows:
		var k := UiStyle.label(r[0], 14, UiStyle.TEXT_2)
		grid.add_child(k)
		var v := UiStyle.label(r[1], 14)
		v.add_theme_font_override("font", UiStyle.font(700))
		v.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(v)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	if in_use:
		box.add_child(make_label("Es la que está en la pista.", UiStyle.TEXT_2, 14))
	else:
		var why := GameState.why_not_switch(id)
		var b := UiStyle.button("Usar esta", "primary")
		b.disabled = why != ""
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.pressed.connect(_use.bind(id))
		box.add_child(b)
		_use_buttons[id] = b
		if why != "":
			var w := make_label(why, UiStyle.RED, 13)
			box.add_child(w)
	return p


func _loadout(id: String) -> Loadout:
	if id == GameState.ship.ship_id:
		return GameState.ship
	return Loadout.from_dict(GameState.content, GameState.hangar[id].get("ship", {"ship_id": id}))


func _cargo(id: String) -> int:
	if id == GameState.ship.ship_id:
		return GameState.hold.total()
	var inv := Inventory.new()
	inv.load_dict(GameState.hangar[id].get("hold", {}))
	return inv.total()


func _sizes(l: Loadout, kind: String) -> Array[String]:
	var out: Array[String] = []
	for key in l.slot_keys():
		if l.slot_type(key) == kind:
			out.append(str(l.slot_size(key)))
	return out


func _speed_name(mult: float) -> String:
	for pair in SPEED_NAMES:
		if mult < float(pair[0]):
			return str(pair[1])
	return "rápida"


func _use(id: String) -> void:
	var why := GameState.switch_ship(id)
	if why == "":
		_status.text = "%s está ahora en la pista." % GameState.content.ship(id).display_name
	else:
		_status.text = why
	_refresh()


func _take_off() -> void:
	take_off_requested.emit()
