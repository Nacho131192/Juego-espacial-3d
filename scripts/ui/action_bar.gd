class_name ActionBar
extends HBoxContainer
## Barra de acciones abajo en el centro. Solo muestra: quien la usa decide
## qué casillas hay y cuál está elegida. No captura ratón ni foco.
## Cada casilla: número arriba a la izquierda, cantidad arriba a la derecha (si > 0),
## icono y nombre; la elegida lleva borde naranja.

## Iconos de las casillas (nombres de res://ui/icons/), en orden.
var icons: Array[String] = []
var counts: Array[int] = []
var colors: Array[Color] = []
var _shown := ""


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_bottom = -22.0
	offset_top = -22.0
	add_theme_constant_override("separation", 8)


## Iconos, cantidades y colores de los iconos de cada casilla (los colores son opcionales).
func set_icons(new_icons: Array[String], new_counts: Array[int], new_colors: Array[Color] = []) -> void:
	icons = new_icons
	counts = new_counts
	colors = new_colors


func show_slots(labels: Array, selected: int) -> void:
	var key := "%d|%s|%s|%s" % [selected, "|".join(labels), ",".join(icons), str(counts)]
	if key == _shown:
		return
	_shown = key
	for c in get_children():
		remove_child(c)
		c.queue_free()
	for i in labels.size():
		add_child(_slot(i, str(labels[i]), i == selected))


func _slot(i: int, text: String, active: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := Color(UiStyle.PLATE, 0.94 if active else 0.85)
	var style := UiStyle.outlined(bg, UiStyle.ORANGE, 8, 2) if active else UiStyle.plate(bg, 8)
	style.set_content_margin_all(6)
	panel.add_theme_stylebox_override("panel", style)
	var wide := text.length() > 10
	panel.custom_minimum_size = Vector2(150 if wide else 120, 82)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(top)
	var num := UiStyle.label(str(i + 1), 12, UiStyle.ORANGE if active else UiStyle.LABEL)
	num.add_theme_font_override("font", UiStyle.font(700))
	num.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(num)
	var count := counts[i] if i < counts.size() else 0
	if count > 0:
		var c := UiStyle.label("×%d" % count, 12, UiStyle.PEACH)
		c.add_theme_font_override("font", UiStyle.font(700))
		top.add_child(c)
	if i < icons.size() and icons[i] != "":
		var color := colors[i] if i < colors.size() else UiStyle.TEXT
		var ic := UiStyle.icon_rect(icons[i], color, 30)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(ic)
	var label := UiStyle.label(text, 13, Color.WHITE if active else UiStyle.TEXT_2)
	label.add_theme_font_override("font", UiStyle.font(700 if active else 600))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.custom_minimum_size.x = 100
	box.add_child(label)
	return panel
