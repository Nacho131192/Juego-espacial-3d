extends Node3D
## Fragmento de mineral flotando. El imán de la nave lo atrae a la bodega.

const MAGNET_RANGE := 25.0
const COLLECT_RANGE := 3.0
const LIFETIME := 120.0

var item_id := "hierro"
var drift := Vector3.ZERO

var _age := 0.0
var _pull := 0.0
var _spin := Vector3.ZERO


func _ready() -> void:
	add_to_group("pickups")
	var mat := StandardMaterial3D.new()
	var it: ItemData = GameState.content.item(item_id)
	mat.albedo_color = it.color if it else Color(0.55, 0.5, 0.45)
	if it and it.base_price >= 45:
		# Los minerales valiosos brillan.
		mat.emission_enabled = true
		mat.emission = it.color
		mat.emission_energy_multiplier = 2.5
	else:
		mat.metallic = 0.6
		mat.roughness = 0.5
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * 0.7
	mesh.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	add_child(mi)
	_spin = Vector3(randf_range(-2, 2), randf_range(-2, 2), randf_range(-2, 2))


func _physics_process(delta: float) -> void:
	_age += delta
	if _age > LIFETIME:
		queue_free()
		return
	rotation += _spin * delta
	drift = drift.lerp(Vector3.ZERO, 1.0 - exp(-0.5 * delta))
	global_position += drift * delta

	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null or not player.alive:
		return
	var to_player := player.global_position - global_position
	var dist := to_player.length()
	if dist < COLLECT_RANGE:
		if GameState.hold.add(item_id, 1) == 1:
			queue_free()
		else:
			get_tree().call_group("space_hud", "show_warning", "Bodega llena")
			_pull = 0.0
		return
	if dist < MAGNET_RANGE:
		_pull = minf(_pull + 60.0 * delta, 80.0)
		global_position += to_player.normalized() * minf(_pull * delta, dist)
