extends Control
## Base de las ventanas de la base: fondo oscuro, panel centrado y cierre con Esc.

signal closed

var panel: PanelContainer
var body: VBoxContainer
var title_label: Label


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(900, 480)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.11, 0.97)
	style.set_border_width_all(2)
	style.border_color = Color(0.4, 0.8, 1.0, 0.6)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	panel.add_child(body)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 26)
	title_label.add_theme_color_override("font_color", Color(0.6, 1, 1))
	body.add_child(title_label)


func _ready() -> void:
	# Que la ventana nunca sea más grande que la pantalla.
	var screen := get_viewport_rect().size
	panel.custom_minimum_size = panel.custom_minimum_size.min(screen * Vector2(0.92, 0.85))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cerrar") or event.is_action_pressed("inventario"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	closed.emit()
	queue_free()


static func make_label(text: String, color := Color.WHITE, size := 18) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
