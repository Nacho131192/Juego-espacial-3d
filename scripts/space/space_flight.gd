extends Node3D
## Base de toda escena de espacio (Brasa y los sistemas genéricos):
## nave del jugador, HUD, atraque, dormir, desmayo y muerte.
## Cada escena implementa spawn_point() y build_content().

const PlayerScript := preload("res://scripts/player.gd")
const SystemPanel := preload("res://scripts/ui/system_panel.gd")
const ShipPanel := preload("res://scripts/ui/ship_panel.gd")
const GalaxyMap := preload("res://scripts/ui/galaxy_map.gd")
## Sin enemigos a esta distancia se puede saltar o pedir remolque (alcance de persecución pirata).
const SAFE_JUMP_RADIUS := 300.0

## Sin enemigos a esta distancia se puede dormir en la nave.
const SAFE_SLEEP_RADIUS := 150.0

var _current_zone: Area3D = null
var _sleeping := false

## Supercrucero: destino elegido (nodo del grupo "destinations"), estado y velocidad.
var sc_target: Node3D = null
var supercruising := false
var sc_speed := 0.0
var _sc_overcharged := false
var _sc_hull := 0
## Destinos junto a los que ya estabas al activar el supercrucero: no lo cortan.
var _sc_ignore: Array = []
var _panel: Control = null
var _recharging := false

@onready var player: PlayerScript = $Player
@onready var hud = $HUD
@onready var overlay = $HUD/Overlay


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	build_content()

	player.global_transform = spawn_point()
	player.snap_camera()
	GameState.arrival = ""
	GameState.location = "space"
	GameState.station_id = ""

	hud.player = player
	overlay.player = player
	for zone in get_tree().get_nodes_in_group("dock_zones"):
		zone.player_inside.connect(_on_zone)
	player.died.connect(_on_player_died)
	GameState.passed_out.connect(_on_passed_out)
	GameState.hull_changed.connect(_on_hull_changed)
	GameState.location_provider = _capture_location
	if not GameState.flags.get("help_seen_space", false):
		GameState.flags["help_seen_space"] = true
		ControlsHelp.open.call_deferred("space")


func _exit_tree() -> void:
	if GameState.location_provider == Callable(self, "_capture_location"):
		GameState.location_provider = Callable()


## Dónde aparece la nave al entrar en la escena. Cada escena lo implementa.
func spawn_point() -> Transform3D:
	return Transform3D.IDENTITY


## Crea asteroides, piratas y demás contenido. Cada escena lo implementa.
func build_content() -> void:
	pass


## Registra un pirata: al destruirlo cuenta como derribado hoy en este sistema.
func add_pirate(e: Node3D) -> void:
	e.destroyed.connect(func(_points, _where): GameState.record_pirate_down())
	get_node("Enemies").add_child(e)


func enemies_near(pos: Vector3, radius: float) -> bool:
	for e in get_tree().get_nodes_in_group("enemies"):
		if not e.is_queued_for_deletion() and (e as Node3D).global_position.distance_to(pos) < radius:
			return true
	return false


func _physics_process(delta: float) -> void:
	if not player.alive or SceneManager.busy or _sleeping:
		return
	if supercruising:
		supercruise_step(delta, Input.is_action_pressed("turbo"))
	if _panel != null and is_instance_valid(_panel):
		return
	if Input.is_action_just_pressed("interactuar"):
		do_action()
	if Input.is_action_just_pressed("supercrucero"):
		var why := toggle_supercruise()
		if why != "":
			hud.show_warning(why)
	if Input.is_action_just_pressed("panel_sistema"):
		open_system_panel()
	if Input.is_action_just_pressed("mapa_galactico"):
		open_galaxy_map()
	if Input.is_action_just_pressed("panel_nave"):
		open_ship_panel()
	if Input.is_action_just_pressed("potencia"):
		var mode := GameState.cycle_power()
		hud.show_warning("Potencia: %s" % GameState.POWER_NAMES[mode])


func _process(delta: float) -> void:
	if GameState.running and player.alive and not SceneManager.busy:
		var added := recharge_tick(delta * GameClock.DAY_LENGTH / GameClock.REAL_SECONDS_PER_DAY)
		if added > 0:
			hud.show_warning("+%d célula de energía (recarga junto a la estrella)" % added)


# ---------------------------------------------------------------- Estrella y salto

## ¿Tiene este sistema una estrella física? (Brasa no: no se puede recargar allí.)
func has_star() -> bool:
	return false


func star_position() -> Vector3:
	return Vector3.ZERO


## Distancia al centro de la estrella a la que se recarga.
func recharge_radius() -> float:
	return 0.0


