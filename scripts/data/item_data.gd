class_name ItemData
extends Resource
## Ficha de un objeto del juego.

@export var id := ""
@export var display_name := ""
@export var base_price := 0
## "semilla", "cultivo", "mineral" o "producto".
@export var category := ""
## Grupo de mercancía: "comida", "minerales", "piezas", "lujo", "energia", "exclusiva" u "otros".
@export var group := ""
## Días que aguanta fresco desde la cosecha (0 = no caduca).
@export var fresh_days := 0
## Sistema de origen si es una mercancía exclusiva: vale más cuanto más lejos se vende.
@export var exclusive_origin := ""
## Color del mineral (fragmentos y vetas del asteroide).
@export var color := Color(0.55, 0.5, 0.45)
