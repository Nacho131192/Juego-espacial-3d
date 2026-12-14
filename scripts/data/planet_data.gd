class_name PlanetData
extends Resource
## Ficha de un planeta dentro de un sistema.

@export var display_name := ""
## "rocoso", "gaseoso", "helado", "volcanico" u "oceanico".
@export var kind := "rocoso"
## Posición en el sistema, en metros (la estrella está en el origen).
@export var position := Vector3.ZERO
@export var radius := 500.0
@export var color_a := Color(0.6, 0.5, 0.4)
@export var color_b := Color(0.3, 0.25, 0.2)