## Recarga gratis si estás cerca de una estrella que lo permite. Devuelve las células añadidas.
func recharge_tick(game_minutes: float) -> int:
	_recharging = has_star() and GameState.galaxy.can_recharge(GameState.system_id) \
		and player.global_position.distance_to(star_position()) < recharge_radius() \
		and GameState.hold.free_space() > 0
	if not _recharging:
		return 0
	return GameState.add_recharge(game_minutes)


## "" si se puede saltar ya a ese sistema; si no, el motivo.
func can_start_jump(id: String) -> String:
	if SceneManager.busy or _sleeping or not player.alive:
		return "Ahora no puedes saltar"
	if id == GameState.system_id or GameState.content.system(id) == null:
		return "Ya estás aquí"
	if GameState.galaxy.distance(GameState.system_id, id) > GameState.current_range():
		return "Fuera de alcance"
	if GameState.cells() < GameState.galaxy.jump_cost(GameState.system_id, id):
		return "No tienes células suficientes"
	if enemies_near(player.global_position, SAFE_JUMP_RADIUS):
		return "Hay enemigos cerca"
	return ""


func start_jump(id: String) -> bool:
	var why := can_start_jump(id)
	if why != "":
		hud.show_warning(why)
		return false
	prepare_for_transit()
	SceneManager.jump_to(id)
	return true


func start_tow() -> bool:
	if SceneManager.busy or _sleeping or GameState.tow_route().is_empty():
		return false
	if enemies_near(player.global_position, SAFE_JUMP_RADIUS):
		hud.show_warning("Hay enemigos cerca: el remolque no se acerca")
		return false
	prepare_for_transit()
	SceneManager.tow()
	return true


## Antes del túnel o del remolque: nave quieta, sin controles e invulnerable.
func prepare_for_transit() -> void:
	drop_supercruise()
	player.controls_enabled = false
	player.in_transit = true
	_stop_ship()


func open_galaxy_map() -> Control:
	if _panel != null and is_instance_valid(_panel):
		return _panel
	_panel = GalaxyMap.new()
	_open_panel()
	return _panel


## Con un panel abierto la nave sigue su rumbo, pero no responde a teclas ni clics.
func _open_panel() -> void:
	_panel.flight = self
	player.controls_enabled = false
	_panel.closed.connect(_on_panel_closed)
	hud.add_child(_panel)


func _on_panel_closed() -> void:
	if player.alive and not supercruising and not _sleeping and not player.in_transit and not SceneManager.busy:
		player.controls_enabled = true


# ---------------------------------------------------------------- Supercrucero

func select_target(dest: Node3D) -> void:
	sc_target = dest


## Activa o corta el supercrucero. Devuelve "" si se pudo, o el motivo.
func toggle_supercruise() -> String:
	if supercruising:
		drop_supercruise()
		return ""
	if sc_target == null or not is_instance_valid(sc_target):
		return "Elige un destino en el panel (N)"
	if not Supercruise.can_engage(player.global_position, _surface_point(sc_target)):
		return "Demasiado cerca del destino"
	supercruising = true
	sc_speed = player.speed
	_sc_overcharged = false
	_sc_hull = GameState.hull
	_sc_ignore = []
	for d in get_tree().get_nodes_in_group("destinations"):
		if d != sc_target and player.global_position.distance_to(_surface_point(d)) <= Supercruise.DROP_DISTANCE:
			_sc_ignore.append(d)
	player.controls_enabled = false
	player.throttle = 0.0
	return ""


## Avanza el supercrucero: orienta la nave, la mueve y la corta al llegar.
func supercruise_step(delta: float, overcharge: bool) -> void:
	if not supercruising:
		return
	if overcharge:
		_sc_overcharged = true
	var pos := player.global_position
	var goal := _surface_point(sc_target)
	var dir := (goal - pos).normalized()
	sc_speed = Supercruise.speed_after(sc_speed, delta, overcharge)
	var step := minf(sc_speed * delta, maxf(pos.distance_to(goal) - Supercruise.DROP_DISTANCE, 0.0))
	player.global_basis = Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.99 else Vector3.FORWARD)
	player.global_position = pos + dir * step
	player.velocity = Vector3.ZERO
	player.speed = 0.0
	var others: Array = []
	for d in get_tree().get_nodes_in_group("destinations"):
		if d != sc_target and is_instance_valid(d) and not d in _sc_ignore:
			others.append(_surface_point(d))
	if Supercruise.should_drop(player.global_position, goal, others):
		drop_supercruise()


