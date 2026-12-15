extends CanvasLayer
## HUD del espacio en estilo C (maqueta 03): placa de estado (sistema, día, casco,
## bodega, créditos, células, deuda), lo listo en tu base, placa de supercrucero,
## chip de acción, avisos, barra de acciones y chips de teclas.

var player: Node

## Tipo de casilla -> [nombre, icono, color del icono].
const BAR_INFO := {
	"laser_combate": ["Láser combate", "laser", UiStyle.BLUE],
	"laser_minero": ["Láser minero", "laser_minero", Color("#F2A65A")],
	"dormir": ["Dormir", "luna", Color("#C9D2E3")],
}
var bar: ActionBar

var status_plate: PanelContainer
var system_label: Label
var day_label: Label
var shield_bar: UiStyle.FillBar
var shield_label: Label
var _shield_caption: Label
var hull_bar: UiStyle.FillBar
var hull_label: Label
var hold_bar: UiStyle.FillBar
var hold_label: Label
var credits_label: Label
var cells_label: Label
var debt_label: Label
## Modo de potencia activo (la casilla naranja).
var power_label: Label
var _power_segments: Dictionary = {}
## Lo que hay terminado en tu base (parcelas, fábrica), debajo de la placa de estado.
var ready_plate: PanelContainer
var ready_label: Label
var cruise_plate: PanelContainer
var cruise_eyebrow: Label
var cruise_label: Label
var cruise_hint: Label
var action_chip: PanelContainer
var prompt_label: Label
var warning_plate: PanelContainer
var warning_label: Label
var key_chips: Control

var _prompt := ""
var _warning_time := 0.0


func _ready() -> void:
	add_to_group("space_hud")
	_build_status()
	ready_plate = PanelContainer.new()
	ready_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rs := UiStyle.accent_plate(Color(UiStyle.WARM, 0.92), UiStyle.GREEN, SIDE_LEFT, 8)
	rs.content_margin_left = 16
	rs.content_margin_right = 16
	ready_plate.add_theme_stylebox_override("panel", rs)
	ready_label = UiStyle.label("", 14)
	ready_label.add_theme_font_override("font", UiStyle.font(600))
	ready_plate.add_child(ready_label)
	ready_plate.visible = false
	add_child(ready_plate)
	_build_cruise()
	warning_plate = HudKit.warning_plate()
	warning_label = warning_plate.get_child(0) as Label
	warning_plate.visible = false
	HudKit.notice_layer(self).add_child(warning_plate)
	action_chip = HudKit.action_chip(0.66)
	prompt_label = action_chip.get_child(0).get_node("Text") as Label
	action_chip.visible = false
	add_child(action_chip)
	bar = ActionBar.new()
	add_child(bar)
	key_chips = HudKit.key_row([["N", "sistema"], ["I", "nave"], ["V", "potencia"], ["M", "mapa"], ["J", "supercrucero"], ["H", "controles"]])
	add_child(key_chips)


func _build_status() -> void:
	status_plate = HudKit.plate(UiStyle.PLATE, 0.88)
	status_plate.position = Vector2(28, 24)
	status_plate.custom_minimum_size.x = 330
	add_child(status_plate)
	var box := HudKit.content(status_plate)
	var top := HBoxContainer.new()
	box.add_child(top)
	system_label = UiStyle.label("", 20, UiStyle.TEXT, true)
	system_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(system_label)
	day_label = UiStyle.label("", 14, UiStyle.LABEL)
	top.add_child(day_label)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)
	var sh := _bar_row(grid, "Escudo", Color("#9FD6FF"))
	shield_bar = sh[0]
	shield_label = sh[1]
	_shield_caption = sh[2]
	var h := _bar_row(grid, "Casco", UiStyle.BLUE)
	hull_bar = h[0]
	hull_label = h[1]
	var b := _bar_row(grid, "Bodega", Color("#C9D2E3"))
	hold_bar = b[0]
	hold_label = b[1]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	box.add_child(row)
	credits_label = HudKit.stat(row, "Créditos", UiStyle.PEACH)
	cells_label = HudKit.stat(row, "Células")
	debt_label = HudKit.stat(row, "Deuda", UiStyle.RED)
	_build_power(box)


