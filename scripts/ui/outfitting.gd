class_name Outfitting
extends VBoxContainer
## Pantalla de equipamiento: la nave como lista de huecos, los módulos que caben en
## el hueco elegido (con la comparación en cifras) y tus módulos guardados.
## La usan el Taller de la estación y, con allow_buy = false, el hangar de la base.
## Maqueta aprobada: lienzo «Interfaces de Nave 3D», tablero 16.

signal changed

const GROUPS := [["tool", "Herramientas"], ["core", "Básicos"], ["internal", "Internos"]]
const SLOT_PREFIX := {"tool": "T", "core": "B", "internal": "I"}

## false en el hangar: solo se montan módulos guardados.
var allow_buy := true
## Último mensaje de una acción ("" si fue bien y no hay nada que decir).
var last_message := ""

var _selected := ""
var _energy_bar: UiStyle.FillBar
var _energy_label: Label
var _slots_box: VBoxContainer
var _offers_caption: Label
var _offers_box: VBoxContainer
var _stored_box: VBoxContainer
var _slot_buttons: Dictionary = {}
var _buy_buttons: Dictionary = {}


func _init() -> void:
	add_theme_constant_override("separation", 12)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var energy := HBoxContainer.new()
	energy.add_theme_constant_override("separation", 12)
	add_child(energy)
	energy.add_child(UiStyle.eyebrow("Energía"))
	_energy_bar = UiStyle.bar(0.0, UiStyle.BLUE, 10) as UiStyle.FillBar
	_energy_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	energy.add_child(_energy_bar)
	_energy_label = UiStyle.label("", 15)
	_energy_label.add_theme_font_override("font", UiStyle.font(700))
	energy.add_child(_energy_label)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 18)
	add_child(cols)
	_slots_box = VBoxContainer.new()
	_slots_box.add_theme_constant_override("separation", 6)
	_slots_box.custom_minimum_size.x = 290
	cols.add_child(_slots_box)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(right)
	_offers_caption = UiStyle.eyebrow("")
	right.add_child(_offers_caption)
	_offers_box = VBoxContainer.new()
	_offers_box.add_theme_constant_override("separation", 8)
	right.add_child(_offers_box)
	right.add_child(UiStyle.eyebrow("Guardados"))
	_stored_box = VBoxContainer.new()
	_stored_box.add_theme_constant_override("separation", 8)
	right.add_child(_stored_box)


func _ready() -> void:
	refresh()


## Botones de hueco por clave (para las pruebas).
func slot_buttons() -> Dictionary:
	return _slot_buttons


## Botón «Comprar y montar» del módulo en el hueco elegido (null si no hay o no se puede).
func buy_button(module_id: String) -> Button:
	return _buy_buttons.get(module_id) as Button


func select_slot(key: String) -> void:
	_selected = key
	refresh()


func refresh() -> void:
	var ship := GameState.ship
	if ship == null:
		return
	var keys := ship.slot_keys()
	if not _selected in keys:
		_selected = _first_empty(keys)
	var used := ship.energy_used()
	var total := ship.energy_total()
	_energy_bar.fraction = used / maxf(total, 0.001)
	_energy_label.text = "%s / %s" % [Loadout._num(used), Loadout._num(total)]
	_fill_slots()
	_fill_offers()
	_fill_stored()


# --- Huecos ------------------------------------------------------------------

## Al entrar se elige el primer hueco interno vacío (o el primero interno, o el primero).
func _first_empty(keys: Array[String]) -> String:
	var ship := GameState.ship
	var first_internal := ""
	for key in keys:
		if ship.slot_type(key) == "internal":
			if ship.module_at(key) == null:
				return key
			if first_internal == "":
				first_internal = key
	return first_internal if first_internal != "" else keys[0]


func _fill_slots() -> void:
	_clear(_slots_box)
	_slot_buttons.clear()
	var ship := GameState.ship
	var data := ship.ship()
	_slots_box.add_child(UiStyle.eyebrow("Tu nave · %s" % (data.display_name if data else ship.ship_id)))
	for g in GROUPS:
		var keys: Array[String] = []
		for key in ship.slot_keys():
			if ship.slot_type(key) == g[0]:
				keys.append(key)
		if keys.is_empty():
			continue
		var caption: String = g[1]
		if g[0] == "core":
			caption += " · tamaño %d" % ship.slot_size(keys[0])
		var e := UiStyle.eyebrow(caption)
		e.add_theme_color_override("font_color", UiStyle.TEXT_2)
		_slots_box.add_child(e)
		for key in keys:
			_slots_box.add_child(_slot_button(key))


