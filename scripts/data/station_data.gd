class_name StationData
extends Resource
## Ficha de una estación.

@export var id := ""
@export var display_name := ""
## "comercial", "agricola", "industrial", "cientifica", "minera", "independiente" o "pirata".
@export var kind := "comercial"
## Quién la controla (se ve en el mapa antes de visitar el sistema).
@export var owner := ""
@export var position := Vector3.ZERO
@export var sells_cells := false
## Precio de una célula = precio base × este factor.
@export var cell_price_factor := 1.5
