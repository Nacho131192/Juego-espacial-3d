extends Control
## Base de las ventanas: fondo oscurecido, placa biselada centrada con franja de
## peligro arriba, rótulo y título, cuerpo y pie con chips de teclas. Se cierra con Esc.

signal closed

var panel: PanelContainer
## Columna del contenido: el rótulo y el título van primero; cada ventana añade lo suyo.
var body: VBoxContainer
var eyebrow_label: Label
var title_label: Label
## Pie: texto a la izquierda y chips de teclas a la derecha (ver set_footer).
var footer: HBoxContainer


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(6 / 255.0, 8 / 255.0, 16 / 255.0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(900, 480)
	var style := UiStyle.plate(UiStyle.PLATE, 10)
	style.set_content_margin_all(0)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var frame := VBoxContainer.new()
	frame.add_theme_constant_override("separation", 0)
	panel.add_child(frame)
	frame.add_child(UiStyle.hazard_stripe(8, 10))
	var margin := MarginContainer.new()
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 22)
	frame.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(body)
	var header := VBoxContainer.new()
	header.add_theme_constant_override("separation", 0)
	body.add_child(header)
	eyebrow_label = UiStyle.eyebrow("")
	eyebrow_label.visible = false
	header.add_child(eyebrow_label)
	title_label = UiStyle.label("", 34, Color.WHITE, true)
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_child(title_label)
	footer = HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	column.add_child(footer)


func _ready() -> void:
	set_panel_size(panel.custom_minimum_size)


## Tamaño mínimo de la placa, sin pasar nunca del 92 % × 85 % de la pantalla.
func set_panel_size(wanted: Vector2) -> void:
	var screen := get_viewport_rect().size
	panel.custom_minimum_size = wanted.min(screen * Vector2(0.92, 0.85))


func set_eyebrow(text: String) -> void:
	eyebrow_label.text = text.to_upper()
	eyebrow_label.visible = text != ""


## Pie de la ventana. keys: pares [tecla, texto], p. ej. [["Esc", "cerrar"]].
func set_footer(text: String, keys: Array) -> void:
	for c in footer.get_children():
		footer.remove_child(c)
		c.queue_free()
	var l := UiStyle.label(text, 14, UiStyle.LABEL)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(l)
	for pair: Array in keys:
		footer.add_child(UiStyle.key_chip(str(pair[0])))
		footer.add_child(UiStyle.label(str(pair[1]), 14, UiStyle.LABEL))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cerrar") or event.is_action_pressed("inventario"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	closed.emit()
	queue_free()


static func make_label(text: String, color := UiStyle.TEXT, size := 18) -> Label:
	var l := UiStyle.label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## Fila de lista: placa con título y subtítulo opcional. Los controles de la derecha
## se añaden con row_box(fila).add_child().
static func make_row(title: String, subtitle := "", color := UiStyle.ROW, dimmed := false) -> PanelContainer:
	var p := PanelContainer.new()
	var s := UiStyle.plate(color, 8)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	p.add_theme_stylebox_override("panel", s)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	p.add_child(row)
	var texts := VBoxContainer.new()
	texts.add_theme_constant_override("separation", 0)
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(texts)
	var t := UiStyle.label(title, 16, Color("#8A94A8") if dimmed else Color.WHITE)
	t.add_theme_font_override("font", UiStyle.font(700))
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(t)
	if subtitle != "":
		var sub := UiStyle.label(subtitle, 13, UiStyle.TEXT_2)
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texts.add_child(sub)
	return p


## Nombre de un objeto sin la calidad («Calabaza de vacío»).
static func item_title(key: String) -> String:
	var it := GameState.content.item(Stack.id_of(key))
	return it.display_name if it != null else key


## Subtítulo de un objeto: calidad y frescura («buena · pasado: −20 %»).
static func item_subtitle(key: String, inv: Inventory = null) -> String:
	var parts: Array[String] = []
	var q: String = Stack.QUALITY_NAMES[Stack.quality_of(key)]
	if q != "":
		parts.append(q)
	if inv != null:
		var stale := GameState.freshness_text(key, inv)
		if stale != "":
			parts.append(stale)
	return " · ".join(parts)


## Caja horizontal de una fila hecha con make_row.
static func row_box(row: PanelContainer) -> HBoxContainer:
	return row.get_child(0) as HBoxContainer