## Reparto de potencia: rótulo con su tecla y tres casillas, la activa en naranja.
func _build_power(box: VBoxContainer) -> void:
	var head := HBoxContainer.new()
	box.add_child(head)
	var cap := UiStyle.eyebrow("Potencia")
	cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(cap)
	head.add_child(UiStyle.key_chip("V"))
	var track := PanelContainer.new()
	var ts := StyleBoxFlat.new()
	ts.bg_color = UiStyle.SUNK
	ts.set_content_margin_all(3)
	track.add_theme_stylebox_override("panel", ts)
	box.add_child(track)
	var segs := HBoxContainer.new()
	segs.add_theme_constant_override("separation", 3)
	track.add_child(segs)
	for mode in ["motores", "equilibrado", "escudo"]:
		var seg := PanelContainer.new()
		seg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		segs.add_child(seg)
		var l := UiStyle.label(GameState.POWER_NAMES[mode], 13, UiStyle.LABEL)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		seg.add_child(l)
		_power_segments[mode] = [seg, l]
	_update_power()


func _update_power() -> void:
	for mode: String in _power_segments:
		var seg: PanelContainer = _power_segments[mode][0]
		var l: Label = _power_segments[mode][1]
		var active := mode == GameState.power_mode
		var st: StyleBox = UiStyle.plate(UiStyle.ORANGE, 4) if active else StyleBoxEmpty.new()
		st.content_margin_top = 3
		st.content_margin_bottom = 3
		seg.add_theme_stylebox_override("panel", st)
		l.add_theme_color_override("font_color", Color("#1A0E06") if active else UiStyle.LABEL)
		l.add_theme_font_override("font", UiStyle.font(700 if active else 600))
		if active:
			power_label = l


func _bar_row(grid: GridContainer, caption: String, color: Color) -> Array:
	var c := UiStyle.label(caption.to_upper(), 13, UiStyle.LABEL)
	c.add_theme_font_override("font", UiStyle.font(700))
	grid.add_child(c)
	var bar_node := UiStyle.bar(0.0, color, 8) as UiStyle.FillBar
	bar_node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grid.add_child(bar_node)
	var v := UiStyle.label("", 13)
	v.add_theme_font_override("font", UiStyle.font(700))
	v.custom_minimum_size.x = 44
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	grid.add_child(v)
	return [bar_node, v, c]


func _build_cruise() -> void:
	cruise_plate = PanelContainer.new()
	cruise_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := UiStyle.plate(Color(UiStyle.PLATE, 0.9), 8)
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	cruise_plate.add_theme_stylebox_override("panel", s)
	cruise_plate.anchor_left = 0.5
	cruise_plate.anchor_right = 0.5
	cruise_plate.anchor_top = 0.77
	cruise_plate.anchor_bottom = 0.77
	cruise_plate.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	cruise_plate.add_child(row)
	cruise_eyebrow = UiStyle.eyebrow("")
	cruise_eyebrow.add_theme_color_override("font_color", UiStyle.BLUE)
	row.add_child(cruise_eyebrow)
	cruise_label = UiStyle.label("", 15)
	cruise_label.add_theme_font_override("font", UiStyle.font(600))
	row.add_child(cruise_label)
	cruise_hint = UiStyle.label("", 13, UiStyle.LABEL)
	row.add_child(cruise_hint)
	cruise_plate.visible = false
	add_child(cruise_plate)


