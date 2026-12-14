extends "res://scripts/ui/modal_panel.gd"
## Fábrica: elegir modo y receta, ver el progreso y recoger el producto.

const MODE_ORDER := ["normal", "rapido", "cuidadoso"]
## Orden en pantalla de los botones de modo (índices de MODE_ORDER).
const MODE_DISPLAY := [1, 0, 2]

## Selector de modo de trabajo (normal, rápido o cuidadoso).
var mode_select: ModeSelector

var _list: VBoxContainer
var _status: Label
var _detail: Label
var _progress: UiStyle.FillBar
var _collect: Button
## Aviso pasajero que tapa el detalle unos segundos.
var _message := ""
var _message_time := 0.0


## Tres botones que se seleccionan como un desplegable (mismo uso: item_count, selected, select).
class ModeSelector extends HBoxContainer:
	signal item_selected(index: int)

	var selected := 0
	var item_count := 0
	var _buttons: Dictionary = {}

	func _init() -> void:
		add_theme_constant_override("separation", 6)

	func add_mode(index: int, title: String, subtitle: String) -> void:
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 64)
		b.clip_contents = true
		b.tooltip_text = subtitle
		var box := VBoxContainer.new()
		box.set_anchors_preset(Control.PRESET_FULL_RECT)
		box.offset_left = 12
		box.offset_top = 6
		box.offset_right = -8
		box.add_theme_constant_override("separation", 0)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var t := UiStyle.label(title, 15)
		t.add_theme_font_override("font", UiStyle.font(700))
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var s := UiStyle.label(subtitle, 12)
		s.add_theme_font_override("font", UiStyle.font(600))
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(t)
		box.add_child(s)
		b.add_child(box)
		b.pressed.connect(func() -> void:
			select(index)
			item_selected.emit(index))
		add_child(b)
		_buttons[index] = [b, t, s]
		item_count += 1
		_paint()

	func select(index: int) -> void:
		selected = index
		_paint()

	func _paint() -> void:
		for i: int in _buttons:
			var parts: Array = _buttons[i]
			var b: Button = parts[0]
			var on := i == selected
			var st := UiStyle.plate(UiStyle.ORANGE if on else UiStyle.CHIP, 6)
			var hover := st.duplicate() as StyleBoxFlat
			hover.bg_color = st.bg_color.lightened(0.1)
			for k in ["normal", "pressed", "hover_pressed"]:
				b.add_theme_stylebox_override(k, st)
			b.add_theme_stylebox_override("hover", hover)
			b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			var fg := Color("#1A0E06") if on else UiStyle.TEXT
			(parts[1] as Label).add_theme_color_override("font_color", fg)
			(parts[2] as Label).add_theme_color_override("font_color", Color(fg, 0.85))


func open() -> void:
	set_eyebrow("En tu base")
	title_label.text = "Fábrica"
	set_panel_size(Vector2(1320, 600))
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 22)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(cols)

	# Izquierda: recetas.
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.6
	left.add_theme_constant_override("separation", 8)
	cols.add_child(left)
	left.add_child(UiStyle.eyebrow("Recetas · ingredientes de la mochila y del almacén"))
	# Las recetas van en un área con desplazamiento para que la ventana siempre quepa.
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 200)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)

	# Derecha: lo que está en marcha y el modo.
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 12)
	cols.add_child(right)
	var running := UiStyle.panel(UiStyle.ROW, 8)
	(running.get_theme_stylebox("panel") as StyleBoxFlat).content_margin_left = 18
	right.add_child(running)
	var rbox := VBoxContainer.new()
	rbox.add_theme_constant_override("separation", 10)
	running.add_child(rbox)
	rbox.add_child(UiStyle.eyebrow("En marcha"))
	_status = UiStyle.label("", 20, UiStyle.TEXT, true)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rbox.add_child(_status)
	_progress = UiStyle.bar(0.0, UiStyle.BLUE, 12) as UiStyle.FillBar
	rbox.add_child(_progress)
	_detail = UiStyle.label("", 14, UiStyle.TEXT_2)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rbox.add_child(_detail)
	_collect = UiStyle.button("Recoger producto", "primary")
	_collect.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_collect.pressed.connect(_on_collect)
	rbox.add_child(_collect)
	right.add_child(UiStyle.eyebrow("Modo"))
	mode_select = ModeSelector.new()
	for i: int in MODE_DISPLAY:
		var m: String = MODE_ORDER[i]
		mode_select.add_mode(i, String(Factory.MODE_NAMES[m]).get_slice(":", 0), _mode_text(m))
	mode_select.item_selected.connect(func(_i: int) -> void: _refresh())
	right.add_child(mode_select)
	var note := UiStyle.label("El producto sale con la calidad más baja de sus ingredientes cultivados, "
		+ "ajustada por el modo.", 13, Color("#7F8AA0"))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(note)
	set_footer("Se usan primero los ingredientes de mejor calidad. "
		+ "El producto va al almacén; si está lleno, a la mochila.", [["Esc", "cerrar"]])
	_refresh()


