class_name UpgradeData
extends Resource
## Mejora de nave que se compra en la estación.

@export var id := ""
@export var display_name := ""
@export_multiline var description := ""
@export var price := 0
## "hold_capacity", "mining_power", "max_hull" o "jump_range" (suma años luz al alcance).
@export var stat := ""
@export var value := 0.0
## Objetos que hay que entregar además del precio (objeto -> cantidad).
@export var requires: Dictionary = {}
## Tipos de estación que la venden (vacío = todas).
@export var sold_at_kinds: Array[String] = []
