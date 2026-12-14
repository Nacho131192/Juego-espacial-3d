extends CharacterBody3D
## Nave del jugador: vuelo libre, láser de combate y láser minero.
## El casco vive en GameState para que se conserve entre escenas.

signal died

const BulletScript := preload("res://scripts/bullet.gd")
const ExplosionScript := preload("res://scripts/explosion.gd")

const COMBAT_COLOR := Color(0.35, 1.0, 1.0)
const MINING_COLOR := Color(1.0, 0.55, 0.15)
const SLOT_COUNT := 3
const SLEEP_SLOT := 2

@export_group("Velocidad")
@export var cruise_speed := 30.0
@export var max_speed := 65.0
@export var turbo_speed := 110.0
## Cuánto sube o baja la velocidad por segundo al pulsar ↑/↓.
@export var throttle_rate := 30.0

@export_group("Giro")
@export var pitch_rate := 1.7
@export var yaw_rate := 1.3
@export var roll_rate := 2.8
@export var mouse_sensitivity := 0.05
@export var invert_pitch := false

@export_group("Armas")
@export var fire_interval := 0.11
@export var mining_interval := 0.25
@export var bullet_speed := 180.0
## Ángulo (grados) dentro del cual los disparos se corrigen solos hacia un enemigo.
@export var aim_assist_degrees := 6.0

@export_group("Cámara")
@export var camera_offset := Vector3(0, 2.6, 10.0)
@export var camera_smoothing := 8.0

var alive := true
var speed := 0.0
var throttle := 0.0
## "combat" o "mining".
var laser_mode := "combat"
## Casilla elegida en la barra: 0 láser de combate, 1 láser minero, 2 dormir.
var slot := 0
## Si es false, la nave no responde a los controles (por ejemplo, durante un fundido).
var controls_enabled := true
## Segundos que quedan de sobrecalentamiento (tras una sobrecarga): sin turbo ni disparo.
var overheat := 0.0
## En el túnel de salto o en el remolque: nada puede dañar la nave.
var in_transit := false

var _angular := Vector3.ZERO
var _mouse := Vector2.ZERO
var _fire_cooldown := 0.0
var _invulnerable := 0.0
var _shake := 0.0
var _next_gun := 0

@onready var model: Node3D = $Model
@onready var camera: Camera3D = $Camera3D
@onready var engine_light: OmniLight3D = $Model/EngineLight
@onready var gun_left: Marker3D = $Model/GunLeft
@onready var gun_right: Marker3D = $Model/GunRight
@onready var collision: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	add_to_group("player")
	throttle = cruise_speed
	speed = 0.0
	velocity = Vector3.ZERO
	snap_camera()


## Coloca la cámara detrás de la nave sin animación (tras aparecer o teletransportar).
func snap_camera() -> void:
	camera.global_transform = _camera_target()
	camera.reset_physics_interpolation()
	reset_physics_interpolation()


func _unhandled_input(event: InputEvent) -> void:
	if alive and controls_enabled:
		for i in SLOT_COUNT:
			if event.is_action_pressed("herramienta_%d" % (i + 1)):
				select_slot(i)
				return
		if event.is_action_pressed("barra_anterior"):
			select_slot(slot - 1)
			return
		if event.is_action_pressed("barra_siguiente"):
			select_slot(slot + 1)
			return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_mouse += (event as InputEventMouseMotion).relative
	elif event is InputEventMouseButton and event.is_pressed() and alive:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Con "Dormir" elegido se sigue disparando el último láser.
func select_slot(i: int) -> void:
	slot = wrapi(i, 0, SLOT_COUNT)
	if slot != SLEEP_SLOT:
		laser_mode = "mining" if slot == 1 else "combat"


## Vuelve a la casilla del láser que se estaba usando.
func select_last_laser() -> void:
	select_slot(1 if laser_mode == "mining" else 0)


func _physics_process(delta: float) -> void:
	overheat = maxf(overheat - delta, 0.0)
	if alive:
		_fly(delta)
		if controls_enabled and overheat <= 0.0:
			_shoot(delta)
		_invulnerable = maxf(_invulnerable - delta, 0.0)
	_update_camera(delta)