func _slot_button(key: String) -> Button:
	var ship := GameState.ship
	var m := ship.module_at(key)
	var tag := "%s%d" % [SLOT_PREFIX[ship.slot_type(key)], ship.slot_size(key)]
	var text := "%s   %s" % [tag, m.display_name if m else "— vacío —"]
	if m:
		text += "   ·   %s" % _module_effect(m)
	var b := UiStyle.button(text, "accent" if key == _selected else "secondary")
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 14)
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.pressed.connect(select_slot.bind(key))
	_slot_buttons[key] = b
	return b


## Lo que hace un módulo en una frase corta: «da 12», «gasta 1», «20 huecos».
func _module_effect(m: ModuleData) -> String:
	match m.kind:
		"planta":
			return "da %s" % Loadout._num(m.value)
		"bodega":
			return "%d huecos · gasta %s" % [roundi(m.value), Loadout._num(m.energy)] if m.energy > 0 else "%d huecos" % roundi(m.value)
	return "gasta %s" % Loadout._num(m.energy)


# --- Ofertas -----------------------------------------------------------------

## Módulos que se ofrecen para el hueco elegido: {"id", "price", "why", "compare"}.
func offer_rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not allow_buy or _selected == "":
		return out
	var ship := GameState.ship
	var current := ship.module_at(_selected)
	for id: String in GameState.modules_for_sale():
		var m := GameState.content.module(id)
		if current and current.id == id:
			continue
		if not _fits_shape(_selected, m):
			continue
		out.append({"id": id, "price": m.price, "why": GameState.why_not_buy(_selected, id),
			"compare": compare_text(id)})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.price) < int(b.price))
	return out


## Si el módulo es del tipo y tamaño que admite el hueco (la energía y el dinero aparte).
func _fits_shape(key: String, m: ModuleData) -> bool:
	var ship := GameState.ship
	if m.slot_type != ship.slot_type(key):
		return false
	if m.slot_type == "core":
		return Loadout.CORE_KEYS[key] == m.kind and m.size == ship.slot_size(key)
	return m.size <= ship.slot_size(key)


func _fill_offers() -> void:
	_clear(_offers_box)
	_buy_buttons.clear()
	var ship := GameState.ship
	var kind_name: String = {"tool": "de herramienta", "core": "básico", "internal": "interno"}[ship.slot_type(_selected)]
	_offers_caption.text = ("Para el hueco %s de tamaño %d" % [kind_name, ship.slot_size(_selected)]).to_upper()
	var current := ship.module_at(_selected)
	if current and ship.slot_type(_selected) != "core":
		var why := GameState.why_not_unmount(_selected)
		var parts := _card(current.display_name, "", "Montado en este hueco")
		if why == "":
			(parts[1] as HBoxContainer).add_child(_button("Desmontar", _unmount, "secondary"))
		else:
			(parts[1] as HBoxContainer).add_child(_why(why))
		_offers_box.add_child(parts[0])
	if not allow_buy:
		return
	var rows := offer_rows()
	if rows.is_empty():
		_offers_box.add_child(_note("Aquí no se vende nada más para este hueco."))
	for r in rows:
		var m := GameState.content.module(str(r.id))
		var parts := _card(m.display_name, "%s cr" % UiStyle.thousands(int(r.price)), "   ".join(r.compare))
		if str(r.why) == "":
			var b := _button("Comprar y montar", _buy.bind(str(r.id)))
			_buy_buttons[str(r.id)] = b
			(parts[1] as HBoxContainer).add_child(b)
		else:
			(parts[1] as HBoxContainer).add_child(_why(str(r.why)))
		_offers_box.add_child(parts[0])


## Lo que cambia si el módulo se monta en el hueco elegido: «Bodega 20 → 30».
func compare_text(module_id: String) -> Array[String]:
	var out: Array[String] = []
	var ship := GameState.ship
	var m := GameState.content.module(module_id)
	if m == null or _selected == "":
		return out
	var after := Loadout.from_dict(GameState.content, ship.to_dict())
	after.slots[_selected] = module_id
	_compare_line(out, "Bodega", ship.hold_capacity(), after.hold_capacity())
	_compare_line(out, "Casco", ship.max_hull(), after.max_hull())
	_compare_line(out, "Escudo", ship.shield_max(), after.shield_max())
	_compare_line(out, "Plazas", ship.passenger_seats(), after.passenger_seats())
	_compare_line(out, "Minería", ship.mining_power(), after.mining_power())
	if not is_equal_approx(ship.jump_base(), after.jump_base()):
		out.append("Alcance %s → %s al" % ["%.1f" % ship.jump_base(), "%.1f" % after.jump_base()].map(
			func(t: String) -> String: return t.replace(".", ",")))
	if not is_equal_approx(ship.speed_mult(), after.speed_mult()):
		out.append("Velocidad × %s → × %s" % ["%.2f" % ship.speed_mult(), "%.2f" % after.speed_mult()].map(
			func(t: String) -> String: return t.replace(".", ",")))
	if is_equal_approx(ship.energy_used(), after.energy_used()) and is_equal_approx(ship.energy_total(), after.energy_total()):
		out.append("Energía igual")
	elif is_equal_approx(ship.energy_total(), after.energy_total()):
		out.append("Energía %s → %s / %s" % [Loadout._num(ship.energy_used()), Loadout._num(after.energy_used()),
			Loadout._num(after.energy_total())])
	else:
		out.append("Energía %s / %s → %s / %s" % [Loadout._num(ship.energy_used()), Loadout._num(ship.energy_total()),
			Loadout._num(after.energy_used()), Loadout._num(after.energy_total())])
	return out


