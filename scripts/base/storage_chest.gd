extends "res://scripts/base/interactable.gd"
## Almacén de la base.


func _ready() -> void:
	add_to_group("storage_chest")
	prompt = "F: abrir el almacén"


func interact(_character) -> void:
	base().open_storage()
