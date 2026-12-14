class_name CropData
extends Resource
## Ficha de un cultivo.

@export var id := ""
@export var seed_id := ""
@export var harvest_id := ""
@export var days_to_grow := 1
@export var regrows := false
@export var regrow_days := 0
## Unidades que da la cosecha si se regó todos los días (sin regar, la mitad).
@export var harvest_qty := 3
