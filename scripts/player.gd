extends CharacterBody3D
## Nave del jugador: vuelo libre, láser de combate y láser minero.
## El casco vive en GameState para que se conserve entre escenas.

signal died

const BulletScript := preload("res://scripts/bullet.gd")
const ExplosionScript := preload("res://scripts/explosion.gd")

const COMBAT_COLOR := Color(0.35, 1.0, 1.0)
const MINING_COLOR := Color(1.0, 0.55, 0.15)
## Tipo de herramienta montada -> modo del láser.
const TOOL_MODES := {"laser_combate": "combat", "laser_minero": "mining"}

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

## Modelo de alto detalle (BaseModels.ship): escala y desplazamiento para encajar en la caja de choque.
const SHIP_SCALE := 0.5
const SHIP_OFFSET := Vector3(0, 0, 0.55)
## En la base las naves se ven a escala del personaje: el caza posado mide 1,35 / 0,5 veces más.
const LANDED_FACTOR := 1.35 / 0.5
## Salida de las dos toberas en coordenadas de "Model" (ya escaladas).
const NOZZLES := [Vector3(-0.725, -0.025, 2.46), Vector3(0.725, -0.025, 2.46)]

var alive := true
var speed := 0.0
var throttle := 0.0
## "combat" o "mining".
var laser_mode := "combat"
## Casilla elegida en la barra: 0 láser de combate, 1 láser minero, 2 dormir.
var slot := 0
## Velocidades y giros de la escena, antes de aplicar los motores de la nave.
var _base: Dictionary = {}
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
## Llamas de las toberas: se alargan y brillan más con la velocidad.
var _flames: Array[MeshInstance3D] = []
var _flame_mat: StandardMaterial3D

@onready var model: Node3D = $Model
@onready var camera: Camera3D = $Camera3D
@onready var engine_light: OmniLight3D = $Model/EngineLight
@onready var gun_left: Marker3D = $Model/GunLeft
@onready var gun_right: Marker3D = $Model/GunRight
@onready var collision: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	add_to_group("player")
	_build_model()
	_base = {"cruise_speed": cruise_speed, "max_speed": max_speed, "turbo_speed": turbo_speed,
		"pitch_rate": pitch_rate, "yaw_rate": yaw_rate, "roll_rate": roll_rate}
	GameState.ship_changed.connect(refresh_ship)
	refresh_ship()
	throttle = cruise_speed
	speed = 0.0
	velocity = Vector3.ZERO
	snap_camera()


## Sustituye las piezas antiguas de la escena por el modelo de la nave en uso
## (el caza dibujado por código o el .glb de su ficha) y le pone llamas.
func _build_model() -> void:
	for c in model.get_children():
		if c is MeshInstance3D:
			(c as MeshInstance3D).visible = false
	var data: ShipData = GameState.ship.ship() if GameState.ship else null
	var ship_model := ship_model_for(data, false)
	model.add_child(ship_model)
	var nozzles: Array = NOZZLES
	if data != null:
		var box := BoxShape3D.new()
		box.size = data.collision_size
		collision.shape = box
		if data.model_path != "":
			collision.position = Vector3.ZERO
			# La cámara se aleja con el tamaño de la nave.
			camera_offset *= maxf(1.0, data.collision_size.z / 4.2 * 0.75)
		if not data.nozzles.is_empty():
			nozzles = data.nozzles
	# Los disparos salen de los cañones del morro y la luz del motor, de las toberas.
	var guns: Array = data.guns if data != null and data.guns.size() >= 2 else [Vector3(-0.275, -0.14, -1.5), Vector3(0.275, -0.14, -1.5)]
	gun_left.position = guns[0]
	gun_right.position = guns[1]
	engine_light.position = data.engine_light_pos if data != null else Vector3(0, 0.1, 3.6)
	engine_light.light_color = Color(1.0, 0.72, 0.42)
	_flame_mat = StandardMaterial3D.new()
	_flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flame_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_flame_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_flame_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_flame_mat.albedo_color = Color(1.0, 0.62, 0.3, 0.55)
	_flame_mat.vertex_color_use_as_albedo = true
	# Cono de llama: dos capas (núcleo claro y halo anaranjado), con la base en la tobera.
	for nozzle: Vector3 in nozzles:
		var flame := MeshInstance3D.new()
		flame.mesh = _flame_mesh()
		flame.material_override = _flame_mat
		flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flame.position = nozzle
		model.add_child(flame)
		_flames.append(flame)