static func _mode_text(m: String) -> String:
	var factor := float(Factory.MODES[m][0])
	var dq := int(Factory.MODES[m][1])
	var time := "Como está" if is_equal_approx(factor, 1.0) else (
		"Mitad de tiempo" if is_equal_approx(factor, 0.5) else (
		"Doble de tiempo" if is_equal_approx(factor, 2.0) else "×%s de tiempo" % factor))
	if dq == 0:
		return time
	return "%s\ncalidad %s%d" % [time, "+" if dq > 0 else "−", absi(dq)]


func selected_mode() -> String:
	return MODE_ORDER[maxi(mode_select.selected, 0)]


func _process(delta: float) -> void:
	if _status == null:
		return
	_message_time -= delta
	var f := GameState.factory
	_collect.disabled = not f.output_ready
	_progress.visible = f.is_busy() or f.output_ready
	if f.output_ready:
		_status.text = "¡Listo! %s ×%d" % [GameState.content.label(f.output_key()), f.batches]
		_progress.fraction = 1.0
		_progress.color = UiStyle.GREEN
		_detail.text = "Recógelo para que vaya al almacén."
	elif f.is_busy():
		var h := ceili(f.minutes_left)
		_status.text = "%s ×%d" % [GameState.content.label(f.output_key()), f.batches]
		_progress.color = UiStyle.BLUE
		_progress.fraction = 1.0 - f.minutes_left / maxf(_total_minutes(), 1.0)
		_detail.text = "Fabricando… quedan %d h %02d min" % [h / 60, h % 60]
	else:
		_status.text = "La máquina está libre."
		_detail.text = "Elige una receta para empezar."
	if _message_time > 0.0:
		_detail.text = _message
	if not f.output_ready:
		_collect.tooltip_text = "No hay nada que recoger todavía"


func _total_minutes() -> float:
	var f := GameState.factory
	var r := GameState.content.recipe(f.recipe_id)
	if r == null:
		return 1.0
	return r.minutes * f.batches * float(Factory.MODES.get(f.mode, Factory.MODES.normal)[0])


## Partes de una receta: ingredientes con lo que tienes, producto con su calidad, precio y minutos.
func _recipe_parts(id: String) -> Dictionary:
	var r := GameState.content.recipe(id)
	var parts := []
	for k in r.inputs:
		parts.append("%d× %s (tienes %d)" % [int(r.inputs[k]), GameState.content.item(k).display_name, GameState.base_count(k)])
	var mode := selected_mode()
	var quality := clampi(GameState.expected_quality(r.inputs) + int(Factory.MODES[mode][1]), 0, Stack.MAX_QUALITY)
	var out_key := Stack.key(r.output_id, quality)
	return {
		"inputs": ", ".join(parts),
		"output": "%d× %s" % [r.output_qty, GameState.content.label(out_key)],
		"price": roundi(GameState.content.item(r.output_id).base_price * Stack.QUALITY_FACTOR[quality]),
		"minutes": roundi(r.minutes * float(Factory.MODES[mode][0])),
	}


## Texto de una receta: ingredientes, lo que tienes, el producto con su calidad, precio y tiempo.
func recipe_text(id: String) -> String:
	var p := _recipe_parts(id)
	return "%s → %s   ·   %d cr   ·   %s" % [p.inputs, p.output, p.price, _time_text(p.minutes)]


## Arranca la receta con el modo elegido.
func start(id: String, times: int) -> void:
	GameState.start_factory(id, times, selected_mode())
	_refresh()


func _refresh() -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	var ids := GameState.content.recipes.keys()
	ids.sort()
	var busy := GameState.factory.is_busy()
	for id: String in ids:
		var most := GameState.max_batches(id)
		var can := not busy and most >= 1
		var p := _recipe_parts(id)
		var row := make_row("%s · %d cr" % [p.output, p.price], p.inputs,
			UiStyle.ROW if can else Color("#1C2230"), not can)
		var r := row_box(row)
		var t := UiStyle.label(_time_text(p.minutes), 14, UiStyle.TEXT_2)
		t.add_theme_font_override("font", UiStyle.font(600))
		t.custom_minimum_size.x = 96
		r.add_child(t)
		if can:
			var b := UiStyle.button("Fabricar 1", "secondary")
			b.pressed.connect(start.bind(id, 1))
			r.add_child(b)
			if most > 1:
				var bm := UiStyle.button("Fabricar ×%d" % most, "primary")
				bm.pressed.connect(func(): start(id, GameState.max_batches(id)))
				r.add_child(bm)
		else:
			var why := UiStyle.label("La máquina está ocupada" if busy else "Faltan ingredientes", 13, UiStyle.RED)
			why.add_theme_font_override("font", UiStyle.font(600))
			r.add_child(why)
		_list.add_child(row)


func _on_collect() -> void:
	if not GameState.collect_factory():
		_message = "No hay espacio en el almacén ni en la mochila."
		_message_time = 4.0
	_refresh()


static func _time_text(minutes: int) -> String:
	if minutes % 60 == 0:
		return "%d h" % (minutes / 60)
	return "%d h %02d min" % [minutes / 60, minutes % 60] if minutes >= 60 else "%d min" % minutes
