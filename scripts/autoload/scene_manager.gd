extends CanvasLayer
## Cambia de escena con fundido a negro y muestra mensajes a pantalla completa
## (autoload "SceneManager").

const MENU := "res://scenes/menu/main_menu.tscn"
const SPACE := "res://scenes/space/space.tscn"
const BASE := "res://scenes/base/base.tscn"
const STATION := "res://scenes/station/station.tscn"
const SYSTEM := "res://scenes/space/system.tscn"
const FADE_TIME := 0.4
const TunnelShader := preload("res://scripts/visual/jump_tunnel.gdshader")
## Duración normal del túnel de salto, en segundos.
const JUMP_SECONDS := 12.0

var busy := false

var _curtain: ColorRect
var _label: Label
var _tunnel: ColorRect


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
	_tunnel = ColorRect.new()
	_tunnel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tunnel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = TunnelShader
	_tunnel.material = mat
	_tunnel.modulate.a = 0.0
	_tunnel.visible = false
	add_child(_tunnel)


## Fundido a negro, cambio de escena y fundido de vuelta.
## Si hay mensaje, se muestra sobre negro antes de cambiar.
func go_to(path: String, message := "", message_seconds := 3.0) -> void:
	if busy:
		return
	busy = true
	_label.text = message
	await _fade(1.0)
	if message != "":
		await get_tree().create_timer(message_seconds).timeout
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


## Salta a otro sistema: gasta células, muestra el túnel y carga la escena nueva.
## Devuelve false si el salto no es posible.
func jump_to(system_id: String, seconds := JUMP_SECONDS) -> bool:
	if busy or not GameState.can_jump(system_id):
		return false
	busy = true
	var star: Color = GameState.content.system(system_id).star_color
	(_tunnel.material as ShaderMaterial).set_shader_parameter("color", star)
	_tunnel.visible = true
	await _fade_node(_tunnel, 1.0)
	GameState.jump(system_id)
	await get_tree().create_timer(seconds * 0.5).timeout
	get_tree().change_scene_to_file(space_scene_for(system_id))
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(seconds * 0.5).timeout
	await _fade_node(_tunnel, 0.0)
	_tunnel.visible = false
	# Un mensaje (desmayo) pudo quedarse en negro mientras saltabas.
	_curtain.modulate.a = 0.0
	_label.text = ""
	busy = false
	return true


## Remolque: te llevan a la estación más cercana que vende células.
func tow(message_seconds := 3.0) -> bool:
	if busy:
		return false
	var t := GameState.tow()
	if t.is_empty():
		return false
	var st := GameState.current_station()
	var msg := "Te remolcan hasta %s, en %s.\nCoste del remolque: %d créditos." % [
		st.display_name, GameState.current_system().display_name, int(t.cost)]
	if GameState.debt > 0:
		msg += "\nDeuda pendiente: %d créditos (se paga sola con lo que ganes)." % GameState.debt
	await go_to(space_scene_for(GameState.system_id), msg, message_seconds)
	return true


func go_to_saved_location() -> void:
	go_to(space_scene_for(GameState.system_id) if GameState.location == "space" else BASE)


## Escena de espacio de un sistema: la suya propia (Brasa) o la genérica.
func space_scene_for(system_id: String) -> String:
	var s: SystemData = GameState.content.system(system_id)
	if s != null and s.scene_override != "":
		return s.scene_override
	return SYSTEM


func _fade(target: float) -> void:
	await _fade_node(_curtain, target)


func _fade_node(node: CanvasItem, target: float) -> void:
	var tw := create_tween()
	tw.tween_property(node, "modulate:a", target, FADE_TIME)
	await tw.finished
