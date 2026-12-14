extends "res://scripts/space/space_flight.gd"
## Brasa, el sistema de inicio: tu base, la estación, el cinturón de asteroides
## y la zona peligrosa con piratas y cristal. Conserva su disposición de la Etapa 1.

const AsteroidScene := preload("res://scenes/asteroid.tscn")
const EnemyScene := preload("res://scenes/enemy.tscn")

const BELT_CENTER := Vector3(-900, 0, -900)
const BELT_SIZE := Vector3(600, 150, 600)
const BELT_COUNT := 120
const DANGER_CENTER := Vector3(1500, 0, 1200)
const DANGER_RADIUS := 350.0
const DANGER_COUNT := 40
const PIRATE_COUNT := 4
## Parte de los asteroides del cinturón que llevan cobre.
const BELT_COPPER_CHANCE := 0.25

@onready var asteroids: Node3D = $Asteroids
@onready var enemies: Node3D = $Enemies
@onready var sky_anchor: Node3D = $SkyAnchor
@onready var base_zone: Area3D = $BasePlanetoid/DockZone
@onready var station_zone: Area3D = $Station/DockZone


## Dónde aparece la nave al entrar en el espacio.
func spawn_point() -> Transform3D:
	var pos := GameState.ship_position
	match GameState.arrival:
		"base", "jump":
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


func _physics_process(delta: float) -> void:
	# Estrellas y planeta lejano siguen a la cámara: parecen infinitamente lejos.
	sky_anchor.global_position = player.camera.global_position
	super(delta)


func build_content() -> void:
	for i in BELT_COUNT:
		var p := BELT_CENTER + Vector3(randf_range(-0.5, 0.5) * BELT_SIZE.x,
			randf_range(-0.5, 0.5) * BELT_SIZE.y, randf_range(-0.5, 0.5) * BELT_SIZE.z)
		_add_asteroid(p, "cobre", randf() < BELT_COPPER_CHANCE)
	for i in DANGER_COUNT:
		var dir := Vector3(randfn(0, 1), randfn(0, 0.4), randfn(0, 1)).normalized()
		_add_asteroid(DANGER_CENTER + dir * randf_range(30.0, DANGER_RADIUS), "cristal", true)
	_spawn_pirates()


func _add_asteroid(pos: Vector3, rare: String, with_rare: bool) -> void:
	var a = AsteroidScene.instantiate()
	a.radius = randf_range(2.0, 6.0) if randf() < 0.85 else randf_range(8.0, 14.0)
	a.rare_id = rare
	a.has_rare = with_rare
	a.position = pos
	asteroids.add_child(a)


## Solo vuelven los piratas que no derribaste hoy.
func _spawn_pirates() -> void:
	for i in GameState.pirates_alive(PIRATE_COUNT):
		var e = EnemyScene.instantiate()
		var angle := TAU * i / PIRATE_COUNT
		var pos := DANGER_CENTER + Vector3(cos(angle), 0, sin(angle)) * 200.0
		e.home = DANGER_CENTER
		e.target = player
		e.transform = Transform3D(Basis.looking_at(DANGER_CENTER - pos + Vector3(0, 0.01, 0)), pos)
		add_pirate(e)
