extends "res://scripts/ui/modal_panel.gd"
## Mapa galáctico (tecla M): los sistemas vistos desde arriba, tu alcance,
## la información de cada uno, el salto y el remolque.
## El juego sigue corriendo mientras está abierto.

const KIND_TEXT := {
	"rocoso": "rocoso", "gaseoso": "gaseoso", "helado": "helado", "volcanico": "volcánico", "oceanico": "oceánico",
}
const STAR_TEXT := {
	"enana_naranja": "enana naranja", "enana_roja": "enana roja", "amarilla": "amarilla",
	"gigante_amarilla": "gigante amarilla", "blanca": "blanca", "azul": "azul",
	"enana_blanca": "enana blanca", "gigante_roja": "gigante roja",
}
const DANGER_TEXT := ["sin piratas", "peligro bajo", "peligro medio", "peligro alto"]

const MAP_BG := Color("#0B0F1A")
const GRID := Color("#1C2436")
const GRID_STEP := 60.0
const DIM_TEXT := Color("#7F8AA0")

## Escena de vuelo (space_flight.gd) que hace el salto.
var flight: Node
var selected := ""
## Placa roja con el aviso (quedarse sin células, ruta).
var warning_plate: PanelContainer

var _canvas: Control
var _info_title: Label
var _info: Label
var _cost: GridContainer
var _warning: Label
var _jump_button: Button
var _tow_button: Button
var _range_chip: PanelContainer


func _ready() -> void:
	super()
	set_panel_size(Vector2(1360, 760))
	set_eyebrow("Estás en %s" % GameState.current_system().display_name)
	title_label.text = "Mapa galáctico"
	var head := title_label.get_parent()
	var chips := HBoxContainer.new()
	chips.add_theme_constant_override("separation", 10)
	head.add_child(chips)
	_range_chip = UiStyle.info_chip("Alcance", "%s al" % _num(GameState.current_range()))
	chips.add_child(_range_chip)
	chips.add_child(UiStyle.info_chip("Células", str(GameState.cells())))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(row)
	_canvas = Control.new()
	_canvas.custom_minimum_size = Vector2(minf(780.0, panel.custom_minimum_size.x * 0.56), 420)
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.clip_contents = true
	_canvas.draw.connect(_draw_map)
	_canvas.gui_input.connect(_on_map_input)
	row.add_child(_canvas)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.custom_minimum_size.x = 0
	side.add_theme_constant_override("separation", 10)
	row.add_child(side)

	var info_plate := UiStyle.panel(UiStyle.ROW, 8)
	side.add_child(info_plate)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_plate.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_plate.add_child(scroll)
	var ibox := VBoxContainer.new()
	ibox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ibox.add_theme_constant_override("separation", 8)
	scroll.add_child(ibox)
	_info_title = UiStyle.eyebrow("")
	_info_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ibox.add_child(_info_title)
	_info = make_label("", Color("#D5DBE6"), 15)
	_info.add_theme_constant_override("line_spacing", 4)
	ibox.add_child(_info)

	var cost_plate := UiStyle.panel(UiStyle.ROW, 8)
	side.add_child(cost_plate)
	_cost = GridContainer.new()
	_cost.columns = 2
	_cost.add_theme_constant_override("h_separation", 12)
	_cost.add_theme_constant_override("v_separation", 6)
	cost_plate.add_child(_cost)

	warning_plate = PanelContainer.new()
	var ws := UiStyle.plate(Color("#3A1E1E"), 8)
	ws.content_margin_left = 16
	ws.content_margin_right = 16
	warning_plate.add_theme_stylebox_override("panel", ws)
	side.add_child(warning_plate)
	_warning = make_label("", Color("#FFB0A4"), 15)
	_warning.add_theme_font_override("font", UiStyle.font(600))
	warning_plate.add_child(_warning)

	# Uno encima del otro: así un texto largo no ensancha la ventana.
	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	side.add_child(buttons)
	_jump_button = UiStyle.button("", "primary")
	_jump_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_jump_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_jump_button.add_theme_font_size_override("font_size", 16)
	_jump_button.pressed.connect(_on_jump)
	buttons.add_child(_jump_button)
	_tow_button = UiStyle.button("", "secondary")
	_tow_button.add_theme_font_size_override("font_size", 16)
	_tow_button.pressed.connect(_on_tow)
	buttons.add_child(_tow_button)
	set_footer("Círculo azul: tu alcance · naranja: sistema elegido y ruta",
		[["Clic", "ver sistema"], ["Esc · M", "cerrar"]])
	select(GameState.system_id)


