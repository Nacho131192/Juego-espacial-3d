extends "res://scripts/base/interactable.gd"
## Tu nave aterrizada: despegar al espacio.

## El nodo está a esta altura sobre la pista; el modelo se apoya en ella.
const MODEL_OFFSET := Vector3(0, -1.0, 0)
const MODEL_SCALE := 1.35


func _ready() -> void:
	add_to_group("landed_ship")
	prompt = "E: entrar en la nave y despegar   ·   TAB: bodega de la nave"
	var model := BaseModels.ship(true)
	model.position = MODEL_OFFSET
	model.scale = Vector3.ONE * MODEL_SCALE
	add_child(model)


func interact(_character) -> void:
	base().take_off()

