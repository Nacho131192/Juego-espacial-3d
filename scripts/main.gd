extends Node3D
## Escena principal: crea el campo de asteroides, las estrellas, las oleadas
## de enemigos y actualiza el HUD.

const AsteroidScene := preload("res://scenes/asteroid.tscn")
const EnemyScene := preload("res://scenes/enemy.tscn")
const PlayerScript := preload("res://scripts/player.gd")

@export var asteroid_count := 140
## Radio (alrededor del jugador) en el que siempre hay asteroides.
@export var field_radius := 450.0
@export var star_count := 3000
@export var heal_per_wave := 25

var score := 0
var wave := 0
var game_over := false

var _wave_pending := false
var _recycle_timer := 0.0
var _message_id := 0

@onready var player: PlayerScript = $Player
@onready var asteroids: Node3D = $Asteroids
@onready var enemies: Node3D = $Enemies
@onready var sky_anchor: Node3D = $SkyAnchor
@onready var stats_label: Label = $HUD/Stats
@onready var health_bar: ProgressBar = $HUD/HealthBar
@onready var message: Label = $HUD/Message
@onready var overlay = $HUD/Overlay


func _ready() -> void:
	_create_stars()
	for i in asteroid_count:
		_spawn_asteroid(_random_point_in_field())

	player.health_changed.connect(_on_player_health_changed)
	player.died.connect(_on_player_died)
	health_bar.max_value = player.max_health
	health_bar.value = player.health
	overlay.player = player

	_start_next_wave()


func _physics_process(delta: float) -> void:
	# Las estrellas y el planeta siguen a la cámara: parecen infinitamente lejos.
	sky_anchor.global_position = player.camera.global_position

	_recycle_timer -= delta
	if _recycle_timer <= 0.0:
		_recycle_timer = 0.5
		_recycle_asteroids()


func _process(_delta: float) -> void:
	stats_label.text = "PUNTOS     %d\nOLEADA     %d\nENEMIGOS   %d\nVELOCIDAD  %d" % [
		score, wave, _alive_enemies().size(), int(player.velocity.length())]
	if game_over and Input.is_action_just_pressed("reiniciar"):
		get_tree().reload_current_scene()


# ---------------------------------------------------------------- Oleadas

func _start_next_wave() -> void:
	wave += 1
	_show_message("OLEADA %d" % wave, 2.0)
	var count := 1 + wave * 2
	for i in count:
		var enemy = EnemyScene.instantiate()
		var dir := Vector3(randf_range(-1, 1), randf_range(-0.5, 0.5), randf_range(-1, 1)).normalized()
		var pos := player.global_position + dir * randf_range(220.0, 320.0)
		enemy.target = player
		enemy.max_speed += wave * 1.5
		enemy.transform = Transform3D(Basis.looking_at(player.global_position - pos), pos)
		enemy.destroyed.connect(_on_enemy_destroyed)
		enemies.add_child(enemy)
	_wave_pending = false


func _alive_enemies() -> Array:
	return get_tree().get_nodes_in_group("enemies").filter(
		func(e: Node) -> bool: return not e.is_queued_for_deletion())


func _on_enemy_destroyed(points: int, _where: Vector3) -> void:
	score += points
	_check_wave_cleared.call_deferred()


func _check_wave_cleared() -> void:
	if game_over or _wave_pending or not _alive_enemies().is_empty():
		return
	_wave_pending = true
	_show_message("¡OLEADA SUPERADA!", 2.5)
	await get_tree().create_timer(3.0).timeout
	if game_over:
		return
	player.heal(heal_per_wave)
	_start_next_wave()


# ---------------------------------------------------------------- Asteroides

func _spawn_asteroid(pos: Vector3) -> void:
	var asteroid = AsteroidScene.instantiate()
	asteroid.radius = randf_range(2.0, 6.0) if randf() < 0.8 else randf_range(8.0, 16.0)
	asteroid.position = pos
	asteroid.destroyed.connect(_on_asteroid_destroyed)
	asteroids.add_child(asteroid)


func _on_asteroid_destroyed(points: int, _where: Vector3) -> void:
	score += points


func _random_point_in_field() -> Vector3:
	while true:
		var p := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * field_radius
		if p.length() <= field_radius and p.distance_to(player.global_position) > 40.0:
			return p
	return Vector3.ZERO


## Punto lejano, preferentemente por delante del jugador.
func _point_ahead() -> Vector3:
	var forward := -player.global_basis.z
	var rnd := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized()
	var dir := (rnd + forward * 0.8).normalized()
	return player.global_position + dir * randf_range(field_radius * 0.75, field_radius * 0.95)


## Mueve los asteroides que quedaron muy atrás para que el campo no se acabe nunca.
func _recycle_asteroids() -> void:
	var center := player.global_position
	for node in asteroids.get_children():
		var asteroid := node as Node3D
		if asteroid.global_position.distance_to(center) > field_radius:
			asteroid.global_position = _point_ahead()
			asteroid.reset_physics_interpolation()
	var missing := asteroid_count - asteroids.get_child_count()
	for i in missing:
		_spawn_asteroid(_point_ahead())


# ---------------------------------------------------------------- Cielo

func _create_stars() -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true

	var star_mesh := SphereMesh.new()
	star_mesh.radius = 1.0
	star_mesh.height = 2.0
	star_mesh.radial_segments = 4
	star_mesh.rings = 2
	star_mesh.material = mat

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = star_mesh
	mm.instance_count = star_count
	for i in star_count:
		var dir := Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized()
		var s := randf_range(5.0, 12.0)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s), dir * 5000.0))
		var roll := randf()
		var tint := Color(0.8, 0.85, 1.0)
		if roll > 0.9:
			tint = Color(1.0, 0.6, 0.5)
		elif roll > 0.6:
			tint = Color(1.0, 0.9, 0.7)
		var b := randf_range(0.4, 1.0)
		mm.set_instance_color(i, Color(tint.r * b, tint.g * b, tint.b * b))

	var stars := MultiMeshInstance3D.new()
	stars.name = "Stars"
	stars.multimesh = mm
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky_anchor.add_child(stars)


# ---------------------------------------------------------------- HUD

func _on_player_health_changed(value: int, max_value: int) -> void:
	health_bar.max_value = max_value
	health_bar.value = value


func _on_player_died() -> void:
	game_over = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_show_message("GAME OVER\nPuntos: %d   ·   Oleada: %d\n\nPulsa ENTER para reiniciar" % [score, wave], 0.0)


## Muestra un texto en el centro. Con duration 0 se queda fijo.
func _show_message(text: String, duration: float) -> void:
	_message_id += 1
	var id := _message_id
	message.text = text
	if duration > 0.0:
		await get_tree().create_timer(duration).timeout
		if id == _message_id:
			message.text = ""
