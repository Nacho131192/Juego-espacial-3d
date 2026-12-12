extends CharacterBody3D
## Tu personaje a pie: caminar, cámara en tercera persona, herramientas e interacción.

signal prompt_changed(text: String)

const WALK_SPEED := 5.0
const RUN_SPEED := 8.0
const GRAVITY := 9.8
const REACH := 2.6
const MOUSE_SENS := 0.005
const TOOL_NAMES := {"hoe": "Azada", "water": "Regadera", "seed": "Semillas"}

var controls_enabled := true
## "hoe", "water" o "seed".
var tool := "hoe"
var selected_seed := ""

var _target = null
var _last_prompt := ""

@onready var pivot: Node3D = $CameraPivot
@onready var spring: SpringArm3D = $CameraPivot/SpringArm3D
@onready var model: Node3D = $Model


func _ready() -> void:
	add_to_group("character")
	spring.add_excluded_object(get_rid())
	_update_seed()


func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var rel := (event as InputEventMouseMotion).relative
		pivot.rotation.y -= rel.x * MOUSE_SENS
		spring.rotation.x = clampf(spring.rotation.x - rel.y * MOUSE_SENS, -1.2, 0.2)
	elif event is InputEventMouseButton and event.is_pressed():
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			_use_tool()
	elif event.is_action_pressed("cerrar"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event.is_action_pressed("interactuar"):
		if _target:
			_target.interact(self)
	elif event.is_action_pressed("herramienta_1"):
		tool = "hoe"
	elif event.is_action_pressed("herramienta_2"):
		tool = "water"
	elif event.is_action_pressed("herramienta_3"):
		if tool == "seed":
			_cycle_seed()
		tool = "seed"


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	var input := Vector2.ZERO
	if controls_enabled:
		input = Input.get_vector("mover_izquierda", "mover_derecha", "mover_adelante", "mover_atras")
		# Q/E giran la cámara sin ratón.
		pivot.rotation.y += Input.get_axis("alabeo_derecha", "alabeo_izquierda") * 2.0 * delta
	var dir := (pivot.global_basis * Vector3(input.x, 0, input.y))
	dir.y = 0.0
	dir = dir.normalized() * input.length()
	var spd := RUN_SPEED if Input.is_action_pressed("correr") else WALK_SPEED
	velocity.x = dir.x * spd
	velocity.z = dir.z * spd
	if dir.length() > 0.05:
		var target_yaw := atan2(-dir.x, -dir.z)
		model.rotation.y = lerp_angle(model.rotation.y, target_yaw, 1.0 - exp(-12.0 * delta))
	move_and_slide()
	_find_target()


func _use_tool() -> void:
	if _target == null:
		return
	if tool == "seed":
		_update_seed()
	_target.use_tool(tool, self)
	_update_seed()


func _find_target() -> void:
	var best = null
	var best_score := INF
	var facing := -model.global_basis.z
	for node in get_tree().get_nodes_in_group("interactables"):
		var n := node as Node3D
		var to := n.global_position - global_position
		to.y = 0.0
		var dist := to.length()
		if dist > REACH:
			continue
		var score := dist - (facing.dot(to.normalized()) if dist > 0.01 else 1.0)
		if score < best_score:
			best_score = score
			best = n
	_target = best
	var text: String = _target.get_prompt() if _target else ""
	if text != _last_prompt:
		_last_prompt = text
		prompt_changed.emit(text)


func tool_label() -> String:
	var t: String = TOOL_NAMES[tool]
	if tool == "seed":
		if selected_seed == "":
			t += ": ninguna"
		else:
			t += ": %s ×%d" % [GameState.content.item(selected_seed).display_name, GameState.backpack.count(selected_seed)]
	return t


func _seed_ids() -> Array:
	var ids := []
	for id in GameState.backpack.items:
		var it := GameState.content.item(id)
		if it and it.category == "semilla":
			ids.append(id)
	ids.sort()
	return ids


func _update_seed() -> void:
	if selected_seed != "" and GameState.backpack.count(selected_seed) > 0:
		return
	var ids := _seed_ids()
	selected_seed = ids[0] if ids.size() > 0 else ""


func _cycle_seed() -> void:
	var ids := _seed_ids()
	if ids.is_empty():
		selected_seed = ""
		return
	var i := ids.find(selected_seed)
	selected_seed = ids[(i + 1) % ids.size()]
