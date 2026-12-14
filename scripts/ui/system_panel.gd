extends "res://scripts/ui/modal_panel.gd"
## Panel del sistema (tecla N): qué hay aquí y a dónde ir en supercrucero.
## El juego sigue corriendo mientras está abierto.

const DANGER_TEXT := ["Sin piratas", "Peligro bajo", "Peligro medio", "Peligro alto"]
const KIND_TEXT := {
	"comercial": "comercial", "agricola": "agrícola", "industrial": "industrial",
	"cientifica": "científica", "minera": "minera", "independiente": "independiente", "pirata": "pirata",
}

## Escena de vuelo (space_flight.gd) que recibe el destino elegido.
var flight: Node

var _summary: Label
var _list: VBoxContainer
var _count := 0


func _ready() -> void:
	super()
	var data: SystemData = GameState.current_system()
	title_label.text = "Sistema %s" % data.display_name
	_summary = make_label(summary_text(), Color(0.85, 0.92, 1.0), 17)
	body.add_child(_summary)
	body.add_child(make_label("Destinos (elige uno y pulsa J para el supercrucero):", Color(0.6, 1, 1), 18))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 220)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_fill_destinations()
	body.add_child(make_label("Esc o N: cerrar", Color(1, 1, 1, 0.5), 15))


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


static func minerals_text(b: BeltData) -> String:
	if b.crystal_chance >= 1.0:
		return "cristal"
	if b.crystal_chance > 0.0:
		return "hierro y cristal"
	return "hierro"


func destination_count() -> int:
	return _count


## Fija el destino del supercrucero y cierra el panel.
func choose(dest: Node3D) -> void:
	if flight:
		flight.select_target(dest)
	close()


func _fill_destinations() -> void:
	var ship: Vector3 = flight.player.global_position if flight else Vector3.ZERO
	var dests := get_tree().get_nodes_in_group("destinations").filter(func(d): return is_instance_valid(d))
	dests.sort_custom(func(a, b): return a.global_position.distance_to(ship) < b.global_position.distance_to(ship))
	_count = dests.size()
	for d: Node3D in dests:
		var row := HBoxContainer.new()
		var name_label := make_label("%s · %s" % [str(d.get("label")), _distance_text(d.global_position.distance_to(ship))])
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		var b := Button.new()
		b.text = "Fijar destino"
		b.pressed.connect(choose.bind(d))
		row.add_child(b)
		_list.add_child(row)


static func _distance_text(m: float) -> String:
	return "%.1f km" % (m / 1000.0) if m >= 1000.0 else "%d m" % int(m)
