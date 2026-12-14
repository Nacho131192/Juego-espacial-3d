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

## Escena de vuelo (space_flight.gd) que hace el salto.
var flight: Node
var selected := ""

var _canvas: Control
var _info: Label
var _warning: Label
var _jump_button: Button
var _tow_button: Button


func _ready() -> void:
	super()
	panel.custom_minimum_size = Vector2(1100, 600).min(get_viewport_rect().size * Vector2(0.92, 0.85))
	title_label.text = "Mapa galáctico · alcance %.1f al · %d células" % [GameState.current_range(), GameState.cells()]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(row)
	_canvas = Control.new()
	_canvas.custom_minimum_size = Vector2(560, 470)
	_canvas.clip_contents = true
	_canvas.draw.connect(_draw_map)
	_canvas.gui_input.connect(_on_map_input)
	row.add_child(_canvas)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 10)
	row.add_child(side)
	_info = make_label("", Color(0.85, 0.92, 1.0), 16)
	_info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(_info)
	_warning = make_label("", Color(1, 0.35, 0.3), 16)
	side.add_child(_warning)
	_jump_button = Button.new()
	_jump_button.pressed.connect(_on_jump)
	side.add_child(_jump_button)
	_tow_button = Button.new()
	_tow_button.pressed.connect(_on_tow)
	side.add_child(_tow_button)
	body.add_child(make_label("Clic en un sistema para verlo · Esc o M: cerrar", Color(1, 1, 1, 0.5), 15))
	select(GameState.system_id)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mapa_galactico"):
		get_viewport().set_input_as_handled()
		close()
		return
	super(event)


func select(id: String) -> void:
	selected = id
	_info.text = system_info(id)
	_warning.text = jump_warning(id) if id != GameState.system_id else ""
	_jump_button.text = jump_label(id)
	_jump_button.disabled = not GameState.can_jump(id)
	var tow_cost := tow_cost_preview()
	_tow_button.visible = tow_cost >= 0
	_tow_button.text = "Pedir remolque (%d cr)" % tow_cost
	_canvas.queue_redraw()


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
	_canvas.draw_rect(Rect2(Vector2.ZERO, _canvas.size), Color(0.02, 0.03, 0.06, 0.9))
	var here: SystemData = GameState.current_system()
	var origin := _to_screen(here.map_position)
	_canvas.draw_arc(origin, GameState.current_range() * float(_fit()[0]), 0, TAU, 96, Color(0.4, 0.8, 1.0, 0.35), 2.0)
	var font := ThemeDB.fallback_font
	for s: SystemData in GameState.content.systems.values():
		if s.id != here.id and GameState.can_jump(s.id):
			_canvas.draw_line(origin, _to_screen(s.map_position), Color(0.4, 0.9, 1.0, 0.35), 1.5)
	for s: SystemData in GameState.content.systems.values():
		var p := _to_screen(s.map_position)
		var visited := s.id in GameState.visited
		var r := 7.0 if s.id == here.id else 5.0
		_canvas.draw_circle(p, r + 6.0, Color(s.star_color, 0.15))
		_canvas.draw_circle(p, r, s.star_color if visited else s.star_color.darkened(0.45))
		if s.id == selected:
			_canvas.draw_arc(p, r + 9.0, 0, TAU, 32, Color(1, 0.85, 0.4), 2.0)
		if s.id == here.id:
			_canvas.draw_arc(p, r + 4.0, 0, TAU, 32, Color(0.4, 1, 1), 2.0)
		_canvas.draw_string(font, p + Vector2(10, -8), s.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14,
			Color(1, 1, 1, 0.9 if visited else 0.55))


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


func _on_tow() -> void:
	if flight and flight.start_tow():
		close()
