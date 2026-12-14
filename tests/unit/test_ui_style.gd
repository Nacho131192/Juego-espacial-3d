extends "res://tests/test_case.gd"

const ICONS: Array[String] = [
	"azada", "regadera", "semilla", "abono", "laser", "laser_minero", "dormir", "caja",
	"pasajeros", "pedido", "explorar", "mineral", "estrella", "planeta", "estacion",
	"cinturon", "piratas", "escudo", "motor", "bodega", "listo", "luna", "diamante",
]


func test_theme_is_applied() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var theme: Theme = tree.root.theme
	assert_true(theme != null, "la raíz no tiene tema")
	if theme == null:
		return
	assert_true(theme.default_font != null, "sin fuente por defecto")
	var base_font: Font = theme.default_font
	if base_font is FontVariation:
		base_font = (base_font as FontVariation).base_font
	assert_true(base_font != null and base_font.resource_path.ends_with("Inter.ttf"),
		"la fuente por defecto no es Inter")


func test_plate_is_beveled() -> void:
	var p := UiStyle.plate()
	assert_eq(p.corner_detail, 1)
	assert_eq(p.corner_radius_top_left, 10)
	assert_eq(p.bg_color, UiStyle.PLATE)


func test_icons_load() -> void:
	for n in ICONS:
		assert_true(UiStyle.icon(n) != null, "falta el icono %s" % n)


func test_disabled_button_style() -> void:
	var b := UiStyle.button("x")
	var s := b.get_theme_stylebox("disabled") as StyleBoxFlat
	assert_true(s != null, "sin estilo desactivado")
	if s != null:
		assert_eq(s.bg_color, Color("#2E3748"))
	b.free()


func test_button_kinds_have_their_colors() -> void:
	var cases := {"primary": UiStyle.BLUE, "accent": UiStyle.ORANGE,
		"secondary": Color("#2E3A52"), "danger": Color("#6B2A22")}
	for kind: String in cases:
		var b := UiStyle.button("x", kind)
		var s := b.get_theme_stylebox("normal") as StyleBoxFlat
		assert_eq(s.bg_color, cases[kind], kind)
		b.free()


func test_key_chip_and_eyebrow() -> void:
	var chip := UiStyle.key_chip("Esc")
	var found := false
	for c in chip.find_children("*", "Label", true, false):
		if (c as Label).text == "Esc":
			found = true
	assert_true(found, "el chip no muestra la tecla")
	chip.free()
	var e := UiStyle.eyebrow("rótulo")
	assert_eq(e.text, "RÓTULO")
	e.free()


func test_modal_has_stripe_and_footer() -> void:
	var ui: Control = preload("res://scripts/ui/modal_panel.gd").new()
	var stripes := ui.find_children("*", "Control", true, false).filter(
		func(c: Node) -> bool: return c is UiStyle.HazardStripe)
	assert_eq(stripes.size(), 1, "la ventana no tiene franja")
	assert_true(ui.eyebrow_label != null, "falta el rótulo")
	ui.set_footer("x", [["Esc", "cerrar"]])
	var texts: Array[String] = []
	for l in ui.footer.find_children("*", "Label", true, false):
		texts.append((l as Label).text)
	assert_true("Esc" in texts, "sin chip de Esc: %s" % [texts])
	assert_true("x" in texts, "sin texto del pie: %s" % [texts])
	ui.free()


func test_stripe_and_bar_are_controls() -> void:
	var s := UiStyle.hazard_stripe()
	assert_eq(s.custom_minimum_size.y, 8.0)
	s.free()
	var b := UiStyle.bar(0.5)
	assert_eq(b.custom_minimum_size.y, 8.0)
	b.free()


func test_theme_reaches_controls_under_canvas_layers() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var layer := CanvasLayer.new()
	tree.root.add_child(layer)
	var b := Button.new()
	var sc := ScrollContainer.new()
	layer.add_child(b)
	layer.add_child(sc)
	var normal := b.get_theme_stylebox("normal") as StyleBoxFlat
	assert_true(normal != null and normal.bg_color == UiStyle.BLUE, "el botón bajo una CanvasLayer no tiene el estilo")
	var f: Font = b.get_theme_default_font()
	if f is FontVariation:
		f = (f as FontVariation).base_font
	assert_true(f != null and f.resource_path.ends_with("Inter.ttf"), "la fuente bajo una CanvasLayer no es Inter")
	var grab := sc.get_v_scroll_bar().get_theme_stylebox("grabber") as StyleBoxFlat
	assert_true(grab != null and grab.bg_color == UiStyle.SECONDARY_BG, "barra de desplazamiento sin estilo")
	layer.free()
