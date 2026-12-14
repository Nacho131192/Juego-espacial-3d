extends "res://scripts/ui/modal_panel.gd"
## Pasar objetos entre dos inventarios. Clic: 1 unidad. Shift+clic: todas las que quepan.

var _left: Inventory
var _right: Inventory
var _left_name := ""
var _right_name := ""
var _left_box: VBoxContainer
var _right_box: VBoxContainer
var _left_title: Label
var _right_title: Label


func open(left: Inventory, left_name: String, right: Inventory, right_name: String) -> void:
	_left = left
	_right = right
	_left_name = left_name
	_right_name = right_name
	title_label.text = "%s  ⇄  %s" % [left_name, right_name]
	body.add_child(make_label("Clic: pasar 1 · Shift+clic: pasar todo · Esc o TAB: cerrar", Color(1, 1, 1, 0.55), 15))
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 30)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(cols)
	_left_title = make_label("", Color(1, 0.85, 0.5), 20)
	_right_title = make_label("", Color(1, 0.85, 0.5), 20)
	_left_box = _column(cols, _left_title)
	_right_box = _column(cols, _right_title)
	_refresh()


func _column(parent: Node, header: Label) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(col)
	col.add_child(header)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size.y = minf(320.0, get_viewport_rect().size.y * 0.45)
	col.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	return list


func _refresh() -> void:
	_left_title.text = "%s  (%d / %d)" % [_left_name, _left.total(), _left.capacity]
	_right_title.text = "%s  (%d / %d)" % [_right_name, _right.total(), _right.capacity]
	_fill(_left_box, _left, _right)
	_fill(_right_box, _right, _left)


func _fill(box: VBoxContainer, from: Inventory, to: Inventory) -> void:
	for c in box.get_children():
		c.queue_free()
	var ids := from.items.keys()
	ids.sort()
	if ids.is_empty():
		box.add_child(make_label("(vacío)", Color(1, 1, 1, 0.4)))
	for id: String in ids:
		var it := GameState.content.item(id)
		var b := Button.new()
		var stale := GameState.freshness_text(id, from)
		b.text = "%s  ×%d%s" % [GameState.content.label(id), from.count(id), "  · " + stale if stale != "" else ""]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func(): _move(id, from, to))
		box.add_child(b)


func _move(id: String, from: Inventory, to: Inventory) -> void:
	var qty := from.count(id) if Input.is_key_pressed(KEY_SHIFT) else 1
	from.move(id, qty, to)
	_refresh()
