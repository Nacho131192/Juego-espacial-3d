extends Node3D
## Tu base: huerto, fábrica, almacén, cama y nave aterrizada.

const PlotScene := preload("res://scenes/base/plot.tscn")
const TransferUI := preload("res://scenes/ui/transfer_ui.tscn")
const FactoryUI := preload("res://scenes/ui/factory_ui.tscn")
const DialogUI := preload("res://scenes/ui/dialog_ui.tscn")
const HangarPanel := preload("res://scripts/ui/hangar_panel.gd")

const INTRO_EYEBROW := "Una carta para ti"
const INTRO_TITLE := "Del tío Orvan"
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
var _hangar: Control
var bar: ActionBar
var _warning_time := 0.0
## Distancia máxima a una parcela para usar la acción en bloque (tecla F).
const BULK_REACH := 14.0
var _bulk_rng := RandomNumberGenerator.new()

@onready var character = $Character
@onready var sun: DirectionalLight3D = $Sun
@onready var environment: Environment = $WorldEnvironment.environment
@onready var farm_root: Node3D = $Farm
## HUD en estilo C (se monta en _build_hud).
var status_plate: PanelContainer
var stats: Label
var day_bar: UiStyle.FillBar
var name_label: Label
var credits_label: Label
var backpack_label: Label
var ready_plate: PanelContainer
var ready_label: Label
var action_chip: PanelContainer
var prompt_label: Label
var warning_plate: PanelContainer
var warning_label: Label
var key_chips: Control


func _ready() -> void:
	add_to_group("base_scene")
	_apply_new_look()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameState.location = "base"
	GameState.location_provider = _capture_location
	GameState.passed_out.connect(_on_passed_out)
	for i in GameState.farm.TOTAL_PLOTS:
		var plot = PlotScene.instantiate()
		plot.index = i
		plot.position = Vector3((i % PLOTS_PER_ROW) * PLOT_SPACING, 0, (i / PLOTS_PER_ROW) * PLOT_SPACING)
		farm_root.add_child(plot)
	_build_hud()
	character.prompt_changed.connect(func(t: String): HudKit.set_action(action_chip, t))
	if not GameState.flags.get("intro_seen", false):
		_show_intro.call_deferred()
	else:
		_show_help_first_time.call_deferred()


## Aspecto de la base (guía de estilo): oculta lo visual antiguo de la escena y monta
## la isla y el decorado por código. Lo que se usa sigue en su sitio.
func _apply_new_look() -> void:
	for path in ["Ground/Mesh", "Pad", "PadRing", "Stars", "Planet", "Habitat/Floor", "Habitat/Roof",
			"Habitat/Pillar1", "Habitat/Pillar2", "Habitat/Pillar3", "Habitat/Pillar4", "Habitat/Lamp",
			"FactoryMachine/Mesh", "FactoryMachine/Chimney", "StorageChest/Mesh", "Bed/Mesh", "Bed/Pillow",
			"RepairConsole/Mesh", "RepairConsole/Screen"]:
		var node := get_node_or_null(path)
		if node != null:
			node.visible = false
	for i in range(1, 5):
		var shape := get_node_or_null("Habitat/PillarShape%d" % i) as CollisionShape3D
		if shape != null:
			shape.disabled = true
	BaseScenery.build(self)
	BaseScenery.setup_sky(self, environment)
	var machine := BaseModels.machine()
	machine.scale = Vector3.ONE * 1.25
	$FactoryMachine.add_child(machine)
	$StorageChest.add_child(BaseModels.storage_box())
	$Bed.add_child(BaseModels.bed())
	$RepairConsole.add_child(BaseModels.console())
	sun.directional_shadow_max_distance = 140.0


func _physics_process(_delta: float) -> void:
	keep_on_island()


## El personaje no puede salir andando de la isla.
func keep_on_island() -> void:
	var pos: Vector3 = character.global_position
	var inside := BaseScenery.clamp_to_island(pos)
	if not inside.is_equal_approx(pos):
		character.global_position = inside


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


