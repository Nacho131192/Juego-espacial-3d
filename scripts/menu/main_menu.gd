extends Control
## Menú principal (maqueta 01): fondo con la base vista desde arriba, columna izquierda
## con el título, el nombre del piloto, nueva partida, continuar, salir y la calidad gráfica.

const BACKGROUND := "res://ui/fondo_menu.jpg"

var background: TextureRect
## Degradado oscuro de izquierda a derecha, para que se lea la columna.
var shade: TextureRect
var name_edit: LineEdit
var new_button: Button
var continue_button: Button
var continue_label: Label
var quit_button: Button
var quality_buttons: Array[Button] = []

var _save_data: Dictionary


func _ready() -> void:
	GameState.running = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_build()
	_save_data = SaveManager.load_game()
	continue_button.disabled = _save_data.is_empty()
	continue_label.text = continue_detail(_save_data) if not _save_data.is_empty() else "No hay partida guardada"
	new_button.disabled = true
	name_edit.text_changed.connect(func(t: String): new_button.disabled = t.strip_edges().is_empty())
	new_button.pressed.connect(_on_new)
	continue_button.pressed.connect(_on_continue)
	quit_button.pressed.connect(func(): get_tree().quit())
	name_edit.grab_focus()


## «Nacho · día 7 · en Encrucijada» (o «en tu base»).
static func continue_detail(data: Dictionary) -> String:
	var where := "en tu base"
	if str(data.get("location", "base")) != "base":
		var sys: SystemData = GameState.content.system(str(data.get("system_id", "")))
		where = "en %s" % (sys.display_name if sys else "el espacio")
	return "%s · día %d · %s" % [data.get("player_name", "?"), int(data.get("clock", {}).get("day", 1)), where]


func selected_quality() -> int:
	return MeshKit.quality()


func _build() -> void:
	background = TextureRect.new()
	background.texture = load(BACKGROUND)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.4, 0.68, 1.0])
	grad.colors = PackedColorArray([Color(0.031, 0.043, 0.086, 0.96), Color(0.031, 0.043, 0.086, 0.88),
		Color(0.031, 0.043, 0.086, 0.25), Color(0.031, 0.043, 0.086, 0.0)])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0, 0.5)
	gt.fill_to = Vector2(1, 0.5)
	shade = TextureRect.new()
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var screen := get_viewport_rect().size
	var col := VBoxContainer.new()
	col.position = Vector2(clampf(screen.x * 0.069, 24.0, 110.0), clampf(screen.y * 0.11, 20.0, 120.0))
	col.custom_minimum_size.x = 470
	col.add_theme_constant_override("separation", clampi(int(screen.y * 0.029), 12, 26))
	add_child(col)

	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	col.add_child(head)
	var stripe := UiStyle.hazard_stripe(8)
	stripe.custom_minimum_size.x = 180
	stripe.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	head.add_child(stripe)
	head.add_child(UiStyle.label("NAVE 3D", 84, Color.WHITE, true))
	head.add_child(UiStyle.label("Una base olvidada en el borde de la galaxia", 19, UiStyle.TEXT_2))

	var pilot := VBoxContainer.new()
	pilot.add_theme_constant_override("separation", 8)
	col.add_child(pilot)
	pilot.add_child(UiStyle.eyebrow("Nombre de tu piloto"))
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Nombre de tu piloto"
	name_edit.max_length = 24
	name_edit.add_theme_font_size_override("font_size", 20)
	name_edit.add_theme_font_override("font", UiStyle.font(600))
	var field := UiStyle.plate(UiStyle.PLATE, 6)
	field.content_margin_left = 18
	field.content_margin_top = 12
	field.content_margin_bottom = 12
	var field_focus := field.duplicate() as StyleBoxFlat
	field_focus.border_color = UiStyle.BLUE
	field_focus.set_border_width_all(2)
	name_edit.add_theme_stylebox_override("normal", field)
	name_edit.add_theme_stylebox_override("focus", field_focus)
	pilot.add_child(name_edit)

	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	col.add_child(buttons)
	new_button = _wide_button("Nueva partida", "→", "primary", 20)
	buttons.add_child(new_button)
	continue_button = _wide_button("Continuar", "", "secondary", 18)
	continue_label = continue_button.get_child(0).get_child(1) as Label
	continue_label.add_theme_font_size_override("font_size", 15)
	continue_label.add_theme_color_override("font_color", UiStyle.LABEL)
	buttons.add_child(continue_button)
	quit_button = _wide_button("Salir", "", "secondary", 18)
	buttons.add_child(quit_button)
	new_button.disabled = true

	col.add_child(_quality_plate())
	col.add_child(UiStyle.label("H: controles en cualquier momento", 14, Color("#7F8AA0")))


