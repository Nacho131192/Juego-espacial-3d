extends CanvasLayer
## Menú de controles (autoload "ControlsHelp"). Se abre y cierra con H (o F1),
## muestra las teclas del sitio donde estás y pausa el juego mientras está abierto.
## Las teclas se leen de los controles reales, así que siempre están al día.

const ENTRIES := {
	"space": [
		{"group": "VUELO", "actions": ["acelerar", "frenar"], "text": "Acelerar / frenar"},
		{"group": "VUELO", "actions": ["alabeo_izquierda", "alabeo_derecha"], "text": "Inclinar la nave a izquierda / derecha"},
		{"group": "VUELO", "actions": ["morro_arriba", "morro_abajo"], "text": "Subir / bajar el morro"},
		{"group": "VUELO", "actions": ["girar_izquierda", "girar_derecha"], "text": "Girar a izquierda / derecha"},
		{"group": "VUELO", "actions": ["turbo"], "text": "Turbo"},
		{"group": "VUELO", "actions": ["potencia"], "text": "Reparto de potencia: equilibrado, motores o escudo"},
		{"group": "VUELO", "mouse": "Clic", "text": "Pilotar con el ratón (Esc lo suelta)"},
		{"group": "ARMAS Y ACCIONES", "actions": ["disparar"], "text": "Disparar con el láser elegido"},
		{"group": "ARMAS Y ACCIONES", "actions": ["herramienta_1", "herramienta_2", "herramienta_3"], "text": "Barra: láser de combate / láser minero / dormir"},
		{"group": "ARMAS Y ACCIONES", "mouse": "Rueda del ratón", "text": "Recorrer la barra"},
		{"group": "ARMAS Y ACCIONES", "actions": ["interactuar"], "text": "Acción: aterrizar o atracar; dormir si está elegido (sin enemigos cerca)"},
		{"group": "NAVEGACIÓN", "actions": ["panel_sistema"], "text": "Panel del sistema: destinos, estaciones y peligro (elige destino)"},
		{"group": "NAVEGACIÓN", "actions": ["panel_nave"], "text": "Panel de nave: módulos, energía, escudo y carga"},
		{"group": "NAVEGACIÓN", "actions": ["supercrucero"], "text": "Supercrucero hacia el destino elegido (otra vez lo corta)"},
		{"group": "NAVEGACIÓN", "actions": ["turbo"], "text": "En supercrucero: sobrecarga (el doble de rápido; luego 10 s sobrecalentado)"},
		{"group": "NAVEGACIÓN", "actions": ["mapa_galactico"], "text": "Mapa galáctico: saltar a otro sistema o pedir remolque"},
		{"group": "AYUDA", "actions": ["ayuda"], "text": "Mostrar / ocultar este menú"},
	],
	"base": [
		{"group": "MOVIMIENTO", "actions": ["mover_adelante", "mover_izquierda", "mover_atras", "mover_derecha"], "text": "Moverse"},
		{"group": "MOVIMIENTO", "actions": ["correr"], "text": "Correr"},
		{"group": "MOVIMIENTO", "actions": ["saltar"], "text": "Saltar"},
		{"group": "MOVIMIENTO", "mouse": "Botón derecho + arrastrar", "text": "Mover la cámara"},
		{"group": "MOVIMIENTO", "actions": ["camara_izquierda", "camara_derecha"], "text": "Girar la cámara con el teclado"},
		{"group": "HERRAMIENTAS", "actions": ["interactuar"], "text": "Acción: en la nave, elegir nave y despegar; dormir, almacén, fábrica, consola; usar la herramienta o cosechar"},
		{"group": "HERRAMIENTAS", "actions": ["herramienta_1", "herramienta_2", "herramienta_3", "herramienta_4"], "text": "Barra: azada / regadera / semillas (3 otra vez cambia de semilla) / abono"},
		{"group": "HERRAMIENTAS", "mouse": "Rueda del ratón", "text": "Recorrer la barra"},
		{"group": "HERRAMIENTAS", "mouse": "Clic izquierdo", "text": "También usa la herramienta en la parcela"},
		{"group": "HERRAMIENTAS", "actions": ["accion_en_bloque"], "text": "En el huerto: cosechar todo lo listo o, si no hay nada listo, usar la herramienta en todas las parcelas"},
		{"group": "OBJETOS", "actions": ["inventario"], "text": "Pasar objetos entre la mochila y la bodega de la nave"},
		{"group": "AYUDA", "actions": ["ayuda"], "text": "Mostrar / ocultar este menú"},
	],
	"station": [
		{"group": "EN LA ESTACIÓN", "mouse": "Clic", "text": "Usar los botones: vender, comprar, reparar"},
		{"group": "EN LA ESTACIÓN", "actions": ["cerrar"], "text": "Desatracar y volver al espacio"},
		{"group": "AYUDA", "actions": ["ayuda"], "text": "Mostrar / ocultar este menú"},
	],
}

const TITLES := {"space": "En la nave", "base": "A pie, en tu base", "station": "En la estación"}
const TAB_NAMES := {"space": "En la nave", "base": "A pie", "station": "En la estación"}
const GROUP_COLOR := Color("#F2A65A")

