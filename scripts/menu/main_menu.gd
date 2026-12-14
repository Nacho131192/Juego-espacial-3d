extends Control
## Menú principal: nueva partida, continuar y salir.

@onready var name_edit: LineEdit = %NameEdit
@onready var new_button: Button = %NewButton
@onready var continue_button: Button = %ContinueButton
@onready var quit_button: Button = %QuitButton

var _save_data: Dictionary


func _ready() -> void:
	GameState.running = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_save_data = SaveManager.load_game()
	continue_button.disabled = _save_data.is_empty()
	if not _save_data.is_empty():
		continue_button.text = "Continuar (%s, día %d)" % [
			_save_data.get("player_name", "?"), int(_save_data.get("clock", {}).get("day", 1))]
	new_button.disabled = true
	name_edit.text_changed.connect(func(t: String): new_button.disabled = t.strip_edges().is_empty())
	new_button.pressed.connect(_on_new)
	continue_button.pressed.connect(_on_continue)
	quit_button.pressed.connect(func(): get_tree().quit())
	name_edit.grab_focus()
	_add_quality_option()


## Ajuste de calidad gráfica: cuánto detalle tienen los modelos y cuánta hierba hay.
func _add_quality_option() -> void:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = "Calidad gráfica"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var option := OptionButton.new()
	for quality_name in MeshKit.QUALITY_NAMES:
		option.add_item(quality_name)
	option.selected = MeshKit.quality()
	option.tooltip_text = "Alta: para tarjeta gráfica dedicada. Media o baja: para gráfica integrada."
	option.item_selected.connect(func(index: int):
		MeshKit.set_quality(index)
		ModelKit.clear_cache())
	row.add_child(option)
	var box := quit_button.get_parent()
	box.add_child(row)
	box.move_child(row, quit_button.get_index())


func _on_new() -> void:
	GameState.new_game(name_edit.text.strip_edges())
	SceneManager.go_to(SceneManager.BASE)


func _on_continue() -> void:
	GameState.load_dict(_save_data)
	GameState.running = true
	SceneManager.go_to_saved_location()
