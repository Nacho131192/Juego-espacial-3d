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


func _on_new() -> void:
	GameState.new_game(name_edit.text.strip_edges())
	SceneManager.go_to(SceneManager.BASE)


func _on_continue() -> void:
	GameState.load_dict(_save_data)
	GameState.running = true
	SceneManager.go_to_saved_location()
