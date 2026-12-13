class_name ActionBar
extends HBoxContainer
## Barra de acciones abajo en el centro. Solo muestra: quien la usa decide
## qué casillas hay y cuál está elegida. No captura ratón ni foco.

var _shown := ""


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_bottom = -14.0
	offset_top = -14.0
	add_theme_constant_override("separation", 8)


func show_slots(labels: Array, selected: int) -> void:
	var key := "%d|%s" % [selected, "|".join(labels)]
	if key == _shown:
		return
	_shown = key
	for c in get_children():
		remove_child(c)
		c.queue_free()
	for i in labels.size():
		add_child(_slot("%d  %s" % [i + 1, labels[i]], i == selected))


func _slot(text: String, active: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.18, 0.08, 0.95) if active else Color(0.05, 0.06, 0.09, 0.75)
	style.set_border_width_all(2)
	style.border_color = Color(1, 0.85, 0.4) if active else Color(0.4, 0.6, 0.8, 0.5)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(1, 0.9, 0.6) if active else Color(0.8, 0.85, 0.95))
	panel.add_child(label)
	return panel
