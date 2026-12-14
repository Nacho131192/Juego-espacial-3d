extends "res://scripts/ui/modal_panel.gd"
## Fábrica: elegir modo y receta, ver el progreso y recoger el producto.

const MODE_ORDER := ["normal", "rapido", "cuidadoso"]

## Selector de modo de trabajo (normal, rápido o cuidadoso).
var mode_select: OptionButton

var _list: VBoxContainer
var _status: Label
var _collect: Button


func open() -> void:
	title_label.text = "Fábrica"
	body.add_child(make_label("Los ingredientes se toman de la mochila y del almacén, primero los de mejor calidad. "
		+ "El producto sale con la calidad del peor ingrediente cultivado y va al almacén.",
		Color(1, 1, 1, 0.55), 15))
	_status = make_label("", Color(0.7, 1, 0.7), 20)
	body.add_child(_status)
	_collect = Button.new()
	_collect.text = "Recoger producto"
	_collect.pressed.connect(_on_collect)
	body.add_child(_collect)
	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 10)
	var mode_label := Label.new()
	mode_label.text = "Modo:"
	mode_label.add_theme_color_override("font_color", Color(0.6, 1, 1))
	mode_label.add_theme_font_size_override("font_size", 18)
	mode_row.add_child(mode_label)
	mode_select = OptionButton.new()
	mode_select.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for m in MODE_ORDER:
		mode_select.add_item(Factory.MODE_NAMES[m])
	mode_select.item_selected.connect(func(_i): _refresh())
	mode_row.add_child(mode_select)
	body.add_child(mode_row)
	# Las recetas van en un área con desplazamiento para que la ventana siempre quepa.
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 200)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 10)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_refresh()


func selected_mode() -> String:
	return MODE_ORDER[maxi(mode_select.selected, 0)]


func _process(_delta: float) -> void:
	if _status == null:
		return
	var f := GameState.factory
	if f.output_ready:
		_status.text = "¡Listo! %s ×%d" % [GameState.content.label(f.output_key()), f.batches]
	elif f.is_busy():
		var h := ceili(f.minutes_left)
		_status.text = "Fabricando %s ×%d… quedan %d h %02d min" % [
			GameState.content.label(f.output_key()), f.batches, h / 60, h % 60]
	else:
		_status.text = "La máquina está libre."
	_collect.visible = f.output_ready


## Texto de una receta: ingredientes, lo que tienes, el producto con su calidad, precio y tiempo.
func recipe_text(id: String) -> String:
	var r := GameState.content.recipe(id)
	var parts := []
	for k in r.inputs:
		parts.append("%d× %s (tienes %d)" % [int(r.inputs[k]), GameState.content.item(k).display_name, GameState.base_count(k)])
	var mode := selected_mode()
	var quality := clampi(GameState.expected_quality(r.inputs) + int(Factory.MODES[mode][1]), 0, Stack.MAX_QUALITY)
	var out_key := Stack.key(r.output_id, quality)
	var minutes := roundi(r.minutes * float(Factory.MODES[mode][0]))
	var price := roundi(GameState.content.item(r.output_id).base_price * Stack.QUALITY_FACTOR[quality])
	return "%s → %d× %s   ·   %d cr   ·   %s" % [", ".join(parts), r.output_qty,
		GameState.content.label(out_key), price, _time_text(minutes)]


## Arranca la receta con el modo elegido.
func start(id: String, times: int) -> void:
	GameState.start_factory(id, times, selected_mode())
	_refresh()


func _refresh() -> void:
	for c in _list.get_children():
		c.queue_free()
	var ids := GameState.content.recipes.keys()
	ids.sort()
	for id: String in ids:
		var most := GameState.max_batches(id)
		var can := not GameState.factory.is_busy() and most >= 1
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		var l := make_label(recipe_text(id))
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var b := Button.new()
		b.text = "Fabricar 1"
		b.disabled = not can
		b.pressed.connect(start.bind(id, 1))
		row.add_child(b)
		var bm := Button.new()
		bm.text = "Fabricar ×%d" % most if most > 1 else "Fabricar máx."
		bm.disabled = not can or most < 2
		bm.pressed.connect(func(): start(id, GameState.max_batches(id)))
		row.add_child(bm)
		_list.add_child(row)


func _on_collect() -> void:
	if not GameState.collect_factory():
		_status.text = "No hay espacio en el almacén ni en la mochila."
	_refresh()


static func _time_text(minutes: int) -> String:
	if minutes % 60 == 0:
		return "%d h" % (minutes / 60)
	return "%d h %02d min" % [minutes / 60, minutes % 60] if minutes >= 60 else "%d min" % minutes
