extends "res://scripts/ui/modal_panel.gd"
## Panel de nave (tecla I): módulos montados con su gasto, energía, escudo, casco,
## bodega, reparto de potencia y lo que llevas. El juego sigue mientras está abierto.
## Maqueta aprobada: lienzo «Interfaces de Nave 3D», tablero 17.

const GROUP_NAMES := {"tool": "Herramientas", "core": "Básicos", "internal": "Internos"}

## Escena de vuelo (la pone space_flight al abrirlo).
var flight: Node

var _bars := {}
var _power_box: HBoxContainer
var _cargo: VBoxContainer
var _range_label: Label


func _ready() -> void:
	super()
	set_panel_size(Vector2(1180, 680))
	var ship := GameState.ship
	set_eyebrow("Panel de nave")
	title_label.text = ship.ship().display_name if ship.ship() else ship.ship_id
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 20)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(cols)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.4
	left.add_theme_constant_override("separation", 6)
	cols.add_child(left)
	left.add_child(UiStyle.eyebrow("Módulos montados"))
	for g: String in ["tool", "core", "internal"]:
		var keys: Array[String] = []
		for key in ship.slot_keys():
			if ship.slot_type(key) == g:
				keys.append(key)
		if keys.is_empty():
			continue
		var e := UiStyle.eyebrow(GROUP_NAMES[g])
		e.add_theme_color_override("font_color", UiStyle.TEXT_2)
		left.add_child(e)
		for key in keys:
			left.add_child(_module_row(key))

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	cols.add_child(right)
	var stats := UiStyle.panel(UiStyle.ROW, 8)
	right.add_child(stats)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	stats.add_child(grid)
	for row in [["energia", "Energía", UiStyle.BLUE], ["escudo", "Escudo", Color("#9FD6FF")],
			["casco", "Casco", UiStyle.BLUE], ["bodega", "Bodega", Color("#C9D2E3")]]:
		var c := UiStyle.label(str(row[1]).to_upper(), 13, UiStyle.LABEL)
		c.add_theme_font_override("font", UiStyle.font(700))
		grid.add_child(c)
		var b := UiStyle.bar(0.0, row[2], 8) as UiStyle.FillBar
		b.custom_minimum_size.x = 200
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		grid.add_child(b)
		var v := UiStyle.label("", 14)
		v.add_theme_font_override("font", UiStyle.font(700))
		v.custom_minimum_size.x = 70
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		grid.add_child(v)
		_bars[row[0]] = [b, v]
	var head := HBoxContainer.new()
	right.add_child(head)
	var cap := UiStyle.eyebrow("Potencia")
	cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(cap)
	head.add_child(UiStyle.key_chip("V"))
	_power_box = HBoxContainer.new()
	_power_box.add_theme_constant_override("separation", 6)
	right.add_child(_power_box)
	right.add_child(UiStyle.eyebrow("En la bodega"))
	_cargo = VBoxContainer.new()
	_cargo.add_theme_constant_override("separation", 4)
	right.add_child(_cargo)
	_range_label = make_label("", UiStyle.TEXT_2, 14)
	right.add_child(_range_label)
	set_footer("La nave sigue su rumbo con el panel abierto.", [["V", "potencia"], ["Esc · I", "cerrar"]])
	_refresh()
	GameState.ship_changed.connect(_refresh)


func _exit_tree() -> void:
	if GameState.ship_changed.is_connected(_refresh):
		GameState.ship_changed.disconnect(_refresh)


func _process(_delta: float) -> void:
	_set_bar("escudo", GameState.shield, GameState.ship.shield_max(), "%d / %d")
	_set_bar("casco", GameState.hull, GameState.max_hull, "%d / %d")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("panel_nave"):
		get_viewport().set_input_as_handled()
		close()
		return
	if event.is_action_pressed("potencia"):
		get_viewport().set_input_as_handled()
		GameState.cycle_power()
		return
	super(event)


## Una línea por módulo montado con su gasto («Planta de energía 2C · da 12»).
func module_lines() -> Array[String]:
	var out: Array[String] = []
	var ship := GameState.ship
	for key in ship.slot_keys():
		var m := ship.module_at(key)
		if m:
			out.append("%s · %s" % [m.display_name, _effect(m)])
	return out


func _effect(m: ModuleData) -> String:
	if m.kind == "planta":
		return "da %s" % Loadout._num(m.value)
	if m.kind == "bodega" and m.energy <= 0.0:
		return "%d huecos" % roundi(m.value)
	return "gasta %s" % Loadout._num(m.energy)


func _module_row(key: String) -> PanelContainer:
	var ship := GameState.ship
	var m := ship.module_at(key)
	var prefix: String = {"tool": "T", "core": "B", "internal": "I"}[ship.slot_type(key)]
	var title := "%s%d   %s" % [prefix, ship.slot_size(key), m.display_name if m else "— vacío —"]
	var row := make_row(title, "", UiStyle.ROW, m == null)
	if m:
		var e := UiStyle.label(_effect(m), 14, UiStyle.PEACH if m.kind == "planta" else UiStyle.TEXT_2)
		e.add_theme_font_override("font", UiStyle.font(700))
		row_box(row).add_child(e)
	return row


func _set_bar(key: String, value: float, top: float, fmt: String) -> void:
	var b: UiStyle.FillBar = _bars[key][0]
	var v: Label = _bars[key][1]
	b.fraction = value / maxf(top, 0.001)
	v.text = "—" if top <= 0.0 else fmt % [roundi(value), roundi(top)]


func _refresh() -> void:
	var ship := GameState.ship
	var used := ship.energy_used()
	var total := ship.energy_total()
	(_bars["energia"][0] as UiStyle.FillBar).fraction = used / maxf(total, 0.001)
	(_bars["energia"][1] as Label).text = "%s / %s" % [Loadout._num(used), Loadout._num(total)]
	_set_bar("bodega", GameState.hold.total(), GameState.hold.capacity, "%d / %d")
	_process(0.0)
	for c in _power_box.get_children():
		c.queue_free()
	for mode: String in ["motores", "equilibrado", "escudo"]:
		var active := mode == GameState.power_mode
		var chip := UiStyle.button(GameState.POWER_NAMES[mode], "accent" if active else "secondary")
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip.focus_mode = Control.FOCUS_NONE
		chip.pressed.connect(_set_power.bind(mode))
		_power_box.add_child(chip)
	for c in _cargo.get_children():
		c.queue_free()
	var keys := GameState.hold.items.keys()
	keys.sort()
	if keys.is_empty():
		_cargo.add_child(make_label("La bodega está vacía.", UiStyle.TEXT_2, 14))
	for k: String in keys:
		var line := HBoxContainer.new()
		var n := UiStyle.label(item_title(k), 14)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(n)
		var q := UiStyle.label(str(GameState.hold.count(k)), 14)
		q.add_theme_font_override("font", UiStyle.font(700))
		line.add_child(q)
		_cargo.add_child(line)
	_range_label.text = "Alcance de salto con esta carga: %s al" % str(snappedf(GameState.current_range(), 0.1)).replace(".", ",")


func _set_power(mode: String) -> void:
	while GameState.power_mode != mode:
		GameState.cycle_power()
