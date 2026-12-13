extends "res://scripts/base/interactable.gd"
## Máquina de fábrica.

@onready var status_light: OmniLight3D = $StatusLight


func _ready() -> void:
	add_to_group("factory_machine")
	prompt = "E: usar la fábrica"


func _process(_delta: float) -> void:
	var f := GameState.factory
	if f.output_ready:
		status_light.light_color = Color(0.3, 1.0, 0.4)
	elif f.is_busy():
		status_light.light_color = Color(1.0, 0.7, 0.2)
	else:
		status_light.light_color = Color(0.4, 0.6, 1.0)


func get_prompt() -> String:
	var f := GameState.factory
	if f.output_ready:
		return "E: fábrica (¡producto listo!)"
	if f.is_busy():
		return "E: fábrica (trabajando: %d min)" % ceili(f.minutes_left)
	return prompt


func interact(_character) -> void:
	base().open_factory()
