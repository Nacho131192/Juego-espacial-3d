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
## Pantalla de mensajes (estilo C, maqueta 13): icono, título, franja, subtítulo y,
## si hay detalles, la placa «Mientras dormías».
var message_title: Label
var message_subtitle: Label
var night_plate: PanelContainer

var _curtain: Control
var _message_icon: TextureRect
var _stripe: Control
var _night_box: VBoxContainer
var _tunnel: ColorRect
var _jump_title: Label
var _jump_bar: UiStyle.FillBar
var _jump_cells: Label
var _jump_time: Label
var _jump_left := 0.0
var _jump_total := 1.0


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_curtain()
	_build_tunnel()


func _build_curtain() -> void:
	# Fondo: degradado radial azul muy oscuro, como la maqueta.
	var grad := Gradient.new()
	grad.set_color(0, Color("#1b2238"))
	grad.set_color(1, Color("#07090f"))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.6)
	tex.fill_to = Vector2(1.1, 1.2)
	var bg := TextureRect.new()
	bg.texture = tex
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.modulate.a = 0.0
	add_child(bg)
	_curtain = bg
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(center)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(col)
	_message_icon = UiStyle.icon_rect("luna", UiStyle.PEACH, 64)
	_message_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_message_icon)
	message_title = UiStyle.label("", 46, UiStyle.TEXT, true)
	message_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_title.custom_minimum_size.x = 900
	col.add_child(message_title)
	_stripe = UiStyle.hazard_stripe(6)
	_stripe.custom_minimum_size.x = 160
	_stripe.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_stripe)
	message_subtitle = UiStyle.label("", 30, UiStyle.TEXT_2, true)
	message_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_subtitle.custom_minimum_size.x = 900
	col.add_child(message_subtitle)
	night_plate = UiStyle.panel(UiStyle.PLATE, 8)
	night_plate.custom_minimum_size.x = 420
	night_plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(night_plate)
	_night_box = VBoxContainer.new()
	_night_box.add_theme_constant_override("separation", 6)
	night_plate.add_child(_night_box)
	night_plate.visible = false


func _build_tunnel() -> void:
	_tunnel = ColorRect.new()
	_tunnel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tunnel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = TunnelShader
	_tunnel.material = mat
	_tunnel.modulate.a = 0.0
	_tunnel.visible = false
	add_child(_tunnel)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tunnel.add_child(center)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 16)
	center.add_child(col)
	var eyebrow := UiStyle.eyebrow("Salto en curso")
	eyebrow.add_theme_color_override("font_color", UiStyle.BLUE)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(eyebrow)
	_jump_title = UiStyle.label("", 46, UiStyle.TEXT, true)
	_jump_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_jump_title)
	var plate := UiStyle.panel(Color(UiStyle.PLATE, 0.9), 8)
	plate.custom_minimum_size.x = 420
	plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(plate)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	plate.add_child(box)
	_jump_bar = UiStyle.bar(0.0, UiStyle.BLUE, 8) as UiStyle.FillBar
	box.add_child(_jump_bar)
	var row := HBoxContainer.new()
	box.add_child(row)
	_jump_cells = UiStyle.label("", 14)
	_jump_cells.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_jump_cells)
	_jump_time = UiStyle.label("", 14, UiStyle.TEXT_2)
	row.add_child(_jump_time)


func _process(delta: float) -> void:
	if _tunnel.visible and _jump_left > 0.0:
		_jump_left = maxf(_jump_left - delta, 0.0)
		_jump_bar.fraction = 1.0 - _jump_left / _jump_total
		_jump_time.text = "%d s" % ceili(_jump_left)


## Pone el texto de la pantalla de mensajes: la primera línea es el título; el resto, el subtítulo.
func _set_message(text: String, details: Array = [], icon := "") -> void:
	var lines := text.split("\n", false)
	message_title.text = lines[0] if lines.size() > 0 else ""
	var rest: Array[String] = []
	for i in range(1, lines.size()):
		rest.append(lines[i])
	message_subtitle.text = "\n".join(rest)
	message_subtitle.visible = not rest.is_empty()
	_stripe.visible = text != ""
	_message_icon.visible = icon != ""
	if icon != "":
		_message_icon.texture = UiStyle.icon(icon)
	for c in _night_box.get_children():
		_night_box.remove_child(c)
		c.queue_free()
	night_plate.visible = not details.is_empty()
	if not details.is_empty():
		_night_box.add_child(UiStyle.eyebrow("Mientras dormías"))
		for d in details:
			var l := UiStyle.label(str(d), 15)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_night_box.add_child(l)


## Texto de la placa «Mientras dormías» (para las pruebas).
func night_text() -> String:
	var out: Array[String] = []
	for c in _night_box.get_children():
		if c is Label:
			out.append((c as Label).text)
	return "\n".join(out)


## Fundido a negro, cambio de escena y fundido de vuelta.
## Si hay mensaje, se muestra sobre negro antes de cambiar.
func go_to(path: String, message := "", message_seconds := 3.0) -> void:
	if busy:
		return
	busy = true
	_set_message(message)
	await _fade(1.0)
	if message != "":
		await get_tree().create_timer(message_seconds).timeout
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade(0.0)
	_set_message("")
	busy = false


## Pantalla a oscuras con un texto (dormir, desmayo, muerte). La primera línea es el
## título y el resto el subtítulo; details va en la placa «Mientras dormías»;
## icon es un icono de res://ui/icons/ («luna» al dormir).
func flash_message(text: String, seconds := 2.5, details: Array = [], icon := "") -> void:
	_set_message(text, details, icon)
	await _fade(1.0)
	await get_tree().create_timer(seconds).timeout
	if not busy:
		await _fade(0.0)
		_set_message("")


## Salta a otro sistema: gasta células, muestra el túnel y carga la escena nueva.
## Devuelve false si el salto no es posible.
func jump_to(system_id: String, seconds := JUMP_SECONDS) -> bool:
	if busy or not GameState.can_jump(system_id):
		return false
	busy = true
	var target: SystemData = GameState.content.system(system_id)
	var cost := GameState.galaxy.jump_cost(GameState.system_id, system_id)
	_jump_title.text = "Hacia %s" % target.display_name
	_jump_cells.text = "%d %s gastadas · quedan %d" % [cost, "célula" if cost == 1 else "células",
		maxi(GameState.cells() - cost, 0)]
	_jump_total = maxf(seconds, 0.01)
	_jump_left = _jump_total
	_jump_bar.fraction = 0.0
	(_tunnel.material as ShaderMaterial).set_shader_parameter("color", target.star_color)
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
	_set_message("")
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
