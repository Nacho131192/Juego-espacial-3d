extends Node3D
## Tu base: huerto, fábrica, almacén, cama y nave aterrizada.

const PlotScene := preload("res://scenes/base/plot.tscn")
const TransferUI := preload("res://scenes/ui/transfer_ui.tscn")
const FactoryUI := preload("res://scenes/ui/factory_ui.tscn")
const DialogUI := preload("res://scenes/ui/dialog_ui.tscn")

const INTRO_TITLE := "Una carta para ti"
const INTRO_TEXT := """Hola, %s:

Si estás leyendo esto, la base ya es tuya. No es gran cosa: un huerto medio enterrado en escombros, una fábrica que todavía funciona si le hablas con cariño y una nave vieja que te llevará adonde haga falta.

Te he dejado unas semillas en el almacén: cógelas, siémbralas en el huerto y riégalas cada día.

La base necesita reparaciones: unas diez placas de metal. El cinturón de asteroides está lleno de hierro. Mínalo con el láser, fúndelo en la fábrica y usa la consola de reparación.

Vende lo que cultives en la estación Ojo de Ámbar. Y no te acerques a la zona de los cristales sin el casco en buen estado: allí rondan piratas.

Una cosa más. Si alguna vez encuentras unas ruinas con símbolos que brillan, no se lo cuentes a nadie. Nadie más debe encontrarlas.

Te veré pronto. O eso espero.

— Tu tío Orvan"""
const PLOT_SPACING := 2.6
const PLOTS_PER_ROW := 6

var ui_open := false
var bar: ActionBar
var _warning_time := 0.0
## Distancia máxima a una parcela para usar la acción en bloque (tecla F).
const BULK_REACH := 14.0
var _bulk_rng := RandomNumberGenerator.new()

@onready var character = $Character
@onready var sun: DirectionalLight3D = $Sun
@onready var environment: Environment = $WorldEnvironment.environment
@onready var farm_root: Node3D = $Farm
@onready var stats: Label = $HUD/Stats
@onready var prompt_label: Label = $HUD/Prompt
@onready var warning_label: Label = $HUD/Warning


func _ready() -> void:
	add_to_group("base_scene")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameState.location = "base"
	GameState.location_provider = _capture_location
	GameState.passed_out.connect(_on_passed_out)
	for i in GameState.farm.TOTAL_PLOTS:
		var plot = PlotScene.instantiate()
		plot.index = i
		plot.position = Vector3((i % PLOTS_PER_ROW) * PLOT_SPACING, 0, (i / PLOTS_PER_ROW) * PLOT_SPACING)
		farm_root.add_child(plot)
	bar = ActionBar.new()
	$HUD.add_child(bar)
	character.prompt_changed.connect(func(t: String): prompt_label.text = t)
	if not GameState.flags.get("intro_seen", false):
		_show_intro.call_deferred()
	else:
		_show_help_first_time.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if not ui_open and not SceneManager.busy and event.is_action_pressed("inventario"):
		get_viewport().set_input_as_handled()
		open_transfer(GameState.backpack, "Mochila", GameState.hold, "Bodega de la nave")
	elif not ui_open and not SceneManager.busy and event.is_action_pressed("accion_en_bloque"):
		get_viewport().set_input_as_handled()
		bulk_action()


## Tecla F: trabaja todas las parcelas a la vez, si estás junto al huerto.
func bulk_action() -> void:
	var near := false
	for plot: Node3D in get_tree().get_nodes_in_group("plots"):
		if plot.global_position.distance_to(character.global_position) <= BULK_REACH:
			near = true
			break
	if not near:
		show_warning("Acércate al huerto para trabajar todas las parcelas a la vez")
		return
	var text := GameState.bulk_farm(character.tool, character.selected_seed, _bulk_rng)
	for plot in get_tree().get_nodes_in_group("plots"):
		plot.refresh()
	show_warning(text, 3.0)


func _exit_tree() -> void:
	if GameState.location_provider == Callable(self, "_capture_location"):
		GameState.location_provider = Callable()


func _process(delta: float) -> void:
	var clock := GameState.clock
	stats.text = "%s · DÍA %d · %s\nCRÉDITOS  %d\nMOCHILA  %d / %d" % [
		GameState.player_name, clock.day, clock.time_string(), GameState.credits,
		GameState.backpack.total(), GameState.backpack.capacity]
	var ready := GameState.ready_text()
	if ready != "":
		stats.text += "\n" + ready
	bar.show_slots(character.slot_labels(), character.selected_slot())
	# Luz del día.
	var d := clock.daylight()
	sun.light_energy = lerpf(0.05, 1.3, d)
	sun.light_color = Color(1.0, 0.6, 0.4).lerp(Color(1.0, 0.96, 0.88), d)
	environment.ambient_light_energy = lerpf(0.12, 0.45, d)
	_warning_time -= delta
	if _warning_time <= 0.0:
		warning_label.text = ""


func show_warning(text: String, seconds := 2.0) -> void:
	warning_label.text = text
	_warning_time = seconds


func sleep_in_bed() -> void:
	if SceneManager.busy:
		return
	character.controls_enabled = false
	GameState.sleep()
	await SceneManager.flash_message("Buenas noches, %s…\n\nDía %d" % [GameState.player_name, GameState.clock.day])
	if not ui_open:
		character.controls_enabled = true


func take_off() -> void:
	if SceneManager.busy:
		return
	character.controls_enabled = false
	GameState.arrival = "base"
	GameState.location = "space"
	SceneManager.go_to(SceneManager.SPACE)


func open_storage() -> void:
	open_transfer(GameState.backpack, "Mochila", GameState.storage, "Almacén")


func open_transfer(left: Inventory, left_name: String, right: Inventory, right_name: String) -> void:
	var ui = TransferUI.instantiate()
	_open_modal(ui)
	ui.open(left, left_name, right, right_name)


func open_factory() -> void:
	var ui = FactoryUI.instantiate()
	_open_modal(ui)
	ui.open()


func show_dialog(title: String, text: String) -> Node:
	var ui = DialogUI.instantiate()
	_open_modal(ui)
	ui.show_text(title, text)
	return ui


func _open_modal(ui: Control) -> void:
	ui_open = true
	character.controls_enabled = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$HUD.add_child(ui)
	ui.closed.connect(_on_modal_closed)


func _on_modal_closed() -> void:
	ui_open = false
	character.controls_enabled = true


func _show_intro() -> void:
	var ui := show_dialog(INTRO_TITLE, INTRO_TEXT % GameState.player_name)
	ui.closed.connect(func():
		GameState.flags["intro_seen"] = true
		_show_help_first_time.call_deferred())


## La primera vez en la base se muestran los controles a pie.
func _show_help_first_time() -> void:
	if GameState.flags.get("help_seen_base", false):
		return
	GameState.flags["help_seen_base"] = true
	ControlsHelp.open("base")


func try_repair() -> void:
	if GameState.flags.get("base_repaired", false):
		return
	if GameState.repair_base():
		get_tree().call_group("plots", "refresh")
		SceneManager.flash_message("¡Base reparada!\n\nTodo el huerto está disponible y el almacén es más grande.")
	else:
		show_warning("Necesitas %d placas de metal (fabrícalas con hierro)" % GameState.REPAIR_PLATES)


func _capture_location() -> void:
	GameState.location = "base"


func _on_passed_out() -> void:
	SceneManager.flash_message("Caes rendido de agotamiento…\nHas perdido algunos créditos.")