## Texto del chip de alcance (para las pruebas).
func range_chip_text() -> String:
	var out := ""
	for l in _range_chip.find_children("*", "Label", true, false):
		out += (l as Label).text + " "
	return out.strip_edges()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mapa_galactico"):
		get_viewport().set_input_as_handled()
		close()
		return
	super(event)


func select(id: String) -> void:
	selected = id
	var text := system_info(id)
	var first := text.get_slice("\n", 0)
	_info_title.text = first.to_upper()
	_info.text = text.substr(first.length()).strip_edges()
	var warn := jump_warning(id) if id != GameState.system_id else ""
	var hint := route_hint(id)
	if hint != "":
		warn = hint if warn == "" else warn + "\n" + hint
	_warning.text = warn
	warning_plate.visible = warn != ""
	_fill_cost(id)
	_jump_button.text = jump_label(id)
	_jump_button.disabled = not GameState.can_jump(id)
	var tow_cost := tow_cost_preview()
	_tow_button.visible = tow_cost >= 0
	_tow_button.text = "Remolque · %d cr" % tow_cost
	_canvas.queue_redraw()


func _fill_cost(id: String) -> void:
	for c in _cost.get_children():
		_cost.remove_child(c)
		c.queue_free()
	var rows: Array = []
	if id != GameState.system_id:
		var path := route_to(id)
		var hops := path.size() - 1
		var dist := "%s al" % _num(GameState.galaxy.distance(GameState.system_id, id))
		if hops > 1:
			dist += " (%d saltos)" % hops
		rows.append(["Distancia", dist, UiStyle.TEXT])
		var cost := GameState.galaxy.jump_cost(GameState.system_id, id)
		rows.append(["Coste", "%d %s · tienes %d" % [cost, "célula" if cost == 1 else "células", GameState.cells()],
			UiStyle.TEXT if GameState.cells() >= cost else UiStyle.RED])
	var recharge := GameState.galaxy.can_recharge(id)
	rows.append(["Recarga gratis allí", "Sí" if recharge else "No", UiStyle.GREEN if recharge else UiStyle.TEXT])
	rows.append(["Venden células", "Sí" if GameState.galaxy.sells_cells(id) else "No", UiStyle.TEXT])
	for r: Array in rows:
		var k := UiStyle.label(r[0], 15, UiStyle.TEXT_2)
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_cost.add_child(k)
		var v := UiStyle.label(r[1], 15, r[2])
		v.add_theme_font_override("font", UiStyle.font(700))
		_cost.add_child(v)


static func _num(v: float) -> String:
	return ("%.1f" % v).replace(".", ",")


## Ruta más corta en saltos con tu alcance actual (origen y destino incluidos); vacía si no hay.
static func route_to(id: String) -> Array[String]:
	var from := GameState.system_id
	var reach := GameState.current_range()
	var previous := {from: ""}
	var queue: Array[String] = [from]
	while not queue.is_empty():
		var cur: String = queue.pop_front()
		if cur == id:
			var path: Array[String] = []
			var step := cur
			while step != "":
				path.push_front(step)
				step = previous[step]
			return path
		for n in GameState.galaxy.neighbors(cur, reach):
			if not previous.has(n):
				previous[n] = cur
				queue.append(n)
	var none: Array[String] = []
	return none


## «Fuera de alcance en un salto: ve por Yunque.» si el sistema no se alcanza de un salto.
static func route_hint(id: String) -> String:
	if id == GameState.system_id or GameState.galaxy.distance(GameState.system_id, id) <= GameState.current_range():
		return ""
	var path := route_to(id)
	if path.size() < 3:
		return "Fuera de alcance: no hay ruta con tu alcance actual."
	return "Fuera de alcance en un salto: ve por %s." % GameState.content.system(path[1]).display_name


# ---------------------------------------------------------------- Textos

