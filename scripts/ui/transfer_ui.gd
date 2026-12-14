extends "res://scripts/ui/modal_panel.gd"
## Pasar objetos entre dos inventarios. Clic: 1 unidad. Shift+clic: todas las que quepan.

var _left: Inventory
var _right: Inventory
var _left_name := ""
var _right_name := ""
var _left_box: VBoxContainer
var _right_box: VBoxContainer
var _left_count: Label
var _right_count: Label
var _left_bar: UiStyle.FillBar
var _right_bar: UiStyle.FillBar


func open(left: Inventory, left_name: String, right: Inventory, right_name: String) -> void:
	_left = left
	_right = right
	_left_name = left_name
	_right_name = right_name
	set_eyebrow("En tu base" if right == GameState.storage else "Junto a tu nave")
	title_label.text = "%s  ⇄  %s" % [left_name, right_name]
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 28)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(cols)
	var l := _column(cols, left_name)
	_left_count = l[0]
	_left_bar = l[1]
	_left_box = l[2]
	var r := _column(cols, right_name)
	_right_count = r[0]
	_right_bar = r[1]
	_right_box = r[2]
	set_footer("Clic: pasar 1 · Shift + clic: pasar todo lo que quepa", [["Esc · TAB", "cerrar"]])
	_refresh()


## Columna: cabecera con nombre y ocupación, barra de capacidad y lista. Devuelve [cuenta, barra, lista].
func _column(parent: Node, col_name: String) -> Array:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_stretch_ratio = 1.0
	col.add_theme_constant_override("separation", 8)
	parent.add_child(col)
	var head := HBoxContainer.new()
	col.add_child(head)
	var n := UiStyle.label(col_name, 22, UiStyle.TEXT, true)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(n)
	var count := UiStyle.label("", 15)
	count.add_theme_font_override("font", UiStyle.font(700))
	head.add_child(count)
	var bar := UiStyle.bar(0.0, Color("#C9D2E3"), 8) as UiStyle.FillBar
	col.add_child(bar)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = minf(320.0, get_viewport_rect().size.y * 0.45)
	col.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	return [count, bar, list]


func _refresh() -> void:
	_left_count.text = "%d / %d" % [_left.total(), _left.capacity]
	_right_count.text = "%d / %d" % [_right.total(), _right.capacity]
	_left_bar.fraction = float(_left.total()) / maxf(_left.capacity, 1)
	_right_bar.fraction = float(_right.total()) / maxf(_right.capacity, 1)
	_fill(_left_box, _left, _right, "Pasar →")
	_fill(_right_box, _right, _left, "← Pasar")


func _fill(box: VBoxContainer, from: Inventory, to: Inventory, verb: String) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	var ids := from.items.keys()
	ids.sort()
	if ids.is_empty():
		box.add_child(make_label("(vacío)", UiStyle.LABEL, 15))
	for id: String in ids:
		var row := make_row(item_title(id), item_subtitle(id, from))
		var r := row_box(row)
		var n := UiStyle.label("×%d" % from.count(id), 17, UiStyle.TEXT, true)
		n.custom_minimum_size.x = 54
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		r.add_child(n)
		if to.free_space() <= 0:
			r.add_child(UiStyle.label("No cabe: el otro lado está lleno", 13, UiStyle.RED))
		else:
			var b := UiStyle.button(verb, "secondary")
			b.tooltip_text = "Pasar %s" % GameState.content.label(id)
			b.pressed.connect(func(): _move(id, from, to))
			r.add_child(b)
		box.add_child(row)


func _move(id: String, from: Inventory, to: Inventory) -> void:
	var qty := from.count(id) if Input.is_key_pressed(KEY_SHIFT) else 1
	from.move(id, qty, to)
	_refresh()