## Botón ancho con texto a la izquierda y otro a la derecha (flecha o detalle).
func _wide_button(left: String, right: String, kind: String, size: int) -> Button:
	var b := UiStyle.button("", kind)
	if kind == "secondary":
		for st in ["normal", "hover", "pressed", "hover_pressed"]:
			var s := (b.get_theme_stylebox(st) as StyleBoxFlat).duplicate() as StyleBoxFlat
			s.bg_color = UiStyle.CHIP if st == "normal" else UiStyle.ROW_HI
			b.add_theme_stylebox_override(st, s)
	b.custom_minimum_size = Vector2(0, 54 if kind == "primary" else 50)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 22
	row.offset_right = -22
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	var fg := UiStyle.DARK_TEXT if kind == "primary" else Color.WHITE
	var l := UiStyle.label(left, size, fg)
	l.add_theme_font_override("font", UiStyle.font(700 if kind == "primary" else 600))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(l)
	var r := UiStyle.label(right, size, fg)
	r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	r.size_flags_vertical = Control.SIZE_FILL
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(r)
	# Desactivado: el texto se apaga como en el resto de botones.
	b.draw.connect(func() -> void:
		var c := UiStyle.DISABLED_TEXT if b.disabled else fg
		l.add_theme_color_override("font_color", c)
		if right != "" and kind == "primary":
			r.add_theme_color_override("font_color", c))
	return b


func _quality_plate() -> PanelContainer:
	var p := UiStyle.panel(Color(UiStyle.PLATE, 0.92), 8)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	p.add_child(row)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 3)
	row.add_child(texts)
	texts.add_child(UiStyle.eyebrow("Calidad gráfica"))
	var hint := UiStyle.label("Alta para tarjeta dedicada; media o baja para integrada", 13, Color("#7F8AA0"))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(hint)
	var seg := PanelContainer.new()
	var ss := UiStyle.plate(UiStyle.SUNK, 4)
	ss.set_content_margin_all(3)
	seg.add_theme_stylebox_override("panel", ss)
	seg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(seg)
	var bs := HBoxContainer.new()
	bs.add_theme_constant_override("separation", 3)
	seg.add_child(bs)
	quality_buttons.clear()
	for i in MeshKit.QUALITY_NAMES.size():
		var b := Button.new()
		b.text = MeshKit.QUALITY_NAMES[i]
		b.add_theme_font_size_override("font_size", 15)
		b.pressed.connect(_set_quality.bind(i))
		bs.add_child(b)
		quality_buttons.append(b)
	_paint_quality()
	return p


func _set_quality(index: int) -> void:
	MeshKit.set_quality(index)
	ModelKit.clear_cache()
	_paint_quality()


func _paint_quality() -> void:
	for i in quality_buttons.size():
		var b := quality_buttons[i]
		var on := i == MeshKit.quality()
		var s := UiStyle.plate(UiStyle.ORANGE if on else Color(0, 0, 0, 0), 3)
		s.content_margin_left = 14
		s.content_margin_right = 14
		s.content_margin_top = 6
		s.content_margin_bottom = 6
		var hover := s.duplicate() as StyleBoxFlat
		if not on:
			hover.bg_color = UiStyle.ROW
		for k in ["normal", "pressed", "hover_pressed", "focus"]:
			b.add_theme_stylebox_override(k, s)
		b.add_theme_stylebox_override("hover", hover)
		var fg := Color("#1A0E06") if on else UiStyle.LABEL
		for k in ["font_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(k, fg)
		b.add_theme_color_override("font_hover_color", fg if on else UiStyle.TEXT)
		b.add_theme_font_override("font", UiStyle.font(700 if on else 600))


func _on_new() -> void:
	GameState.new_game(name_edit.text.strip_edges())
	SceneManager.go_to(SceneManager.BASE)


func _on_continue() -> void:
	GameState.load_dict(_save_data)
	GameState.running = true
	SceneManager.go_to_saved_location()
