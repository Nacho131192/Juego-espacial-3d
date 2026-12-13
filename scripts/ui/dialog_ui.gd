extends "res://scripts/ui/modal_panel.gd"
## Ventana de texto (cartas, mensajes de la historia).
## El texto largo se desplaza con la rueda del ratón; se cierra con el botón, E, Esc o Enter.

var close_button: Button


func show_text(title: String, text: String) -> void:
	title_label.text = title
	var screen := get_viewport_rect().size
	var width := minf(760.0, screen.x * 0.9)
	panel.custom_minimum_size = Vector2(width, 0)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(width - 40.0, screen.y * 0.55)
	body.add_child(scroll)
	var l := make_label(text, Color(0.95, 0.92, 0.85), 18)
	l.custom_minimum_size.x = width - 60.0
	scroll.add_child(l)

	close_button = Button.new()
	close_button.text = "Continuar"
	close_button.custom_minimum_size = Vector2(200, 40)
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_button.pressed.connect(close)
	body.add_child(close_button)
	close_button.grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interactuar") or event.is_action_pressed("cerrar"):
		get_viewport().set_input_as_handled()
		close()
