class_name SystemData
extends Resource
## Ficha de un sistema estelar. Su identidad se escribe a mano;
## la semilla de la partida solo cambia los detalles.

@export var id := ""
@export var display_name := ""
## "nucleo" o "frontera".
@export var zone := "nucleo"
## Posición en el mapa galáctico, en años luz.
@export var map_position := Vector2.ZERO
## "enana_naranja", "enana_roja", "amarilla", "gigante_amarilla", "blanca", "azul", "enana_blanca" o "gigante_roja".
@export var star_type := "amarilla"
@export var star_color := Color(1, 0.9, 0.7)
## 0 nada, 1 bajo, 2 medio, 3 alto.
@export var danger := 0
@export var pirate_count := 0
@export var danger_center := Vector3.ZERO
@export var planets: Array[PlanetData] = []
@export var belts: Array[BeltData] = []
@export var stations: Array[StationData] = []
## Lo que solo existe aquí.
@export var unique := ""
## Texto corto de ambiente para el mapa.
@export var blurb := ""
@export var sky_fondo := Color(0.004, 0.006, 0.016)
@export var sky_neb1 := Color(0.03, 0.26, 0.36)
@export var sky_neb2 := Color(0.55, 0.16, 0.06)
## Escena propia (solo Brasa); vacío = escena genérica de sistema.
@export var scene_override := ""
