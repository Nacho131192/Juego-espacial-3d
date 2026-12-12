extends Node3D
## Base de todo lo que se usa en la base con F o con una herramienta.

@export var prompt := ""


func _enter_tree() -> void:
	add_to_group("interactables")


func get_prompt() -> String:
	return prompt


## Tecla F.
func interact(_character) -> void:
	pass


## Clic izquierdo con una herramienta: "hoe", "water" o "seed".
func use_tool(_tool: String, _character) -> void:
	pass


func base() -> Node:
	return get_tree().get_first_node_in_group("base_scene")
