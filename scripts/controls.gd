extends Node
## Registra los controles del juego al arrancar (autoload "Controls").
## Para cambiar una tecla, edita la lista de abajo.

const ACTIONS := {
	"acelerar": [KEY_UP],
	"frenar": [KEY_DOWN],
	"girar_izquierda": [KEY_A, KEY_LEFT],
	"girar_derecha": [KEY_D, KEY_RIGHT],
	"morro_arriba": [KEY_W],
	"morro_abajo": [KEY_S],
	"alabeo_izquierda": [KEY_Q],
	"alabeo_derecha": [KEY_E],
	"disparar": [KEY_SPACE],
	"turbo": [KEY_SHIFT],
	"reiniciar": [KEY_ENTER, KEY_KP_ENTER],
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