func _process(delta: float) -> void:
	var sys := GameState.current_system()
	system_label.text = sys.display_name if sys else "?"
	day_label.text = "Día %d · %s" % [GameState.clock.day, GameState.clock.time_string()]
	var top_shield := GameState.ship.shield_max() if GameState.ship else 0.0
	for n: CanvasItem in [_shield_caption, shield_bar, shield_label]:
		n.visible = top_shield > 0.0
	if top_shield > 0.0:
		shield_bar.fraction = GameState.shield / top_shield
		shield_label.text = str(roundi(GameState.shield))
	if power_label == null or power_label.text != GameState.POWER_NAMES[GameState.power_mode]:
		_update_power()
	hull_bar.fraction = float(GameState.hull) / maxf(GameState.max_hull, 1)
	hull_label.text = str(GameState.hull)
	hold_bar.fraction = float(GameState.hold.total()) / maxf(GameState.hold.capacity, 1)
	hold_label.text = "%d/%d" % [GameState.hold.total(), GameState.hold.capacity]
	credits_label.text = UiStyle.thousands(GameState.credits)
	cells_label.text = str(GameState.cells())
	debt_label.text = UiStyle.thousands(GameState.debt)
	debt_label.get_parent().visible = GameState.debt > 0
	var ready := GameState.ready_text()
	ready_label.text = "EN TU BASE · " + ready if ready != "" else ""
	ready_plate.visible = ready != ""
	ready_plate.position = status_plate.position + Vector2(0, status_plate.size.y + 10)
	var slot: int = player.slot if player else 0
	_update_bar(slot)
	var prompt := _prompt
	if prompt == "" and player and player.slot == player.sleep_slot():
		prompt = "E: dormir en la nave (guarda la partida)"
	HudKit.set_action(action_chip, prompt)
	var flight := get_parent()
	if flight and flight.has_method("hud_supercruise_text"):
		show_cruise(flight.hud_supercruise_text())
	_warning_time -= delta
	if _warning_time <= 0.0:
		warning_label.text = ""
	warning_plate.visible = warning_label.text != ""


## Barra de acciones según las herramientas montadas (más «Dormir»).
func _update_bar(slot: int) -> void:
	var entries: Array[String] = player.bar_entries() if player else ["laser_combate", "laser_minero", "dormir"] as Array[String]
	var names: Array = []
	var icons: Array[String] = []
	var colors: Array[Color] = []
	var counts: Array[int] = []
	for k in entries:
		var info: Array = BAR_INFO.get(k, [k, "caja", UiStyle.TEXT])
		names.append(info[0])
		icons.append(info[1])
		colors.append(info[2])
		counts.append(0)
	bar.set_icons(icons, counts, colors)
	bar.show_slots(names, slot)


## Placa de supercrucero: rótulo azul (SUPERCRUCERO, SOBRECALENTADO, RECARGANDO…),
## el texto y una pista de tecla. "" la oculta.
func show_cruise(text: String) -> void:
	cruise_plate.visible = text != ""
	if text == "":
		return
	var eyebrow := ""
	var rest := text
	var hint := ""
	if text.begins_with("Destino: "):
		eyebrow = "DESTINO"
		rest = text.trim_prefix("Destino: ")
	else:
		var words := text.split(" ")
		var caps: Array[String] = []
		for w in words:
			if w.length() > 1 and w == w.to_upper() and w.to_lower() != w:
				caps.append(w)
			else:
				break
		eyebrow = " ".join(caps)
		rest = text.substr(eyebrow.length()).strip_edges().trim_prefix("→").strip_edges()
	var parts: Array[String] = []
	for part in rest.split(" · "):
		parts.append(part.strip_edges())
	if parts.size() > 1 and (parts[-1].begins_with("J:") or parts[-1] == "SOBRECARGA"):
		hint = "Sobrecarga activa" if parts[-1] == "SOBRECARGA" else parts[-1]
		parts.remove_at(parts.size() - 1)
		rest = " · ".join(parts)
	elif eyebrow == "SUPERCRUCERO":
		hint = "Shift: sobrecarga"
	if eyebrow == "SUPERCRUCERO" and parts.size() == 2 and parts[1].ends_with(" s"):
		rest = "%s · llegada en %s" % [parts[0], parts[1]]
	cruise_eyebrow.text = eyebrow
	cruise_eyebrow.visible = eyebrow != ""
	cruise_label.text = rest
	cruise_hint.text = hint
	cruise_hint.visible = hint != ""
	cruise_plate.reset_size()


func show_prompt(text: String) -> void:
	_prompt = text


func show_warning(text: String, seconds := 2.0) -> void:
	warning_label.text = text
	warning_plate.visible = text != ""
	warning_plate.reset_size()
	_warning_time = seconds
