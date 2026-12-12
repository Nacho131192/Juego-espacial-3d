extends "res://scripts/ui/modal_panel.gd"
## Fábrica: elegir receta, ver el progreso y recoger el producto.

var _list: VBoxContainer
var _status: Label
var _collect: Button


func open() -> void:
	title_label.text = "Fábrica"
	body.add_child(make_label("Los ingredientes se toman de la mochila y del almacén. El producto va al almacén.",
		Color(1, 1, 1, 0.55), 15))
	_status = make_label("", Color(0.7, 1, 0.7), 20)
	body.add_child(_status)
	_collect = Button.new()
	_collect.text = "Recoger producto"
	_collect.pressed.connect(_on_collect)
	body.add_child(_collect)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 10)
	body.add_child(_list)
	_refresh()


func _process(_delta: float) -> void:
	if _status == null:
		return
	var f := GameState.factory
	if f.output_ready:
		_status.text = "¡Listo! %s ×%d" % [GameState.content.recipe(f.recipe_id).display_name, f.batches]
	elif f.is_busy():
		var h := ceili(f.minutes_left)
		_status.text = "Fabricando %s ×%d… quedan %d h %02d min" % [
			GameState.content.recipe(f.recipe_id).display_name, f.batches, h / 60, h % 60]
	else:
		_status.text = "La máquina está libre."
	_collect.visible = f.output_ready


func _refresh() -> void:
	for c in _list.get_children():
		c.queue_free()
	for id: String in GameState.content.recipes:
		var r := GameState.content.recipe(id)
		var parts := []
		var can := not GameState.factory.is_busy()
		for k in r.inputs:
			var have := GameState.backpack.count(k) + GameState.storage.count(k)
			parts.append("%d× %s (tienes %d)" % [int(r.inputs[k]), GameState.content.item(k).display_name, have])
			if have < int(r.inputs[k]):
				can = false
		var out := GameState.content.item(r.output_id)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		var l := make_label("%s → %d× %s   ·   %s   ·   %d h" % [
			", ".join(parts), r.output_qty, out.display_name, "%d cr" % out.base_price, r.minutes / 60])
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var b := Button.new()
		b.text = "Fabricar 1"
		b.disabled = not can
		b.pressed.connect(func():
			GameState.start_factory(id)
			_refresh())
		row.add_child(b)
		var most := GameState.max_batches(id)
		var bm := Button.new()
		bm.text = "Fabricar ×%d" % most if most > 1 else "Fabricar máx."
		bm.disabled = not can or most < 2
		bm.pressed.connect(func():
			GameState.start_factory(id, GameState.max_batches(id))
			_refresh())
		row.add_child(bm)
		_list.add_child(row)


func _on_collect() -> void:
	if not GameState.collect_factory():
		_status.text = "No hay espacio en el almacén ni en la mochila."
	_refresh()