## Lo que sabes de un sistema: lo básico si no lo has visitado, todo si sí.
static func system_info(id: String) -> String:
	var s: SystemData = GameState.content.system(id)
	var visited := id in GameState.visited
	var lines: Array[String] = []
	lines.append("%s · estrella %s%s" % [s.display_name, STAR_TEXT.get(s.star_type, s.star_type),
		"" if visited else " · Sin visitar"])
	var kinds: Array[String] = []
	for p: PlanetData in s.planets:
		var k: String = KIND_TEXT.get(p.kind, p.kind)
		if not k in kinds:
			kinds.append(k)
	lines.append("%d %s: %s" % [s.planets.size(), "planeta" if s.planets.size() == 1 else "planetas", ", ".join(kinds)])
	var minerals: Array[String] = []
	for b: BeltData in s.belts:
		for m in belt_minerals(b):
			if not m in minerals:
				minerals.append(m)
	if s.belts.is_empty():
		lines.append("Sin cinturones de asteroides")
	else:
		lines.append("Cinturones · minerales posibles: %s" % ", ".join(minerals))
	if s.stations.is_empty():
		lines.append("Sin estaciones")
	else:
		var owners: Array[String] = []
		for st: StationData in s.stations:
			if not st.owner in owners:
				owners.append(st.owner)
		lines.append("%d %s de %s" % [s.stations.size(), "estación" if s.stations.size() == 1 else "estaciones", ", ".join(owners)])
	if visited:
		lines.append("")
		lines.append(s.blurb)
		for st: StationData in s.stations:
			lines.append("· %s%s" % [st.display_name, " · vende células (%d cr)" % GameState.cell_price(st) if st.sells_cells else ""])
		lines.append("Solo aquí: %s" % s.unique)
		lines.append(DANGER_TEXT[clampi(s.danger, 0, 3)].capitalize())
		if GameState.galaxy.can_recharge(id):
			lines.append("Recarga gratis junto a la estrella")
	var market_lines := known_market_lines(s)
	if not market_lines.is_empty():
		lines.append("")
		lines.append_array(market_lines)
	if id != GameState.system_id:
		lines.append("")
		lines.append("Distancia: %.1f al" % GameState.galaxy.distance(GameState.system_id, id))
	return "\n".join(lines)


## Lo que sabes del mercado de las estaciones del sistema (por visitarlas o por rumores).
static func known_market_lines(s: SystemData) -> Array[String]:
	var out: Array[String] = []
	for st: StationData in s.stations:
		if not GameState.known.has(st.id):
			continue
		var k: Dictionary = GameState.known[st.id]
		var parts: Array[String] = []
		if not st.needs.is_empty():
			parts.append("compra caro: " + ", ".join(st.needs.map(_group_name)))
		if not st.produces.is_empty():
			parts.append("vende barato: " + ", ".join(st.produces.map(_group_name)))
		if parts.is_empty():
			parts.append("precios normales")
		var line := "Mercado de %s · %s" % [st.display_name, "; ".join(parts)]
		if str(k.state) != "":
			line += ". " + str(k.state)
		out.append("%s (visto el día %d)" % [line, int(k.day)])
	return out


static func _group_name(g: String) -> String:
	return Market.GROUP_TEXT.get(g, g)


## Nombres de los minerales que puede dar un cinturón.
static func belt_minerals(b: BeltData) -> Array[String]:
	var out: Array[String] = []
	var ids: Array[String] = []
	if b.rare_chance < 1.0:
		ids.append(b.common_id)
	if b.rare_chance > 0.0:
		ids.append(b.rare_id)
	for id in ids:
		var it: ItemData = GameState.content.item(id)
		out.append(mineral_name(it.display_name if it else id))
	return out


## "Mineral de hierro" → "hierro": nombre corto en minúsculas.
static func mineral_name(display: String) -> String:
	return display.to_lower().trim_prefix("mineral de ")


## Aviso rojo si, tras saltar, te quedarías sin forma de conseguir células.
static func jump_warning(id: String) -> String:
	if id == GameState.system_id:
		return ""
	var after := GameState.cells() - GameState.galaxy.jump_cost(GameState.system_id, id)
	if GameState.galaxy.would_strand(id, maxi(after, 0), GameState.current_range()):
		return "¡Cuidado! Allí no venden células ni se puede recargar, y no te quedarán para salir. Necesitarías un remolque."
	return ""


static func jump_label(id: String) -> String:
	if id == GameState.system_id:
		return "Estás aquí"
	if GameState.galaxy.distance(GameState.system_id, id) > GameState.current_range():
		return "Fuera de alcance"
	var cost := GameState.galaxy.jump_cost(GameState.system_id, id)
	var text := "Saltar (%d %s)" % [cost, "célula" if cost == 1 else "células"]
	if GameState.cells() < cost:
		text += " · no tienes células suficientes"
	return text


## Coste que tendría un remolque ahora, o -1 si no se ofrece.
static func tow_cost_preview() -> int:
	var route: Array[String] = GameState.tow_route()
	return -1 if route.is_empty() else GameState.galaxy.tow_cost(route.size() - 1)


# ---------------------------------------------------------------- Dibujo

