class_name RecipeData
extends Resource
## Receta de la fábrica: ingredientes -> producto en X minutos de juego.

@export var id := ""
@export var display_name := ""
## id de objeto -> cantidad
@export var inputs: Dictionary = {}
@export var output_id := ""
@export var output_qty := 1
@export var minutes := 60
