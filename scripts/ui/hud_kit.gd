class_name HudKit
extends RefCounted
## Piezas fijas de la pantalla de juego en estilo C (base y espacio): placas de estado,
## aviso, chip de acción y chips de teclas. Todas ignoran el ratón.


## Placa fija semitransparente (90 %) en una esquina. Devuelve la placa; su contenido
## va en el VBoxContainer que es su único hijo.
static func plate(color := UiStyle.PLATE, alpha := 0.9) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := UiStyle.plate(Color(color, alpha), 8)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	p.add_theme_stylebox_override("panel", s)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(box)
	return p


static func content(plate_node: PanelContainer) -> VBoxContainer:
	return plate_node.get_child(0) as VBoxContainer


## Fila «Rótulo valor» para las placas de estado. Devuelve la etiqueta del valor.
static func stat(parent: Control, caption: String, value_color := UiStyle.TEXT) -> Label:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)
	row.add_child(UiStyle.label(caption, 15, UiStyle.LABEL))
	var v := UiStyle.label("", 15, value_color)
	v.add_theme_font_override("font", UiStyle.font(700))
	row.add_child(v)
	return v


## Capa propia para los avisos, por encima de las ventanas abiertas en el HUD.
static func notice_layer(parent: Node) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.name = "Avisos"
	layer.layer = 50
	parent.add_child(layer)
	return layer


## Placa de aviso centrada arriba (fondo cálido y raya naranja arriba).
static func warning_plate() -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := UiStyle.accent_plate(Color(UiStyle.WARM, 0.94), UiStyle.ORANGE, SIDE_TOP, 8)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", s)
	p.set_anchors_preset(Control.PRESET_CENTER_TOP)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.offset_top = 94
	var l := UiStyle.label("", 15)
	l.add_theme_font_override("font", UiStyle.font(600))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 260
	p.add_child(l)
	return p


## Chip de acción centrado («E» naranja + lo que hace). anchor_y: altura relativa en pantalla.
static func action_chip(anchor_y := 0.62) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := UiStyle.plate(Color(UiStyle.PLATE, 0.92), 8)
	s.content_margin_left = 12
	s.content_margin_right = 18
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	p.add_theme_stylebox_override("panel", s)
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.anchor_top = anchor_y
	p.anchor_bottom = anchor_y
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(row)
	var chip := UiStyle.key_chip("E", true)
	chip.name = "Key"
	row.add_child(chip)
	var l := UiStyle.label("", 16)
	l.name = "Text"
	l.add_theme_font_override("font", UiStyle.font(600))
	row.add_child(l)
	return p


## Pone el texto del chip de acción. Un texto que empieza por «E: » muestra la tecla aparte.
static func set_action(chip: PanelContainer, text: String) -> void:
	var row := chip.get_child(0)
	var key := row.get_node("Key") as Control
	var l := row.get_node("Text") as Label
	var has_key := text.begins_with("E: ")
	key.visible = has_key
	l.text = text.trim_prefix("E: ") if has_key else text
	chip.visible = text != ""
	chip.reset_size()


## Chips de teclas abajo a la izquierda, uno por línea: pares [tecla, texto].
## En columna para no pisar la barra de acciones en pantallas de 1280 px.
static func key_row(keys: Array) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 6)
	col.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	col.grow_vertical = Control.GROW_DIRECTION_BEGIN
	col.offset_left = 28
	col.offset_bottom = -26
	col.offset_top = -26
	for pair: Array in keys:
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 8)
		col.add_child(row)
		var chip := UiStyle.key_chip(str(pair[0]))
		var s := chip.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
		s.bg_color = Color(UiStyle.PLATE, 0.9)
		chip.add_theme_stylebox_override("panel", s)
		chip.custom_minimum_size.x = 44
		row.add_child(chip)
		var l := UiStyle.label(str(pair[1]), 14)
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
		row.add_child(l)
	return col
