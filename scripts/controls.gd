extends Node
## Registra los controles del juego al arrancar (autoload "Controls").
## Para cambiar una tecla, edita la lista de abajo.

const ACTIONS := {
	"acelerar": [KEY_W],
	"frenar": [KEY_S],
	"girar_izquierda": [KEY_LEFT],
	"girar_derecha": [KEY_RIGHT],
	"morro_arriba": [KEY_UP],
	"morro_abajo": [KEY_DOWN],
	"alabeo_izquierda": [KEY_A],
	"alabeo_derecha": [KEY_D],
	"camara_izquierda": [KEY_Z],
	"camara_derecha": [KEY_C],
	"disparar": [KEY_SPACE],
	"turbo": [KEY_SHIFT],
	"reiniciar": [KEY_ENTER, KEY_KP_ENTER],
	"interactuar": [KEY_E],
	"saltar": [KEY_SPACE],
	# La barra de acciones también se mueve con la rueda (ver _ready).
	"barra_anterior": [],
	"barra_siguiente": [],
	"inventario": [KEY_TAB],
	"mover_adelante": [KEY_W],
	"mover_atras": [KEY_S],
	"mover_izquierda": [KEY_A],
	"mover_derecha": [KEY_D],
	"correr": [KEY_SHIFT],
	"herramienta_1": [KEY_1],
	"herramienta_2": [KEY_2],
	"herramienta_3": [KEY_3],
	"herramienta_4": [KEY_4],
	"accion_en_bloque": [KEY_F],
	"cerrar": [KEY_ESCAPE],
	"ayuda": [KEY_H, KEY_F1],
	"supercrucero": [KEY_J],
	"panel_sistema": [KEY_N],
	"mapa_galactico": [KEY_M],
	"potencia": [KEY_V],
	"panel_nave": [KEY_I],
}


func _ready() -> void:
	for action: String in ACTIONS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key in ACTIONS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)

	# Clic izquierdo también dispara.
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("disparar", click)

	_add_mouse_button("barra_anterior", MOUSE_BUTTON_WHEEL_UP)
	_add_mouse_button("barra_siguiente", MOUSE_BUTTON_WHEEL_DOWN)


func _add_mouse_button(action: String, button: MouseButton) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	InputMap.action_add_event(action, event)