## Placas de la maqueta 02: estado arriba a la izquierda, «Listo» debajo, aviso arriba
## en el centro, chip de acción, barra de herramientas y chips de teclas.
func _build_hud() -> void:
	var hud := $HUD
	status_plate = HudKit.plate()
	status_plate.position = Vector2(28, 24)
	status_plate.custom_minimum_size.x = 300
	hud.add_child(status_plate)
	var box := HudKit.content(status_plate)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 18)
	box.add_child(top)
	stats = UiStyle.label("", 20, UiStyle.TEXT, true)
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(stats)
	name_label = UiStyle.label(GameState.player_name, 14, UiStyle.LABEL)
	top.add_child(name_label)
	day_bar = UiStyle.bar(0.0, UiStyle.ORANGE, 6) as UiStyle.FillBar
	box.add_child(day_bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	box.add_child(row)
	credits_label = HudKit.stat(row, "Créditos", UiStyle.PEACH)
	backpack_label = HudKit.stat(row, "Mochila")

	ready_plate = PanelContainer.new()
	ready_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rs := UiStyle.accent_plate(Color(UiStyle.WARM, 0.92), UiStyle.GREEN, SIDE_LEFT, 8)
	rs.content_margin_left = 16
	rs.content_margin_right = 16
	ready_plate.add_theme_stylebox_override("panel", rs)
	hud.add_child(ready_plate)
	var rrow := HBoxContainer.new()
	rrow.add_theme_constant_override("separation", 10)
	ready_plate.add_child(rrow)
	rrow.add_child(UiStyle.icon_rect("listo", UiStyle.GREEN, 20))
	ready_label = UiStyle.label("", 15)
	ready_label.add_theme_font_override("font", UiStyle.font(600))
	rrow.add_child(ready_label)
	ready_plate.visible = false

	warning_plate = HudKit.warning_plate()
	warning_label = warning_plate.get_child(0) as Label
	warning_plate.visible = false
	HudKit.notice_layer(self).add_child(warning_plate)
	action_chip = HudKit.action_chip(0.62)
	prompt_label = action_chip.get_child(0).get_node("Text") as Label
	action_chip.visible = false
	hud.add_child(action_chip)
	bar = ActionBar.new()
	hud.add_child(bar)
	key_chips = HudKit.key_row([["F", "todo el huerto"], ["TAB", "bodega"], ["H", "controles"]])
	hud.add_child(key_chips)


## Nombres cortos, iconos y cantidades de la barra de herramientas.
func _update_bar() -> void:
	var seed_id: String = character.selected_seed
	var seed_count := GameState.backpack.count(seed_id) if seed_id != "" else 0
	var seed_name := "Semillas"
	if seed_count > 0:
		var n: String = GameState.content.item(seed_id).display_name.trim_prefix("Semilla de ")
		seed_name = n.left(1).to_upper() + n.substr(1)
	bar.set_icons(["azada", "regadera", "semilla", "abono"] as Array[String],
		[0, 0, seed_count, GameState.backpack.count(Farm.FERTILIZER_ID)] as Array[int],
		[Color.WHITE, UiStyle.BLUE, UiStyle.GREEN, Color("#C9A27A")] as Array[Color])
	bar.show_slots(["Azada", "Regadera", seed_name, "Abono"], character.selected_slot())


func _process(delta: float) -> void:
	var clock := GameState.clock
	stats.text = "Día %d · %s" % [clock.day, clock.time_string()]
	day_bar.fraction = (clock.minute_of_day - GameClock.DAY_START) / float(GameClock.DAY_LENGTH)
	credits_label.text = UiStyle.thousands(GameState.credits)
	backpack_label.text = "%d / %d" % [GameState.backpack.total(), GameState.backpack.capacity]
	var ready := GameState.ready_text()
	ready_label.text = ready
	ready_plate.visible = ready != ""
	ready_plate.position = status_plate.position + Vector2(0, status_plate.size.y + 10)
	_update_bar()
	# Luz del día: clara casi todo el día; más baja y cálida al amanecer y al anochecer, nunca a oscuras.
	var d := clock.daylight()
	sun.light_energy = lerpf(0.5, 1.25, d)
	sun.light_color = Color(1.0, 0.72, 0.5).lerp(Color(1.0, 0.97, 0.9), d)
	environment.ambient_light_energy = lerpf(0.42, 0.62, d)
	_warning_time -= delta
	if _warning_time <= 0.0:
		warning_label.text = ""
	warning_plate.visible = warning_label.text != ""


func show_warning(text: String, seconds := 2.0) -> void:
	warning_label.text = text
	warning_plate.visible = text != ""
	warning_plate.reset_size()
	_warning_time = seconds


func sleep_in_bed() -> void:
	if SceneManager.busy:
		return
	character.controls_enabled = false
	GameState.sleep()
	await SceneManager.flash_message("Buenas noches, %s…\n\nDía %d" % [GameState.player_name, GameState.clock.day],
		2.5, GameState.night_report, "luna")
	if not ui_open:
		character.controls_enabled = true


func take_off() -> void:
	if SceneManager.busy:
		return
	character.controls_enabled = false
	GameState.arrival = "base"
	GameState.location = "space"
	SceneManager.go_to(SceneManager.SPACE)


## Ventana de naves (E junto a la nave posada): elegir con cuál salir y despegar.
func open_hangar() -> Control:
	if _hangar != null and is_instance_valid(_hangar):
		return _hangar
	_hangar = HangarPanel.new()
	_open_modal(_hangar)
	_hangar.take_off_requested.connect(func() -> void:
		_hangar.close()
		take_off())
	return _hangar


func hangar_panel() -> Control:
	return _hangar if _hangar != null and is_instance_valid(_hangar) else null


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


func show_dialog(title: String, text: String, eyebrow := "") -> Node:
	var ui = DialogUI.instantiate()
	_open_modal(ui)
	ui.show_text(title, text, eyebrow)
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
	var ui := show_dialog(INTRO_TITLE, INTRO_TEXT % GameState.player_name, INTRO_EYEBROW)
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