## Modelo de una nave: el caza dibujado por código (data sin modelo) o el .glb de la ficha.
## landed = true para la nave posada en la base (más grande, al lado del personaje).
static func ship_model_for(data: ShipData, landed: bool) -> Node3D:
	if data == null or data.model_path == "":
		var caza := BaseModels.ship(landed)
		if not landed:
			caza.scale = Vector3.ONE * SHIP_SCALE
			caza.position = SHIP_OFFSET
		return caza
	var scene := load(data.model_path) as PackedScene
	var m: Node3D = scene.instantiate() if scene else Node3D.new()
	m.scale = Vector3.ONE * landed_scale_for(data) if landed else Vector3.ONE * data.model_scale
	if landed:
		m.rotation_degrees.y = data.landed_yaw
	return m


## Escala de la nave posada en la base.
static func landed_scale_for(data: ShipData) -> float:
	return data.landed_scale if data.landed_scale > 0.0 else data.model_scale * LANDED_FACTOR


static func _flame_mesh() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 16
	for layer in 2:
		var r := 0.17 if layer == 0 else 0.11
		var col := Color(1.0, 0.55, 0.25, 0.45) if layer == 0 else Color(1.0, 0.92, 0.75, 0.8)
		var length := 1.0 if layer == 0 else 0.65
		for i in sides:
			var a0 := TAU * i / sides
			var a1 := TAU * (i + 1) / sides
			st.set_color(col)
			st.add_vertex(Vector3(cos(a0) * r, sin(a0) * r, 0))
			st.set_color(Color(col.r, col.g * 0.6, col.b * 0.4, 0.0))
			st.add_vertex(Vector3(0, 0, length))
			st.set_color(col)
			st.add_vertex(Vector3(cos(a1) * r, sin(a1) * r, 0))
	return st.commit()


## Coloca la cámara detrás de la nave sin animación (tras aparecer o teletransportar).
func snap_camera() -> void:
	camera.global_transform = _camera_target()
	camera.reset_physics_interpolation()
	reset_physics_interpolation()


func _unhandled_input(event: InputEvent) -> void:
	if alive and controls_enabled:
		for i in bar_entries().size():
			if InputMap.has_action("herramienta_%d" % (i + 1)) and event.is_action_pressed("herramienta_%d" % (i + 1)):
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


## Casillas de la barra: un tipo de herramienta montada por casilla, y «dormir» al final.
func bar_entries() -> Array[String]:
	var out: Array[String] = GameState.ship.tool_kinds()
	# El láser de combate va siempre en la tecla 1, lleve la nave lo que lleve.
	if "laser_combate" in out:
		out.erase("laser_combate")
		out.push_front("laser_combate")
	out.append("dormir")
	return out


func sleep_slot() -> int:
	return bar_entries().size() - 1


## Con "Dormir" elegido se sigue disparando el último láser.
func select_slot(i: int) -> void:
	var entries := bar_entries()
	slot = wrapi(i, 0, entries.size())
	if entries[slot] != "dormir":
		laser_mode = TOOL_MODES.get(entries[slot], "combat")


## Vuelve a la casilla del láser que se estaba usando.
func select_last_laser() -> void:
	var entries := bar_entries()
	for i in entries.size():
		if TOOL_MODES.get(entries[i], "") == laser_mode:
			select_slot(i)
			return
	select_slot(0)


## Aplica la nave equipada: velocidades y giros según los motores, y una barra
## que solo tiene las herramientas montadas.
func refresh_ship() -> void:
	if _base.is_empty():
		return
	var mult: float = GameState.ship.speed_mult() * GameState.power_speed_mult()
	var turn: float = GameState.ship.turn_mult()
	cruise_speed = _base.cruise_speed * mult
	max_speed = _base.max_speed * mult
	turbo_speed = _base.turbo_speed * mult
	pitch_rate = _base.pitch_rate * turn
	yaw_rate = _base.yaw_rate * turn
	roll_rate = _base.roll_rate * turn
	var entries := bar_entries()
	var modes: Array[String] = []
	for k in entries:
		if TOOL_MODES.has(k):
			modes.append(TOOL_MODES[k])
	if not laser_mode in modes:
		laser_mode = modes[0] if not modes.is_empty() else ""
	slot = clampi(slot, 0, entries.size() - 1)
	if entries[slot] != "dormir":
		select_slot(slot)


func _physics_process(delta: float) -> void:
	overheat = maxf(overheat - delta, 0.0)
	if alive:
		GameState.tick_shield(delta)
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

	engine_light.light_energy = 0.4 + speed / 70.0
	# Llamas: cortas al ralentí, largas a toda máquina y con turbo.
	var power := clampf(speed / turbo_speed, 0.0, 1.0)
	for flame in _flames:
		flame.visible = model.visible and speed > 0.5
		flame.scale = Vector3(0.75 + power * 0.5, 0.75 + power * 0.5, 0.6 + power * 4.5 + randf() * 0.25 * power)
	if _flame_mat:
		_flame_mat.albedo_color.a = 0.35 + power * 0.6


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
	if _fire_cooldown > 0.0 or laser_mode == "" or not Input.is_action_pressed("disparar"):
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
	GameState.damage_ship(amount)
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
