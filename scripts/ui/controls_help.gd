extends CanvasLayer
## Menú de controles (autoload "ControlsHelp"). Se abre y cierra con H (o F1),
## muestra las teclas del sitio donde estás y pausa el juego mientras está abierto.
## Las teclas se leen de los controles reales, así que siempre están al día.

const ENTRIES := {
	"space": [
		{"actions": ["acelerar", "frenar"], "text": "Acelerar / frenar"},
		{"actions": ["alabeo_izquierda", "alabeo_derecha"], "text": "Inclinar la nave a izquierda / derecha"},
		{"actions": ["morro_arriba", "morro_abajo"], "text": "Subir / bajar el morro"},
		{"actions": ["girar_izquierda", "girar_derecha"], "text": "Girar a izquierda / derecha"},
		{"actions": ["turbo"], "text": "Turbo"},
		{"actions": ["disparar"], "text": "Disparar con el láser elegido"},
		{"actions": ["herramienta_1", "herramienta_2", "herramienta_3"], "text": "Barra: láser de combate / láser minero / dormir"},
		{"mouse": "Rueda del ratón", "text": "Recorrer la barra"},
		{"actions": ["interactuar"], "text": "Acción: aterrizar o atracar; dormir si está elegido (sin enemigos cerca)"},
		{"mouse": "Clic", "text": "Pilotar con el ratón (Esc lo suelta)"},
		{"actions": ["panel_sistema"], "text": "Panel del sistema: destinos, estaciones y peligro (elige destino)"},
		{"actions": ["supercrucero"], "text": "Supercrucero hacia el destino elegido (otra vez lo corta)"},
		{"actions": ["turbo"], "text": "En supercrucero: sobrecarga (el doble de rápido; luego 10 s sobrecalentado)"},
		{"actions": ["mapa_galactico"], "text": "Mapa galáctico: saltar a otro sistema o pedir remolque"},
		{"actions": ["ayuda"], "text": "Mostrar / ocultar este menú"},
	],
	"base": [
		{"actions": ["mover_adelante", "mover_izquierda", "mover_atras", "mover_derecha"], "text": "Moverse"},
		{"actions": ["correr"], "text": "Correr"},
		{"actions": ["saltar"], "text": "Saltar"},
		{"actions": ["interactuar"], "text": "Acción: entrar en la nave, dormir, almacén, fábrica, consola; usar la herramienta o cosechar"},
		{"actions": ["herramienta_1", "herramienta_2", "herramienta_3", "herramienta_4"], "text": "Barra: azada / regadera / semillas (3 otra vez cambia de semilla) / abono"},
		{"mouse": "Rueda del ratón", "text": "Recorrer la barra"},
		{"mouse": "Clic izquierdo", "text": "También usa la herramienta en la parcela"},
		{"actions": ["accion_en_bloque"], "text": "En el huerto: cosechar todo lo listo o, si no hay nada listo, usar la herramienta en todas las parcelas"},
		{"actions": ["inventario"], "text": "Pasar objetos entre la mochila y la bodega de la nave"},
		{"mouse": "Botón derecho + arrastrar", "text": "Mover la cámara"},
		{"actions": ["camara_izquierda", "camara_derecha"], "text": "Girar la cámara con el teclado"},
		{"actions": ["ayuda"], "text": "Mostrar / ocultar este menú"},
	],
	"station": [
		{"mouse": "Clic", "text": "Usar los botones: vender, comprar, reparar"},
		{"actions": ["cerrar"], "text": "Desatracar y volver al espacio"},
		{"actions": ["ayuda"], "text": "Mostrar / ocultar este menú"},
	],
}

const TITLES := {"space": "En la nave", "base": "A pie, en tu base", "station": "En la estación"}

const KEY_NAMES := {
	KEY_UP: "↑", KEY_DOWN: "↓", KEY_LEFT: "←", KEY_RIGHT: "→",
	KEY_SPACE: "Espacio", KEY_SHIFT: "Shift", KEY_TAB: "TAB",
	KEY_ESCAPE: "Esc", KEY_ENTER: "Enter",
}

var _root: Control
var _title: Label
var _grid: GridContainer
var _prev_mouse := Input.MOUSE_MODE_VISIBLE


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_root.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ayuda"):
		get_viewport().set_input_as_handled()
		if is_open():
			close()
		else:
			var ctx := current_context()
			if ctx != "":
				open(ctx)
	elif is_open() and event.is_action_pressed("cerrar"):
		get_viewport().set_input_as_handled()
		close()


func is_open() -> bool:
	return _root.visible


## "space", "base", "station" o "" (menú principal).
func current_context() -> String:
	var scene := get_tree().current_scene
	if scene == null:
		return ""
	if scene.is_in_group("base_scene"):
		return "base"
	var path := scene.scene_file_path
	if path.contains("space"):
		return "space"
	if path.contains("station"):
		return "station"
	return ""


func open(context: String) -> void:
	_title.text = "Controles — " + TITLES.get(context, "")
	for c in _grid.get_children():
		c.queue_free()
	for e in ENTRIES[context]:
		var k := Label.new()
		k.text = keys_label(e)
		k.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
		k.add_theme_font_size_override("font_size", 17)
		_grid.add_child(k)
		var t := Label.new()
		t.text = e["text"]
		t.add_theme_font_size_override("font_size", 17)
		_grid.add_child(t)
	_prev_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_root.visible = true
	get_tree().paused = true


func close() -> void:
	_root.visible = false
	get_tree().paused = false
	Input.mouse_mode = _prev_mouse


## Texto de las teclas de una entrada, por ejemplo "A / D  o  ← / →".
static func keys_label(entry: Dictionary) -> String:
	if entry.has("mouse"):
		return entry["mouse"]
	var columns: Array = []  # columns[i] = i-ésima tecla de cada acción
	for action in entry["actions"]:
		var names := _names_for(action)
		for i in names.size():
			if columns.size() <= i:
				columns.append([])
			columns[i].append(names[i])
	var groups: Array = []
	for col in columns:
		groups.append(" / ".join(col))
	return "   o   ".join(groups)


static func key_name(keycode: int) -> String:
	if KEY_NAMES.has(keycode):
		return KEY_NAMES[keycode]
	return OS.get_keycode_string(keycode)


static func _names_for(action: String) -> Array:
	var names: Array = []
	if not InputMap.has_action(action):
		return names
	for ev in InputMap.action_get_events(action):
		var n := ""
		if ev is InputEventKey:
			var code: int = ev.physical_keycode if ev.physical_keycode != KEY_NONE else ev.keycode
			if code == KEY_KP_ENTER:
				continue
			n = key_name(code)
		elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
			n = "Clic izq."
		if n != "" and not n in names:
			names.append(n)
	return names


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.11, 0.97)
	style.set_border_width_all(2)
	style.border_color = Color(1, 0.8, 0.4, 0.7)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 26)
	_title.add_theme_color_override("font_color", Color(0.6, 1, 1))
	box.add_child(_title)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 28)
	_grid.add_theme_constant_override("v_separation", 6)
	box.add_child(_grid)
	var foot := Label.new()
	foot.text = "Juego en pausa · H o Esc para cerrar"
	foot.add_theme_color_override("font_color", Color(1, 1, 1, 0.5))
	foot.add_theme_font_size_override("font_size", 14)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(foot)