func drop_supercruise() -> void:
	if not supercruising:
		return
	supercruising = false
	sc_speed = 0.0
	player.speed = player.cruise_speed
	player.throttle = player.cruise_speed
	player.controls_enabled = true
	if _sc_overcharged:
		player.overheat = Supercruise.OVERHEAT_SECONDS
	_sc_overcharged = false


## Punto de la superficie del destino más cercano a la nave (el centro si no tiene radio).
func _surface_point(dest: Node3D) -> Vector3:
	var center := dest.global_position
	var radius := float(dest.get("radius")) if dest.get("radius") != null else 0.0
	if radius <= 0.0:
		return center
	var away := player.global_position - center
	if away.length() < 0.001:
		return center
	return center + away.normalized() * radius


## Texto del HUD sobre el supercrucero ("" si no hay nada que decir).
func hud_supercruise_text() -> String:
	if supercruising:
		var goal := _surface_point(sc_target)
		var secs := Supercruise.eta(player.global_position, goal, maxf(sc_speed, 1.0))
		return "SUPERCRUCERO → %s · %d s%s" % [str(sc_target.get("label")), ceili(secs),
			"  · SOBRECARGA" if _sc_overcharged else ""]
	if player.overheat > 0.0:
		return "SOBRECALENTADO %d s: sin turbo ni disparo" % ceili(player.overheat)
	if _recharging:
		return "RECARGANDO CÉLULAS junto a la estrella (%d%%)" % int(GameState.recharge_minutes / GameState.RECHARGE_MINUTES_PER_CELL * 100.0)
	if sc_target != null and is_instance_valid(sc_target):
		return "Destino: %s · J: supercrucero" % str(sc_target.get("label"))
	return ""


func _on_hull_changed(value: int, _max_value: int) -> void:
	if supercruising and value < _sc_hull:
		drop_supercruise()


func open_system_panel() -> Control:
	if _panel != null and is_instance_valid(_panel):
		return _panel
	_panel = SystemPanel.new()
	_open_panel()
	return _panel


func open_ship_panel() -> Control:
	if _panel != null and is_instance_valid(_panel):
		return _panel
	_panel = ShipPanel.new()
	_open_panel()
	return _panel


## Tecla E: atracar o aterrizar si hay dónde; si no, dormir si está elegido.
func do_action() -> void:
	if _current_zone != null:
		_dock(_current_zone)
	elif player.slot == player.sleep_slot():
		_try_sleep()


func _dock(zone: Area3D) -> void:
	player.controls_enabled = false
	if zone.destination == "base":
		GameState.location = "base"
		SceneManager.go_to(SceneManager.BASE)
	else:
		GameState.location = "space"
		GameState.ship_position = zone.exit_point
		GameState.station_id = zone.station_id
		SceneManager.go_to(SceneManager.STATION)


func _try_sleep() -> void:
	if enemies_near(player.global_position, SAFE_SLEEP_RADIUS):
		hud.show_warning("Hay enemigos cerca: no puedes dormir")
		return
	drop_supercruise()
	_sleeping = true
	player.select_last_laser()
	_stop_ship()
	player.controls_enabled = false
	GameState.sleep()
	await SceneManager.flash_message("Duermes en la cabina de tu nave…\n\nDía %d" % GameState.clock.day,
		2.5, GameState.night_report, "luna")
	player.controls_enabled = true
	_sleeping = false


func _capture_location() -> void:
	GameState.location = "space"
	if player.in_transit:
		# En pleno salto o remolque la posición es la del sistema anterior:
		# se guarda la llegada (GameState.arrival) y no la posición.
		GameState.ship_position = Vector3.ZERO
		return
	GameState.ship_position = player.global_position


func _on_zone(zone: Area3D, inside: bool) -> void:
	if inside:
		_current_zone = zone
		hud.show_prompt(zone.prompt())
	elif _current_zone == zone:
		_current_zone = null
		hud.show_prompt("")


func _on_passed_out() -> void:
	drop_supercruise()
	_stop_ship()
	player.controls_enabled = false
	await SceneManager.flash_message("Te has quedado dormido de agotamiento en tu nave.\nHas perdido algunos créditos.")
	if player.alive:
		player.controls_enabled = true


## Detiene la nave (al dormir o desmayarse no debe seguir volando a ciegas).
func _stop_ship() -> void:
	player.speed = 0.0
	player.throttle = 0.0
	player.velocity = Vector3.ZERO


func _on_player_died() -> void:
	GameState.ship_destroyed()
	await get_tree().create_timer(1.5).timeout
	SceneManager.go_to(SceneManager.BASE,
		"Tu nave ha sido destruida.\nTe remolcan hasta tu base: pierdes la carga y pagas la reparación.")
