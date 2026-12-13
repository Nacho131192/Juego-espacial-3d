extends "res://scripts/base/interactable.gd"
## Tu nave aterrizada: despegar al espacio.

const PlayerScene := preload("res://scenes/player.tscn")


func _ready() -> void:
	add_to_group("landed_ship")
	prompt = "E: entrar en la nave y despegar   ·   TAB: bodega de la nave"
	# Reutiliza el modelo de la nave del jugador.
	var p := PlayerScene.instantiate()
	var model := p.get_node("Model")
	p.remove_child(model)
	_clear_owner(model)
	add_child(model)
	p.free()


func interact(_character) -> void:
	base().take_off()


func _clear_owner(node: Node) -> void:
	node.owner = null
	for c in node.get_children():
		_clear_owner(c)
