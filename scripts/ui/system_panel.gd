extends "res://scripts/ui/modal_panel.gd"
## Panel del sistema (tecla N): qué hay aquí y a dónde ir en supercrucero.
## El juego sigue corriendo mientras está abierto.

const GalaxyMap := preload("res://scripts/ui/galaxy_map.gd")
const DANGER_TEXT := ["Sin piratas", "Peligro bajo", "Peligro medio", "Peligro alto"]
const KIND_TEXT := {
	"comercial": "comercial", "agricola": "agrícola", "industrial": "industrial",
	"cientifica": "científica", "minera": "minera", "independiente": "independiente", "pirata": "pirata",
}

## Escena de vuelo (space_flight.gd) que recibe el destino elegido.
var flight: Node

var _list: VBoxContainer
var _summary: GridContainer
var _count := 0
var _icons: Array[String] = []


func _ready() -> void:
	super()
	set_panel_size(Vector2(1300, 720))
	var data: SystemData = GameState.current_system()
	set_eyebrow("Panel del sistema")
	title_label.text = data.display_name
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 20)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(cols)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.8
	left.add_theme_constant_override("separation", 8)
	cols.add_child(left)
	left.add_child(UiStyle.eyebrow("Destinos · elige uno y pulsa J"))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 220)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_list)
	_fill_destinations()
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	cols.add_child(right)
	var sum_plate := UiStyle.panel(UiStyle.ROW, 8)
	right.add_child(sum_plate)
	var sbox := VBoxContainer.new()
	sbox.add_theme_constant_override("separation", 8)
	sum_plate.add_child(sbox)
	sbox.add_child(UiStyle.eyebrow("Resumen"))
	_summary = GridContainer.new()
	_summary.columns = 2
	_summary.add_theme_constant_override("h_separation", 12)
	_summary.add_theme_constant_override("v_separation", 8)
	sbox.add_child(_summary)
	_fill_summary(data)
	var blurb := PanelContainer.new()
	var bs := UiStyle.accent_plate(UiStyle.WARM, UiStyle.ORANGE, SIDE_TOP, 8)
	bs.content_margin_left = 18
	bs.content_margin_right = 18
	blurb.add_theme_stylebox_override("panel", bs)
	var bl := make_label(summary_text(), UiStyle.TEXT, 15)
	bl.add_theme_constant_override("line_spacing", 4)
	blurb.add_child(bl)
	right.add_child(blurb)
	set_footer("La nave sigue su rumbo con el panel abierto.", [["J", "supercrucero"], ["Esc · N", "cerrar"]])


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("panel_sistema"):
		get_viewport().set_input_as_handled()
		close()
		return
	super(event)


## Resumen del sistema: ambiente, estaciones, cinturones y peligro.
func summary_text() -> String:
	var data: SystemData = GameState.current_system()
	var lines: Array[String] = [data.blurb]
	for st: StationData in data.stations:
		var cells := " · vende células (%d cr)" % GameState.cell_price(st) if st.sells_cells else ""
		lines.append("Estación %s: %s, de %s%s" % [st.display_name, KIND_TEXT.get(st.kind, st.kind), st.owner, cells])
	if data.stations.is_empty():
		lines.append("No hay estaciones.")
	for b: BeltData in data.belts:
		lines.append("%s: %s" % [b.display_name, minerals_text(b)])
	lines.append(DANGER_TEXT[clampi(data.danger, 0, 3)])
	if GameState.galaxy.can_recharge(data.id):
		lines.append("Puedes recargar células gratis junto a la estrella.")
	return "\n".join(lines)


