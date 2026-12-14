class_name UiStyle
extends Node
## Estilo C («placas de taller»): colores, placas biseladas, botones, rótulos,
## franja de peligro, iconos y fuentes. Ver docs/superpowers/specs/2026-12-14-guia-de-estilo.md.
## Funciona como autoload (UiTheme): al arrancar pone el tema común en la ventana.

const PLATE := Color("#1A2130")
const ROW := Color("#202839")
const ROW_HI := Color("#263149")
const CHIP := Color("#232C3E")
const SUNK := Color("#11161F")
const ORANGE := Color("#F26B1F")
const BLUE := Color("#59B3FF")
const PEACH := Color("#FFC59E")
const GREEN := Color("#7CE0A3")
const RED := Color("#FF9C8A")
const TEXT := Color("#E9ECF2")
const TEXT_2 := Color("#B9C3D6")
const LABEL := Color("#9AA6BD")
## Fondo de las placas «cálidas» de aviso (listo, notificaciones).
const WARM := Color("#2A2220")
const DISABLED_BG := Color("#2E3748")
const DISABLED_TEXT := Color("#6F7B92")
const SECONDARY_BG := Color("#2E3A52")
const DANGER_BG := Color("#6B2A22")
const DARK_TEXT := Color("#0B1424")

const FONT_TEXT := "res://ui/fonts/Inter.ttf"
const FONT_HEAD := "res://ui/fonts/SpaceGrotesk.ttf"

const _BUTTON_COLORS := {
	"primary": [BLUE, DARK_TEXT],
	"secondary": [SECONDARY_BG, TEXT],
	"accent": [ORANGE, Color("#1A0E06")],
	"danger": [DANGER_BG, Color("#FFD9D0")],
}

static var _fonts := {}


func _ready() -> void:
	var t := make_theme()
	get_tree().root.theme = t
	# Una CanvasLayer corta la herencia del tema de la raíz: el HUD, las ventanas,
	# la ayuda y los mensajes miran el tema por defecto, así que se mezcla también allí.
	var def := ThemeDB.get_default_theme()
	def.merge_with(t)
	def.default_font = t.default_font
	def.default_font_size = t.default_font_size


## Fuente con peso: Inter (texto) o Space Grotesk (títulos y cifras).
static func font(weight := 500, heading := false) -> FontVariation:
	var key := "%s%d" % ["h" if heading else "t", weight]
	if _fonts.has(key):
		return _fonts[key]
	var f := FontVariation.new()
	f.base_font = load(FONT_HEAD if heading else FONT_TEXT)
	var ts := TextServerManager.get_primary_interface()
	f.variation_opentype = {ts.name_to_tag("wght"): weight}
	_fonts[key] = f
	return f


