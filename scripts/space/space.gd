extends Node3D
## El sistema solar: tu base, la estación, el cinturón de asteroides
## y la zona peligrosa con piratas y cristal.

const AsteroidScene := preload("res://scenes/asteroid.tscn")
const EnemyScene := preload("res://scenes/enemy.tscn")
const PlayerScript := preload("res://scripts/player.gd")

const BELT_CENTER := Vector3(-900, 0, -900)
const BELT_SIZE := Vector3(600, 150, 600)
const BELT_COUNT := 120
const DANGER_CENTER := Vector3(1500, 0, 1200)
const DANGER_RADIUS := 350.0
const DANGER_COUNT := 40
const PIRATE_COUNT := 4
## Sin enemigos a esta distancia se puede dormir en la nave.
const SAFE_SLEEP_RADIUS := 150.0

var _current_zone: Area3D = null
var _sleeping := false

@onready var player: PlayerScript = $Player
@onready var asteroids: Node3D = $Asteroids
@onready var enemies: Node3D = $Enemies
@onready var sky_anchor: Node3D = $SkyAnchor
@onready var hud = $HUD
@onready var overlay = $HUD/Overlay
@onready var base_zone: Area3D = $BasePlanetoid/DockZone
@onready var station_zone: Area3D = $Station/DockZone


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_spawn_asteroids()
	_spawn_pirates()

	player.global_transform = spawn_point()
	player.snap_camera()
	GameState.arrival = ""
	GameState.location = "space"

	hud.player = player
	overlay.player = player
	for zone in get_tree().get_nodes_in_group("dock_zones"):
		zone.player_inside.connect(_on_zone)
	player.died.connect(_on_player_died)
	GameState.passed_out.connect(_on_passed_out)
	GameState.location_provider = _capture_location
	if not GameState.flags.get("help_seen_space", false):
		GameState.flags["help_seen_space"] = true
		ControlsHelp.open.call_deferred("space")


func _exit_tree() -> void:
	if GameState.location_provider == Callable(self, "_capture_location"):
		GameState.location_provider = Callable()


## Dónde aparece la nave al entrar en el espacio.
func spawn_point() -> Transform3D:
	var pos := GameState.ship_position
	match GameState.arrival:
		"base":
			pos = base_zone.exit_point
		"station":
			pos = station_zone.exit_point
		_:
			if pos == Vector3.ZERO:
				pos = base_zone.exit_point
	var look := station_zone.global_position
	if GameState.arrival == "station":
		# Al desatracar, la nave sale mirando lejos de la estación.
		look = pos + (pos - station_zone.global_position)
	if look.is_equal_approx(pos):
		look = pos + Vector3.FORWARD
	return Transform3D(Basis.looking_at(look - pos, Vector3.UP), pos)


func enemies_near(pos: Vector3, radius: float) -> bool:
	for e in get_tree().get_nodes_in_group("enemies"):
		if not e.is_queued_for_deletion() and (e as Node3D).global_position.distance_to(pos) < radius:
			return true
	return false


func _physics_process(_delta: float) -> void:
	# Estrellas y planeta lejano siguen a la cámara: parecen infinitamente lejos.
	sky_anchor.global_position = player.camera.global_position

	if not player.alive or SceneManager.busy or _sleeping:
		return
	if Input.is_action_just_pressed("interactuar"):
		do_action()


## Tecla E: atracar o aterrizar si hay dónde; si no, dormir si está elegido.
func do_action() -> void:
	if _current_zone != null:
		_dock(_current_zone)
	elif player.slot == player.SLEEP_SLOT:
		_try_sleep()


func _dock(zone: Area3D) -> void:
	player.controls_enabled = false
	if zone.destination == "base":
		GameState.location = "base"
		SceneManager.go_to(SceneManager.BASE)
	else:
		GameState.location = "space"
		GameState.ship_position = zone.exit_point
		SceneManager.go_to(SceneManager.STATION)


func _try_sleep() -> void:
	if enemies_near(player.global_position, SAFE_SLEEP_RADIUS):
		hud.show_warning("Hay enemigos cerca: no puedes dormir")
		return
	_sleeping = true
	player.select_last_laser()
	_stop_ship()
	player.controls_enabled = false
	GameState.sleep()
	await SceneManager.flash_message("Duermes en la cabina de tu nave…\n\nDía %d" % GameState.clock.day)
	player.controls_enabled = true
	_sleeping = false


func _capture_location() -> void:
	GameState.location = "space"
	GameState.ship_position = player.global_position


func _on_zone(zone: Area3D, inside: bool) -> void:
	if inside:
		_current_zone = zone
		hud.show_prompt(zone.prompt())
	elif _current_zone == zone:
		_current_zone = null
		hud.show_prompt("")


func _on_passed_out() -> void:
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


# ---------------------------------------------------------------- Contenido

func _spawn_asteroids() -> void:
	for i in BELT_COUNT:
		var p := BELT_CENTER + Vector3(randf_range(-0.5, 0.5) * BELT_SIZE.x,
			randf_range(-0.5, 0.5) * BELT_SIZE.y, randf_range(-0.5, 0.5) * BELT_SIZE.z)
		_add_asteroid(p, false)
	for i in DANGER_COUNT:
		var dir := Vector3(randfn(0, 1), randfn(0, 0.4), randfn(0, 1)).normalized()
		_add_asteroid(DANGER_CENTER + dir * randf_range(30.0, DANGER_RADIUS), true)


func _add_asteroid(pos: Vector3, crystal: bool) -> void:
	var a = AsteroidScene.instantiate()
	a.radius = randf_range(2.0, 6.0) if randf() < 0.85 else randf_range(8.0, 14.0)
	a.has_crystal = crystal
	a.position = pos
	asteroids.add_child(a)


func _spawn_pirates() -> void:
	for i in PIRATE_COUNT:
		var e = EnemyScene.instantiate()
		var angle := TAU * i / PIRATE_COUNT
		var pos := DANGER_CENTER + Vector3(cos(angle), 0, sin(angle)) * 200.0
		e.home = DANGER_CENTER
		e.target = player
		e.transform = Transform3D(Basis.looking_at(DANGER_CENTER - pos + Vector3(0, 0.01, 0)), pos)
		enemies.add_child(e)
