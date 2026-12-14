extends Area3D
## Zona donde la nave puede aterrizar (base) o atracar (estación).

signal player_inside(zone: Area3D, inside: bool)

## "base" o "station".
@export var destination := "base"
@export var label := "Tu base"
## Punto donde aparece la nave al salir de este destino.
@export var exit_point := Vector3.ZERO
## Id de la estación (ficha StationData); vacío en la base.
@export var station_id := ""


func _ready() -> void:
	add_to_group("dock_zones")
	add_to_group("destinations")
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(func(b): if b.is_in_group("player"): player_inside.emit(self, true))
	body_exited.connect(func(b): if b.is_in_group("player"): player_inside.emit(self, false))


func prompt() -> String:
	return "E: aterrizar en tu base" if destination == "base" else "E: atracar en %s" % label
