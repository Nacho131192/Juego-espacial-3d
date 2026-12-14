extends CharacterBody3D
## Caza enemigo: persigue al jugador, dispara cuando lo tiene delante
## y se aparta si se acerca demasiado.

signal destroyed(points: int, where: Vector3)

const BulletScript := preload("res://scripts/bullet.gd")
const ExplosionScript := preload("res://scripts/explosion.gd")

@export var max_speed := 34.0
@export var turn_rate := 1.5
@export var health := 3
@export var fire_interval := 1.3
@export var attack_range := 170.0
@export var bullet_speed := 120.0
@export var bullet_damage := 6
@export var points := 100
## Recompensa en créditos al derribarlo.
@export var bounty := 50
## Centro de su zona de patrulla.
@export var home := Vector3.ZERO
@export var patrol_radius := 220.0
## Distancia a la que detecta al jugador.
@export var aggro_range := 300.0

## Nodo al que persigue (el jugador). Lo asigna space.gd.
var target = null

var _fire_timer := 2.0
var _evade_timer := 0.0
var _evade_dir := Vector3.ZERO
var _patrol_angle := 0.0

@onready var muzzle: Marker3D = $Model/Muzzle
@onready var eye_light: OmniLight3D = $Model/EyeLight


func _ready() -> void:
	add_to_group("enemies")
	_fire_timer = randf_range(1.5, 3.5)
	_patrol_angle = randf() * TAU
	velocity = -global_basis.z * max_speed * 0.5


func _physics_process(delta: float) -> void:
	var has_target: bool = target != null and is_instance_valid(target) and target.alive \
		and target.global_position.distance_to(global_position) < aggro_range \
		and target.global_position.distance_to(home) < aggro_range + patrol_radius
	# Patrulla en círculo alrededor de su zona.
	_patrol_angle += delta * max_speed * 0.6 / patrol_radius
	var patrol_point := home + Vector3(cos(_patrol_angle), 0.15 * sin(_patrol_angle * 2.0), sin(_patrol_angle)) * patrol_radius
	var desired := (patrol_point - global_position).normalized()
	var speed := max_speed * 0.6
	var dist := INF
	var aim_point := Vector3.ZERO

	if has_target:
		var target_pos: Vector3 = target.global_position
		var to_target := target_pos - global_position
		dist = to_target.length()
		aim_point = target_pos + target.velocity * (dist / bullet_speed)

		_evade_timer -= delta
		if _evade_timer <= 0.0 and dist < 28.0:
			_evade_timer = randf_range(1.2, 2.0)
			var rnd := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1))
			_evade_dir = (-to_target.normalized() + rnd).normalized()

		if _evade_timer > 0.0:
			desired = _evade_dir
			speed = max_speed * 1.1
		else:
			desired = (aim_point - global_position).normalized()
			speed = max_speed if dist > 60.0 else max_speed * 0.75

	_turn_towards(desired, delta)
	velocity = velocity.lerp(-global_basis.z * speed, 1.0 - exp(-2.0 * delta))
	move_and_slide()
	eye_light.light_energy = move_toward(eye_light.light_energy, 1.5, delta * 20.0)

	if has_target:
		_fire_timer -= delta
		var to_aim := (aim_point - global_position).normalized()
		var facing := (-global_basis.z).angle_to(to_aim)
		if _fire_timer <= 0.0 and dist < attack_range and facing < deg_to_rad(14.0):
			_fire_timer = fire_interval * randf_range(0.8, 1.4)
			_fire(aim_point)


func _turn_towards(dir: Vector3, delta: float) -> void:
	if dir.length_squared() < 0.0001:
		return
	var up := global_basis.y
	if absf(dir.normalized().dot(up)) > 0.98:
		up = global_basis.z
	var goal := Basis.looking_at(dir, up).get_rotation_quaternion()
	var current := global_basis.get_rotation_quaternion()
	global_basis = Basis(current.slerp(goal, clampf(turn_rate * delta, 0.0, 1.0)))


func _fire(aim_point: Vector3) -> void:
	var origin := muzzle.global_position
	var spread := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 2.0
	var dir := (aim_point + spread - origin).normalized()
	var bullet = BulletScript.new()
	bullet.speed = bullet_speed + velocity.length()
	bullet.damage = bullet_damage
	bullet.collision_mask = 1 | 4  # jugador y asteroides
	bullet.color = Color(1.0, 0.25, 0.15)
	bullet.lifetime = 3.0
	bullet.transform = Transform3D(Basis.looking_at(dir, global_basis.y), origin)
	get_parent().add_child(bullet)


func take_damage(amount: int, _kind := "combat") -> void:
	if health <= 0:
		return
	health -= amount
	eye_light.light_energy = 8.0
	if health <= 0:
		var boom = ExplosionScript.new()
		boom.size = 3.5
		boom.position = global_position
		get_parent().add_child(boom)
		GameState.add_income("piratas", bounty)
		destroyed.emit(points, global_position)
		queue_free()
