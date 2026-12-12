extends CanvasLayer
## HUD del espacio: día y hora, créditos, casco, bodega, modo de láser y avisos.

@onready var stats: Label = $Stats
@onready var hull_bar: ProgressBar = $HullBar
@onready var prompt_label: Label = $Prompt
@onready var warning_label: Label = $Warning

var player: Node
var _prompt := ""
var _warning_time := 0.0


func _ready() -> void:
	add_to_group("space_hud")


func _process(delta: float) -> void:
	var mode := "COMBATE"
	if player and player.laser_mode == "mining":
		mode = "MINERO"
	stats.text = "DÍA %d · %s\nCRÉDITOS  %d\nBODEGA  %d / %d\nLÁSER  %s   (R cambia)" % [
		GameState.clock.day, GameState.clock.time_string(), GameState.credits,
		GameState.hold.total(), GameState.hold.capacity, mode]
	hull_bar.max_value = GameState.max_hull
	hull_bar.value = GameState.hull
	prompt_label.text = _prompt
	_warning_time -= delta
	if _warning_time <= 0.0:
		warning_label.text = ""


func show_prompt(text: String) -> void:
	_prompt = text


func show_warning(text: String, seconds := 2.0) -> void:
	warning_label.text = text
	_warning_time = seconds
