extends CanvasLayer
## HUD del espacio: día y hora, créditos, casco, bodega, modo de láser y avisos.

@onready var stats: Label = $Stats
@onready var hull_bar: ProgressBar = $HullBar
@onready var prompt_label: Label = $Prompt
@onready var warning_label: Label = $Warning

var player: Node
var bar: ActionBar
## Lo que hay terminado en tu base (parcelas, fábrica), debajo de la barra del casco.
var ready_label: Label
var _prompt := ""
var _warning_time := 0.0


func _ready() -> void:
	add_to_group("space_hud")
	bar = ActionBar.new()
	add_child(bar)
	ready_label = Label.new()
	ready_label.position = Vector2(24, 164)
	ready_label.add_theme_color_override("font_color", Color(0.7, 1.0, 0.7))
	ready_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	ready_label.add_theme_font_size_override("font_size", 17)
	add_child(ready_label)


func _process(delta: float) -> void:
	var sys := GameState.current_system()
	var text := "SISTEMA %s · DÍA %d · %s\nCRÉDITOS  %d" % [
		sys.display_name if sys else "?", GameState.clock.day, GameState.clock.time_string(), GameState.credits]
	if GameState.debt > 0:
		text += "   DEUDA %d" % GameState.debt
	text += "\nBODEGA  %d / %d   CÉLULAS %d" % [GameState.hold.total(), GameState.hold.capacity, GameState.cells()]
	stats.text = text
	var ready := GameState.ready_text()
	ready_label.text = "EN TU BASE · " + ready if ready != "" else ""
	var slot: int = player.slot if player else 0
	bar.show_slots(["Láser combate", "Láser minero", "Dormir"], slot)
	hull_bar.max_value = GameState.max_hull
	hull_bar.value = GameState.hull
	prompt_label.text = _prompt
	if _prompt == "" and player and player.slot == player.SLEEP_SLOT:
		prompt_label.text = "E: dormir en la nave (guarda la partida)"
	var flight := get_parent()
	if _prompt == "" and flight and flight.has_method("hud_supercruise_text"):
		var sc: String = flight.hud_supercruise_text()
		if sc != "":
			prompt_label.text = sc
	_warning_time -= delta
	if _warning_time <= 0.0:
		warning_label.text = ""


func show_prompt(text: String) -> void:
	_prompt = text


func show_warning(text: String, seconds := 2.0) -> void:
	warning_label.text = text
	_warning_time = seconds