## Escala y centro para que quepan todos los sistemas en el cuadro.
func _fit() -> Array:
	var box := Rect2(GameState.current_system().map_position, Vector2.ZERO)
	for s: SystemData in GameState.content.systems.values():
		box = box.expand(s.map_position)
	var margin := Vector2(60, 40)
	var avail := _canvas.size - margin * 2.0
	var k := minf(avail.x / maxf(box.size.x, 1.0), avail.y / maxf(box.size.y, 1.0))
	return [k, _canvas.size * 0.5 - box.get_center() * k]


func _to_screen(p: Vector2) -> Vector2:
	var f := _fit()
	return f[1] + p * f[0]


func _draw_map() -> void:
	var size := _canvas.size
	_canvas.draw_rect(Rect2(Vector2.ZERO, size), MAP_BG)
	var x := 0.0
	while x <= size.x:
		_canvas.draw_line(Vector2(x, 0), Vector2(x, size.y), GRID, 1.0)
		x += GRID_STEP
	var y := 0.0
	while y <= size.y:
		_canvas.draw_line(Vector2(0, y), Vector2(size.x, y), GRID, 1.0)
		y += GRID_STEP
	var here: SystemData = GameState.current_system()
	var origin := _to_screen(here.map_position)
	# Alcance: círculo discontinuo azul con un relleno muy suave.
	var reach := GameState.current_range() * float(_fit()[0])
	_canvas.draw_circle(origin, reach, Color(UiStyle.BLUE, 0.06))
	var segments := 64
	for i in segments:
		if i % 2 == 1:
			continue
		var a0 := TAU * i / segments
		var a1 := TAU * (i + 1) / segments
		_canvas.draw_arc(origin, reach, a0, a1, 4, Color(UiStyle.BLUE, 0.6), 2.0, true)
	# Ruta al sistema elegido, en naranja.
	if selected != "" and selected != here.id:
		var path := route_to(selected)
		if path.size() < 2:
			path = [here.id, selected] as Array[String]
		for i in path.size() - 1:
			_canvas.draw_line(_to_screen(GameState.content.system(path[i]).map_position),
				_to_screen(GameState.content.system(path[i + 1]).map_position), UiStyle.ORANGE, 2.5, true)
	var font := UiStyle.font(600)
	var placed: Array[Rect2] = []
	var ids := GameState.content.systems.keys()
	ids.sort()
	for id: String in ids:
		var s: SystemData = GameState.content.systems[id]
		var p := _to_screen(s.map_position)
		var visited := s.id in GameState.visited or s.id == here.id
		_canvas.draw_circle(p, 16.0, Color(s.star_color, 0.14))
		_canvas.draw_circle(p, 7.0, Color(s.star_color, 1.0 if visited else 0.45))
		if s.id == here.id:
			_canvas.draw_arc(p, 12.0, 0, TAU, 32, UiStyle.BLUE, 2.5, true)
		if s.id == selected and s.id != here.id:
			_canvas.draw_arc(p, 15.0, 0, TAU, 32, UiStyle.ORANGE, 2.5, true)
		var label := s.display_name if visited else "%s · sin visitar" % s.display_name
		var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		# A la derecha del punto; si no cabe o pisa otra etiqueta, a la izquierda, arriba o abajo.
		var pos := p + Vector2(14, 5)
		for cand: Vector2 in [p + Vector2(14, 5), p + Vector2(-14 - w, 5), p + Vector2(-w / 2.0, -16),
				p + Vector2(-w / 2.0, 30)]:
			var r := Rect2(cand + Vector2(0, -14), Vector2(w, 18))
			var fits := r.position.x >= 4.0 and r.end.x <= size.x - 4.0
			var free := placed.all(func(o: Rect2) -> bool: return not o.intersects(r))
			if fits and free:
				pos = cand
				break
		placed.append(Rect2(pos + Vector2(0, -14), Vector2(w, 18)))
		_canvas.draw_string(font, pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14,
			UiStyle.TEXT if visited else DIM_TEXT)


func _on_map_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var best := ""
		var best_d := 24.0
		for s: SystemData in GameState.content.systems.values():
			var d := _to_screen(s.map_position).distance_to(event.position)
			if d < best_d:
				best_d = d
				best = s.id
		if best != "":
			select(best)


func _on_jump() -> void:
	if flight and flight.start_jump(selected):
		close()
	elif flight:
		_warning.text = flight.can_start_jump(selected)
		warning_plate.visible = _warning.text != ""


func _on_tow() -> void:
	if flight and flight.start_tow():
		close()
