extends "res://scripts/ui/modal_panel.gd"
## Ventana de texto (cartas, mensajes de la historia): una hoja de papel dentro del marco.
## El texto largo se desplaza con la rueda del ratón; se cierra con el botón, E, Esc o Enter.

const PAPER := Color("#F4ECDC")
const INK := Color("#3B2A1C")
const SIGNATURE := Color("#7A4A2A")

var close_button: Button
## La hoja de papel (girada un poco).
var paper: PanelContainer


## eyebrow: rótulo pequeño encima del título («Una carta para ti»).
func show_text(title: String, text: String, eyebrow := "") -> void:
	set_eyebrow(eyebrow)
	title_label.text = title
	var screen := get_viewport_rect().size
	var width := minf(980.0, screen.x * 0.9)
	set_panel_size(Vector2(width, 0))
	var paper_width := minf(760.0, width - 60.0)

	var holder := CenterContainer.new()
	body.add_child(holder)
	paper = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER
	style.border_color = Color("#D8C8A8")
	style.set_border_width_all(1)
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_offset = Vector2(8, 10)
	style.content_margin_left = 40
	style.content_margin_right = 40
	style.content_margin_top = 28
	style.content_margin_bottom = 28
	paper.add_theme_stylebox_override("panel", style)
	paper.custom_minimum_size.x = paper_width
	paper.rotation_degrees = -0.6
	holder.add_child(paper)
	paper.resized.connect(func() -> void: paper.pivot_offset = paper.size / 2.0)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(paper_width - 80.0, screen.y * 0.5)
	paper.add_child(scroll)
	var sheet := VBoxContainer.new()
	sheet.add_theme_constant_override("separation", 12)
	sheet.custom_minimum_size.x = paper_width - 100.0
	scroll.add_child(sheet)
	for para in text.split("\n\n", false):
		sheet.add_child(_paragraph(para.strip_edges()))

	close_button = UiStyle.button("Continuar", "primary")
	close_button.custom_minimum_size = Vector2(200, 44)
	close_button.add_theme_font_size_override("font_size", 17)
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_button.pressed.connect(close)
	body.add_child(close_button)
	set_footer("", [["E · Esc", "continuar"]])
	close_button.grab_focus.call_deferred()


## Saludo («Hola, Ana:») y firma («— Tu tío») van en letra de título; el resto es texto.
func _paragraph(para: String) -> Label:
	var l: Label
	if para.begins_with("—"):
		l = UiStyle.label(para, 19, SIGNATURE, true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	elif para.ends_with(":") and para.length() < 40:
		l = UiStyle.label(para, 22, INK, true)
	else:
		l = UiStyle.label(para, 16, INK)
		l.add_theme_constant_override("line_spacing", 6)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interactuar") or event.is_action_pressed("cerrar"):
		get_viewport().set_input_as_handled()
		close()
