extends "res://scripts/ui/modal_panel.gd"
## Ventana de texto (cartas, mensajes de la historia). Se cierra con F o Esc.


func show_text(title: String, text: String) -> void:
	title_label.text = title
	panel.custom_minimum_size = Vector2(760, 0)
	var l := make_label(text, Color(0.95, 0.92, 0.85), 19)
	l.custom_minimum_size.x = 720
	body.add_child(l)
	body.add_child(make_label("Pulsa F o Esc para cerrar", Color(1, 1, 1, 0.5), 14))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interactuar") or event.is_action_pressed("cerrar"):
		get_viewport().set_input_as_handled()
		close()
