extends "res://scripts/base/interactable.gd"
## Cama: duerme, pasa al día siguiente y guarda.


func _ready() -> void:
	add_to_group("bed")
	prompt = "F: dormir (guarda la partida)"


func interact(_character) -> void:
	base().sleep_in_bed()