func _fill_summary(data: SystemData) -> void:
	var star: String = GalaxyMap.STAR_TEXT.get(data.star_type, data.star_type)
	var recharge := GameState.galaxy.can_recharge(data.id)
	var danger := clampi(data.danger, 0, 3)
	var rows := [
		["Estrella", star.left(1).to_upper() + star.substr(1), UiStyle.TEXT],
		["Recarga gratis", "Sí" if recharge else "No", UiStyle.GREEN if recharge else UiStyle.TEXT],
		["Peligro", String(DANGER_TEXT[danger]).trim_prefix("Peligro ").capitalize(), Color("#FFB07C") if danger >= 2 else UiStyle.TEXT],
		["Estaciones", str(data.stations.size()), UiStyle.TEXT],
		["Vende células", "Sí" if GameState.galaxy.sells_cells(data.id) else "No", UiStyle.TEXT],
	]
	for r: Array in rows:
		var k := UiStyle.label(r[0], 15, UiStyle.TEXT_2)
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_summary.add_child(k)
		var v := UiStyle.label(r[1], 15, r[2])
		v.add_theme_font_override("font", UiStyle.font(700))
		_summary.add_child(v)


static func minerals_text(b: BeltData) -> String:
	return " y ".join(GalaxyMap.belt_minerals(b))


func destination_count() -> int:
	return _count


## Icono de cada destino, en el orden de la lista.
func destination_icons() -> Array[String]:
	return _icons


## Fija el destino del supercrucero y cierra el panel.
func choose(dest: Node3D) -> void:
	if flight:
		flight.select_target(dest)
	close()


## Tipo de destino para el icono: estación, planeta, cinturón o estrella.
static func kind_of(d: Node) -> String:
	var k = d.get("kind")
	if k is String and k != "":
		return k
	return "estacion"


func _detail_of(d: Node) -> String:
	var detail = d.get("detail")
	if detail is String and detail != "":
		return detail
	var sid = d.get("station_id")
	if sid is String and sid != "":
		var st := GameState.content.station(sid)
		if st:
			var kind: String = KIND_TEXT.get(st.kind, st.kind)
			return "Estación %s · de %s%s" % [kind, st.owner, " · vende células" if st.sells_cells else ""]
	if str(d.get("destination")) == "base":
		return "Tu base: aterriza para cultivar y fabricar"
	return ""


func _fill_destinations() -> void:
	var ship: Vector3 = flight.player.global_position if flight else Vector3.ZERO
	var current: Node = flight.sc_target if flight and "sc_target" in flight else null
	var dests := get_tree().get_nodes_in_group("destinations").filter(func(d): return is_instance_valid(d))
	dests.sort_custom(func(a, b): return a.global_position.distance_to(ship) < b.global_position.distance_to(ship))
	_count = dests.size()
	_icons.clear()
	for d: Node3D in dests:
		var fixed := d == current
		var kind := kind_of(d)
		_icons.append(kind)
		var row := PanelContainer.new()
		var st := UiStyle.accent_plate(UiStyle.ROW_HI, UiStyle.ORANGE, SIDE_LEFT, 8) if fixed else UiStyle.plate(UiStyle.ROW, 8)
		st.border_width_left = 4 if fixed else 0
		st.content_margin_left = 16
		st.content_margin_right = 16
		st.content_margin_top = 10
		st.content_margin_bottom = 10
		row.add_theme_stylebox_override("panel", st)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		row.add_child(h)
		h.add_child(UiStyle.icon_rect(kind, UiStyle.BLUE if kind == "estacion" else UiStyle.LABEL, 30))
		var texts := VBoxContainer.new()
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		texts.add_theme_constant_override("separation", 0)
		h.add_child(texts)
		var n := UiStyle.label(str(d.get("label")), 17)
		n.add_theme_font_override("font", UiStyle.font(700))
		texts.add_child(n)
		var detail := _detail_of(d)
		if detail != "":
			var dl := UiStyle.label(detail, 14, UiStyle.TEXT_2)
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			texts.add_child(dl)
		var dist := UiStyle.label(_distance_text(d.global_position.distance_to(ship)), 17, UiStyle.TEXT, true)
		dist.custom_minimum_size.x = 90
		dist.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		h.add_child(dist)
		var b := UiStyle.button("Destino fijado" if fixed else "Fijar destino", "accent" if fixed else "secondary")
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(choose.bind(d))
		h.add_child(b)
		_list.add_child(row)


static func _distance_text(m: float) -> String:
	return ("%.1f km" % (m / 1000.0)).replace(".", ",") if m >= 1000.0 else "%d m" % int(m)