func _fly(delta: float) -> void:
	var steer := Vector3.ZERO
	var boosting := false
	if controls_enabled:
		if Input.is_action_pressed("acelerar"):
			throttle = minf(throttle + throttle_rate * delta, max_speed)
		if Input.is_action_pressed("frenar"):
			throttle = maxf(throttle - throttle_rate * delta, 0.0)
		boosting = Input.is_action_pressed("turbo") and overheat <= 0.0
		steer = Vector3(
			Input.get_axis("morro_abajo", "morro_arriba"),
			Input.get_axis("girar_derecha", "girar_izquierda"),
			Input.get_axis("alabeo_izquierda", "alabeo_derecha"))
		steer.x = clampf(steer.x - _mouse.y * mouse_sensitivity, -1.0, 1.0)
		steer.y = clampf(steer.y - _mouse.x * mouse_sensitivity, -1.0, 1.0)
		if invert_pitch:
			steer.x = -steer.x
	_mouse = Vector2.ZERO

	var wanted := turbo_speed if boosting else throttle
	speed = lerpf(speed, wanted, 1.0 - exp(-(3.0 if boosting else 2.0) * delta))

	var rates := Vector3(pitch_rate, yaw_rate, roll_rate)
	_angular = _angular.lerp(steer * rates, 1.0 - exp(-6.0 * delta))
	rotate_object_local(Vector3.RIGHT, _angular.x * delta)
	rotate_object_local(Vector3.UP, _angular.y * delta)
	rotate_object_local(Vector3.FORWARD, _angular.z * delta)
	transform.basis = transform.basis.orthonormalized()

	# Inclinación visual del modelo al girar (no afecta al vuelo).
	var k := 1.0 - exp(-5.0 * delta)
	model.rotation.z = lerpf(model.rotation.z, _angular.y * 0.45, k)
	model.rotation.x = lerpf(model.rotation.x, _angular.x * 0.12, k)

	# Movimiento con un poco de inercia.
	var forward := -global_basis.z
	velocity = velocity.lerp(forward * speed, 1.0 - exp(-2.5 * delta))
	var hit := move_and_collide(velocity * delta)
	if hit:
		_crash(hit)

	engine_light.light_energy = 0.8 + speed / 30.0


func _crash(hit: KinematicCollision3D) -> void:
	var other = hit.get_collider()
	var impact := velocity.length()
	global_position += hit.get_normal() * 0.3
	velocity = velocity.bounce(hit.get_normal()) * 0.5
	speed *= 0.3
	if other is Node and other.is_in_group("enemies"):
		other.take_damage(999)
	# Rozar algo a poca velocidad no hace daño (por ejemplo, al aterrizar).
	if _invulnerable <= 0.0 and impact > 12.0:
		take_damage(int(clampf(impact * 0.5, 8.0, 35.0)), "combat", 1.0)


func _shoot(delta: float) -> void:
	_fire_cooldown -= delta
	if _fire_cooldown > 0.0 or not Input.is_action_pressed("disparar"):
		return
	var mining := laser_mode == "mining"
	_fire_cooldown = mining_interval if mining else fire_interval

	var gun: Marker3D = gun_left if _next_gun == 0 else gun_right
	_next_gun = 1 - _next_gun
	var origin := gun.global_position
	var dir := -global_basis.z if mining else _aim_direction(origin)

	var bullet = BulletScript.new()
	bullet.speed = bullet_speed + speed
	if mining:
		bullet.kind = "mining"
		bullet.damage = maxi(int(GameState.mining_power), 1)
		bullet.collision_mask = 4  # solo asteroides
		bullet.color = MINING_COLOR
	else:
		bullet.damage = 1
		bullet.collision_mask = 2 | 4  # enemigos y asteroides
		bullet.color = COMBAT_COLOR
	bullet.transform = Transform3D(Basis.looking_at(dir, global_basis.y), origin)
	get_parent().add_child(bullet)


## Dirección de disparo: recto, o hacia un enemigo si está casi en la mira.
func _aim_direction(origin: Vector3) -> Vector3:
	var forward := -global_basis.z
	var best := forward
	var best_angle := deg_to_rad(aim_assist_degrees)
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as CharacterBody3D
		if enemy == null or enemy.is_queued_for_deletion():
			continue
		var dist := enemy.global_position.distance_to(origin)
		if dist > 350.0:
			continue
		var predicted := enemy.global_position + enemy.velocity * (dist / (bullet_speed + speed))
		var to_target := (predicted - origin).normalized()
		var angle := forward.angle_to(to_target)
		if angle < best_angle:
			best_angle = angle
			best = to_target
	return best


func take_damage(amount: int, _kind := "combat", invulnerability := 0.15) -> void:
	if not alive or in_transit or _invulnerable > 0.0:
		return
	GameState.set_hull(GameState.hull - amount)
	_invulnerable = invulnerability
	_shake = clampf(_shake + amount / 25.0, 0.0, 1.2)
	if GameState.hull <= 0:
		_die()


func _die() -> void:
	alive = false
	model.visible = false
	collision.set_deferred("disabled", true)
	velocity = Vector3.ZERO
	var boom = ExplosionScript.new()
	boom.size = 5.0
	boom.position = global_position
	get_parent().add_child(boom)
	died.emit()


func _camera_target() -> Transform3D:
	var cam_basis := global_basis * Basis(Vector3.RIGHT, -0.07)
	return Transform3D(cam_basis, global_position + global_basis * camera_offset)


func _update_camera(delta: float) -> void:
	var t := 1.0 - exp(-camera_smoothing * delta)
	camera.global_transform = camera.global_transform.interpolate_with(_camera_target(), t)
	if _shake > 0.0:
		camera.global_position += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.4
		_shake = move_toward(_shake, 0.0, delta * 2.0)
	var boosting := alive and controls_enabled and Input.is_action_pressed("turbo")
	camera.fov = lerpf(camera.fov, 84.0 if boosting else 72.0, 1.0 - exp(-4.0 * delta))
