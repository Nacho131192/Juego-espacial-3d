extends CanvasLayer
## Cambia de escena con fundido a negro y muestra mensajes a pantalla completa
## (autoload "SceneManager").

const MENU := "res://scenes/menu/main_menu.tscn"
const SPACE := "res://scenes/space/space.tscn"
const BASE := "res://scenes/base/base.tscn"
const STATION := "res://scenes/station/station.tscn"
const FADE_TIME := 0.4

var busy := false

var _curtain: ColorRect
var _label: Label


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_curtain = ColorRect.new()
	_curtain.color = Color.BLACK
	_curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_curtain.modulate.a = 0.0
	add_child(_curtain)
	_label = Label.new()
	_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", 30)
	_curtain.add_child(_label)


## Fundido a negro, cambio de escena y fundido de vuelta.
## Si hay mensaje, se muestra sobre negro antes de cambiar.
func go_to(path: String, message := "") -> void:
	if busy:
		return
	busy = true
	_label.text = message
	await _fade(1.0)
	if message != "":
		await get_tree().create_timer(3.0).timeout
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade(0.0)
	_label.text = ""
	busy = false


## Pantalla negra con un texto (dormir, desmayo, muerte).
func flash_message(text: String, seconds := 2.5) -> void:
	_label.text = text
	await _fade(1.0)
	await get_tree().create_timer(seconds).timeout
	if not busy:
		await _fade(0.0)
		_label.text = ""


func go_to_saved_location() -> void:
	go_to(SPACE if GameState.location == "space" else BASE)


func _fade(target: float) -> void:
	var tw := create_tween()
	tw.tween_property(_curtain, "modulate:a", target, FADE_TIME)
	await tw.finished
