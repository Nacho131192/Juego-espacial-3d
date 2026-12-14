class_name BeltData
extends Resource
## Ficha de un cinturón de asteroides, un anillo o una zona rocosa.

@export var display_name := ""
## "cinturon", "anillo" o "zona_rocosa".
@export var kind := "cinturon"
@export var center := Vector3.ZERO
## Tamaño de la caja donde se reparten (en un anillo: x = radio exterior, y = grosor).
@export var size := Vector3(2000, 400, 2000)
@export var count := 60
## Mineral que dan todos los asteroides y mineral raro que dan algunos.
@export var common_id := "hierro"
@export var rare_id := "cristal"
## Probabilidad de que un asteroide tenga el mineral raro.
@export var rare_chance := 0.0