func _compare_line(out: Array[String], caption: String, before: float, after: float) -> void:
	if is_equal_approx(before, after):
		return
	var a := "—" if before <= 0.0 else Loadout._num(before)
	var b := "—" if after <= 0.0 else Loadout._num(after)
	out.append("%s %s → %s" % [caption, a, b])


# --- Guardados ---------------------------------------------------------------

func _fill_stored() -> void:
	_clear(_stored_box)
	if GameState.stored_modules.is_empty():
		_stored_box.add_child(_note("Lo que desmontas va aquí: puedes montarlo en cualquier Taller o en tu base. Venderlo devuelve el 80 %."))
		return
	var ids := GameState.stored_modules.duplicate()
	ids.sort()
	var seen := {}
	for id: String in ids:
		if seen.has(id):
			continue
		seen[id] = true
		var m := GameState.content.module(id)
		if m == null:
			continue
		var count := GameState.stored_modules.count(id)
		var title := m.display_name if count == 1 else "%s × %d" % [m.display_name, count]
		var why := GameState.ship.why_not_fit(_selected, id)
		var sub := "   ".join(compare_text(id)) if why == "" else "No cabe aquí: %s" % why
		var parts := _card(title, "", sub)
		var actions: HBoxContainer = parts[1]
		if why == "":
			actions.add_child(_button("Montar", _mount.bind(id)))
		var resale := roundi(m.price * GameState.MODULE_RESALE)
		actions.add_child(_button("Vender · %s cr" % UiStyle.thousands(resale), _sell.bind(id), "secondary"))
		_stored_box.add_child(parts[0])


# --- Acciones ----------------------------------------------------------------

func _buy(id: String) -> void:
	last_message = GameState.buy_module(_selected, id)
	if last_message == "":
		last_message = "Montado: %s." % GameState.content.module(id).display_name
	_done()


func _unmount() -> void:
	var m := GameState.ship.module_at(_selected)
	last_message = GameState.unmount_module(_selected)
	if last_message == "" and m:
		last_message = "Desmontado: %s. Está en tus módulos guardados." % m.display_name
	_done()


func _mount(id: String) -> void:
	last_message = GameState.mount_stored(_selected, id)
	if last_message == "":
		last_message = "Montado: %s." % GameState.content.module(id).display_name
	_done()


func _sell(id: String) -> void:
	var got := GameState.sell_stored(id)
	last_message = "Vendido por %d créditos." % got if got > 0 else ""
	_done()


func _done() -> void:
	refresh()
	changed.emit()


# --- Piezas ------------------------------------------------------------------

## Tarjeta de módulo: nombre y precio arriba, detalle debajo y una fila de acciones.
## Devuelve [tarjeta, acciones].
func _card(title: String, price: String, detail: String) -> Array:
	var p := PanelContainer.new()
	var st := UiStyle.plate(UiStyle.ROW, 8)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 8
	st.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", st)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	p.add_child(col)
	var top := HBoxContainer.new()
	col.add_child(top)
	var t := UiStyle.label(title, 16, Color.WHITE)
	t.add_theme_font_override("font", UiStyle.font(700))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	if price != "":
		top.add_child(_price(price))
	if detail != "":
		var d := UiStyle.label(detail, 13, UiStyle.TEXT_2)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(d)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	col.add_child(actions)
	return [p, actions]


func _price(text: String) -> Label:
	var p := UiStyle.label(text, 17, UiStyle.PEACH, true)
	p.custom_minimum_size.x = 90
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return p


func _why(text: String) -> Label:
	var l := UiStyle.label(text, 13, UiStyle.RED)
	l.add_theme_font_override("font", UiStyle.font(600))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _button(text: String, action: Callable, kind := "primary") -> Button:
	var b := UiStyle.button(text, kind)
	b.add_theme_font_size_override("font_size", 14)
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
