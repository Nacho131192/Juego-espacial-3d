extends "res://scripts/base/interactable.gd"
## Consola de reparación de la base (Hito 1 de la historia).


func _ready() -> void:
	add_to_group("repair_console")


func get_prompt() -> String:
	if GameState.flags.get("base_repaired", false):
		return "Base reparada"
	var have := GameState.backpack.count("placa_metal") + GameState.storage.count("placa_metal")
	return "F: reparar la base (%d / %d placas de metal)" % [have, GameState.REPAIR_PLATES]


func interact(_character) -> void:
	base().try_repair()