## Placa opaca con cantos biselados (esquinas cortadas a 45°).
static func plate(color := PLATE, bevel := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(bevel)
	s.corner_detail = 1
	s.anti_aliasing = true
	s.set_content_margin_all(maxf(bevel, 8))
	return s


## Placa con una raya de color en un borde (izquierda, arriba…), como las de aviso.
static func accent_plate(color: Color, accent: Color, side := SIDE_LEFT, bevel := 8) -> StyleBoxFlat:
	var s := plate(color, bevel)
	s.border_color = accent
	match side:
		SIDE_LEFT: s.border_width_left = 3
		SIDE_TOP: s.border_width_top = 3
		SIDE_RIGHT: s.border_width_right = 3
		SIDE_BOTTOM: s.border_width_bottom = 3
	return s


## Placa con contorno de color (para lo seleccionado).
static func outlined(color: Color, outline: Color, bevel := 8, width := 2) -> StyleBoxFlat:
	var s := plate(color, bevel)
	s.border_color = outline
	s.set_border_width_all(width)
	return s


static func panel(color := PLATE, bevel := 10) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", plate(color, bevel))
	return p


static func label(text: String, size := 16, color := TEXT, heading := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_override("font", font(700 if heading else 500, heading))
	return l


## Rótulo pequeño en mayúsculas encima de los títulos.
static func eyebrow(text: String) -> Label:
	var l := label(text.to_upper(), 13, LABEL)
	var f := FontVariation.new()
	f.base_font = font(700)
	f.spacing_glyph = 2
	l.add_theme_font_override("font", f)
	return l


static func button(text: String, kind := "primary") -> Button:
	var b := Button.new()
	b.text = text
	style_button(b, kind)
	return b


static func style_button(b: Button, kind := "primary") -> void:
	var colors: Array = _BUTTON_COLORS.get(kind, _BUTTON_COLORS["primary"])
	var bg: Color = colors[0]
	var fg: Color = colors[1]
	var normal := plate(bg, 6)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	normal.content_margin_top = 7
	normal.content_margin_bottom = 7
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = bg.lightened(0.12)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg.darkened(0.15)
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = DISABLED_BG
	var focus := normal.duplicate() as StyleBoxFlat
	focus.draw_center = false
	focus.border_color = PEACH
	focus.set_border_width_all(2)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", focus)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color",
			"font_hover_pressed_color"]:
		b.add_theme_color_override(c, fg)
	b.add_theme_color_override("font_disabled_color", DISABLED_TEXT)
	b.add_theme_font_override("font", font(700))


## Franja de peligro naranja con rayas a 135°.
static func hazard_stripe(height := 8, bevel := 0) -> Control:
	var s := HazardStripe.new()
	s.bevel = bevel
	s.custom_minimum_size = Vector2(0, height)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s


## Chip con una tecla («Esc», «E»…).
static func key_chip(text: String, accent := false) -> PanelContainer:
	var p := PanelContainer.new()
	var s := plate(ORANGE if accent else CHIP, 4)
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	p.add_theme_stylebox_override("panel", s)
	var l := label(text, 14, Color("#1A0E06") if accent else TEXT, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


## Chip con rótulo y valor («Créditos 3.249»).
static func info_chip(caption: String, value: String, value_color := TEXT) -> PanelContainer:
	var p := PanelContainer.new()
	var s := plate(CHIP, 6)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	p.add_theme_stylebox_override("panel", s)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	p.add_child(row)
	row.add_child(label(caption, 14, LABEL))
	var v := label(value, 15, value_color, true)
	v.name = "Value"
	row.add_child(v)
	return p


## Cifra con punto de millares («3.249»).
static func thousands(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "." + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out


static func icon(name: String) -> Texture2D:
	var path := "res://ui/icons/%s.svg" % name
	if not ResourceLoader.exists(path):
		return null
	return load(path)


static func icon_rect(name: String, color := TEXT, size := 28) -> TextureRect:
	var t := TextureRect.new()
	t.texture = icon(name)
	t.modulate = color
	t.custom_minimum_size = Vector2(size, size)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Barra fina sobre fondo hundido.
static func bar(fraction: float, color := BLUE, height := 8) -> Control:
	var b := FillBar.new()
	b.fraction = fraction
	b.color = color
	b.custom_minimum_size = Vector2(0, height)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


static func make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = font(500)
	t.default_font_size = 16
	t.set_color("font_color", "Label", TEXT)
	t.set_stylebox("panel", "PanelContainer", plate())
	t.set_stylebox("panel", "Panel", plate())
	var probe := Button.new()
	style_button(probe, "primary")
	for s in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		t.set_stylebox(s, "Button", probe.get_theme_stylebox(s))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color",
			"font_hover_pressed_color", "font_disabled_color"]:
		t.set_color(c, "Button", probe.get_theme_color(c))
	probe.free()
	t.set_font("font", "Button", font(700))
	# Pestañas como segmentos: la activa en naranja.
	t.set_stylebox("panel", "TabContainer", plate(PLATE, 8))
	var tab := plate(CHIP, 6)
	tab.content_margin_left = 16
	tab.content_margin_right = 16
	tab.content_margin_top = 6
	tab.content_margin_bottom = 6
	var tab_sel := tab.duplicate() as StyleBoxFlat
	tab_sel.bg_color = ORANGE
	var tab_hover := tab.duplicate() as StyleBoxFlat
	tab_hover.bg_color = ROW_HI
	t.set_stylebox("tab_unselected", "TabContainer", tab)
	t.set_stylebox("tab_hovered", "TabContainer", tab_hover)
	t.set_stylebox("tab_selected", "TabContainer", tab_sel)
	t.set_stylebox("tab_disabled", "TabContainer", tab)
	t.set_color("font_selected_color", "TabContainer", Color("#1A0E06"))
	t.set_color("font_unselected_color", "TabContainer", TEXT_2)
	t.set_color("font_hovered_color", "TabContainer", TEXT)
	t.set_font("font", "TabContainer", font(700))
	t.set_constant("side_margin", "TabContainer", 0)
	var field := plate(SUNK, 6)
	field.content_margin_left = 12
	field.content_margin_right = 12
	field.border_color = SECONDARY_BG
	field.set_border_width_all(1)
	var field_focus := field.duplicate() as StyleBoxFlat
	field_focus.border_color = BLUE
	t.set_stylebox("normal", "LineEdit", field)
	t.set_stylebox("focus", "LineEdit", field_focus)
	t.set_color("font_color", "LineEdit", TEXT)
	t.set_color("caret_color", "LineEdit", ORANGE)
	var opt := plate(SECONDARY_BG, 6)
	opt.content_margin_left = 12
	opt.content_margin_right = 12
	t.set_stylebox("normal", "OptionButton", opt)
	t.set_stylebox("hover", "OptionButton", opt)
	t.set_stylebox("pressed", "OptionButton", opt)
	t.set_stylebox("focus", "OptionButton", field_focus)
	t.set_color("font_color", "OptionButton", TEXT)
	t.set_stylebox("panel", "PopupMenu", plate(PLATE, 6))
	var bg := plate(SUNK, 2)
	bg.set_content_margin_all(0)
	var fill := plate(BLUE, 2)
	fill.set_content_margin_all(0)
	t.set_stylebox("background", "ProgressBar", bg)
	t.set_stylebox("fill", "ProgressBar", fill)
	t.set_color("font_color", "ProgressBar", TEXT)
	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	var grab := plate(SECONDARY_BG, 3)
	grab.set_content_margin_all(3)
	var scroll := plate(SUNK, 3)
	scroll.set_content_margin_all(3)
	for sb in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", sb, scroll)
		t.set_stylebox("grabber", sb, grab)
		t.set_stylebox("grabber_highlight", sb, grab)
		t.set_stylebox("grabber_pressed", sb, grab)
	t.set_stylebox("panel", "TooltipPanel", plate(PLATE, 4))
	return t


class HazardStripe extends Control:
	var bevel := 0

	func _draw() -> void:
		# Como en las maquetas: rayas naranjas de 18 px y huecos de 12 px, a 135°.
		# Si va arriba de una placa biselada, se recortan las esquinas (bevel).
		var h := size.y
		var w := size.x
		var b := float(bevel)
		var outline := PackedVector2Array([Vector2(b, 0), Vector2(w - b, 0),
			Vector2(w - b + h, h), Vector2(b - h, h)]) if b > 0.0 else PackedVector2Array([
			Vector2.ZERO, Vector2(w, 0), Vector2(w, h), Vector2(0, h)])
		var step := 30.0 * sqrt(2.0)
		var band := 18.0 * sqrt(2.0)
		var x := -h
		while x < w + h:
			var pts := PackedVector2Array([
				Vector2(x, 0), Vector2(x + band, 0), Vector2(x + band + h, h), Vector2(x + h, h)])
			for poly in Geometry2D.intersect_polygons(pts, outline):
				draw_colored_polygon(poly, UiStyle.ORANGE)
			x += step

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			queue_redraw()


class FillBar extends Control:
	var fraction := 0.0:
		set(v):
			fraction = clampf(v, 0.0, 1.0)
			queue_redraw()
	var color := UiStyle.BLUE:
		set(v):
			color = v
			queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), UiStyle.SUNK)
		if fraction > 0.0:
			draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * fraction, size.y)), color)