const KEY_NAMES := {
	KEY_UP: "↑", KEY_DOWN: "↓", KEY_LEFT: "←", KEY_RIGHT: "→",
	KEY_SPACE: "Espacio", KEY_SHIFT: "Shift", KEY_TAB: "TAB",
	KEY_ESCAPE: "Esc", KEY_ENTER: "Enter",
}

var _root: Control
var _panel: PanelContainer
var _title: Label
var _columns: Array[VBoxContainer] = []
var _tabs: Dictionary = {}
var _active := ""
var _chips: Array[String] = []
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
	_active = context
	# Ancho de la maqueta, sin pasar nunca del 94 % de la pantalla.
	_panel.custom_minimum_size.x = minf(1180.0, _root.get_viewport_rect().size.x * 0.94)
	_title.text = "Controles — " + TITLES.get(context, "")
	_paint_tabs()
	_chips.clear()
	for col in _columns:
		for c in col.get_children():
			col.remove_child(c)
			c.queue_free()
	# Grupos en orden de aparición, repartidos en dos columnas según su tamaño.
	var groups: Array[String] = []
	var by_group := {}
	for e in ENTRIES[context]:
		var g: String = e["group"]
		if not by_group.has(g):
			groups.append(g)
			by_group[g] = []
		by_group[g].append(e)
	var heights := [0, 0]
	for g in groups:
		var i := 0 if heights[0] <= heights[1] else 1
		_columns[i].add_child(_group_plate(g, by_group[g]))
		heights[i] += by_group[g].size() + 1
	_prev_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_root.visible = true
	get_tree().paused = true


## Textos de los chips de teclas que se ven ahora (para las pruebas).
func key_chip_texts() -> Array[String]:
	return _chips


## Pestaña de contexto resaltada ("space", "base" o "station").
func active_tab() -> String:
	return _active


func _group_plate(group: String, entries: Array) -> PanelContainer:
	var p := UiStyle.panel(UiStyle.ROW, 8)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	p.add_child(box)
	var e := UiStyle.eyebrow(group)
	e.add_theme_color_override("font_color", GROUP_COLOR)
	box.add_child(e)
	for entry: Dictionary in entries:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		box.add_child(row)
		var keys := HFlowContainer.new()
		keys.custom_minimum_size.x = 150
		keys.add_theme_constant_override("h_separation", 4)
		keys.add_theme_constant_override("v_separation", 4)
		row.add_child(keys)
		for k in key_list(entry):
			keys.add_child(UiStyle.key_chip(k))
			_chips.append(k)
		var t := UiStyle.label(entry["text"], 15)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(t)
	return p


## Cada tecla de una entrada por separado («W», «S», «↑», «↓»…), sin repetir.
static func key_list(entry: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if entry.has("mouse"):
		out.append(entry["mouse"])
		return out
	for action in entry["actions"]:
		for n in _names_for(action):
			if not n in out:
				out.append(n)
	return out


func _paint_tabs() -> void:
	for ctx: String in _tabs:
		var b: Label = _tabs[ctx]
		var on := ctx == _active
		var s := UiStyle.plate(UiStyle.ORANGE if on else Color(0, 0, 0, 0), 4)
		s.content_margin_left = 18
		s.content_margin_right = 18
		s.content_margin_top = 6
		s.content_margin_bottom = 6
		(b.get_parent() as PanelContainer).add_theme_stylebox_override("panel", s)
		b.add_theme_color_override("font_color", Color("#1A0E06") if on else UiStyle.LABEL)
		b.add_theme_font_override("font", UiStyle.font(700 if on else 600))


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
	dim.color = Color(6 / 255.0, 8 / 255.0, 16 / 255.0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var panel := PanelContainer.new()
	var style := UiStyle.plate(UiStyle.PLATE, 10)
	style.set_content_margin_all(0)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	_panel = panel
	var frame := VBoxContainer.new()
	frame.add_theme_constant_override("separation", 0)
	panel.add_child(frame)
	frame.add_child(UiStyle.hazard_stripe(8, 10))
	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 30)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 22)
	frame.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	margin.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 20)
	box.add_child(head)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(names)
	names.add_child(UiStyle.eyebrow("El juego está en pausa"))
	_title = UiStyle.label("", 34, Color.WHITE, true)
	names.add_child(_title)
	# Pestañas de contexto: solo informan; la resaltada es donde estás.
	var seg := PanelContainer.new()
	var ss := UiStyle.plate(UiStyle.SUNK, 6)
	ss.set_content_margin_all(4)
	seg.add_theme_stylebox_override("panel", ss)
	seg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(seg)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	seg.add_child(tabs)
	for ctx in ["space", "base", "station"]:
		var holder := PanelContainer.new()
		tabs.add_child(holder)
		var l := UiStyle.label(TAB_NAMES[ctx], 15)
		holder.add_child(l)
		_tabs[ctx] = l
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 16)
	box.add_child(cols)
	for i in 2:
		var c := VBoxContainer.new()
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.add_theme_constant_override("separation", 16)
		cols.add_child(c)
		_columns.append(c)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	box.add_child(foot)
	var ft := UiStyle.label("Las teclas se leen de los controles reales: siempre están al día.", 14, UiStyle.LABEL)
	ft.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(ft)
	foot.add_child(UiStyle.key_chip("H · Esc"))
	foot.add_child(UiStyle.label("cerrar", 14, UiStyle.LABEL))
