class_name ShipData
extends Resource
## Ficha de una nave: sus huecos y su equipo de serie.
## Claves de hueco: "core_planta", "core_motores", "core_salto", "tool_0"…, "int_0"…

@export var id := ""
@export var display_name := ""
@export_multiline var description := ""
@export var price := 0
@export var hull := 100
@export var speed_mult := 1.0
@export var turn_mult := 1.0
## Tamaño de los tres huecos básicos (planta, motores y motor de salto).
@export var core_size := 1
@export var tool_sizes: Array[int] = []
@export var internal_sizes: Array[int] = []
## Clave de hueco -> id de módulo.
@export var default_modules: Dictionary = {}
