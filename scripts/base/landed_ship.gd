extends "res://scripts/base/interactable.gd"
## Tu nave aterrizada: elegir nave y despegar al espacio.

const Player := preload("res://scripts/player.gd")
## El nodo está a esta altura sobre la pista; el modelo se apoya en ella.
const MODEL_OFFSET := Vector3(0, -1.0, 0)
const MODEL_SCALE := 1.35
## Altura del nodo sobre la pista (ver base.tscn).
const PAD_HEIGHT := 1.3
## Alcance del personaje (character.gd REACH).
const CHARACTER_REACH := 2.6

var _model: Node3D
var _shown_id := ""
## Caja de choque del caza (la de la escena), para volver a ella.
var _caza_shape: Shape3D
var _caza_shape_pos := Vector3.ZERO


func _ready() -> void:
	add_to_group("landed_ship")
	prompt = "E: elegir nave y despegar   ·   TAB: bodega de la nave"
	var shape := get_node_or_null("Body/CollisionShape3D") as CollisionShape3D
	if shape != null:
		_caza_shape = shape.shape
		_caza_shape_pos = shape.position
	GameState.ship_changed.connect(refresh_model)
	refresh_model()


func _exit_tree() -> void:
	if GameState.ship_changed.is_connected(refresh_model):
		GameState.ship_changed.disconnect(refresh_model)


## Pone en la pista el modelo de la nave en uso (solo si ha cambiado).
func refresh_model() -> void:
	var id := GameState.ship.ship_id
	if id == _shown_id and _model != null:
		return
	_shown_id = id
	if _model != null:
		remove_child(_model)
		_model.queue_free()
	var data := GameState.ship.ship()
	if data == null or data.model_path == "":
		_model = BaseModels.ship(true)
		_model.position = MODEL_OFFSET
		_model.scale = Vector3.ONE * MODEL_SCALE
	else:
		_model = Player.ship_model_for(data, true)
		# El .glb está centrado: se sube hasta que la panza toca la pista.
		var half_height := data.collision_size.y * 0.5 * Player.landed_scale_for(data) / data.model_scale
		_model.position = Vector3(0, half_height - PAD_HEIGHT + 0.1, 0)
	_model.name = "Nave"
	add_child(_model)
	var shape := get_node_or_null("Body/CollisionShape3D") as CollisionShape3D
	if shape == null:
		return
	if data == null or data.model_path == "":
		shape.shape = _caza_shape
		shape.position = _caza_shape_pos
		shape.rotation = Vector3.ZERO
		reach_extra = 0.0
	else:
		var box := BoxShape3D.new()
		box.size = data.collision_size * Player.landed_scale_for(data) / data.model_scale * Vector3(0.8, 1.0, 0.9)
		shape.shape = box
		shape.position = Vector3(0, box.size.y * 0.5 - PAD_HEIGHT, 0)
		shape.rotation_degrees.y = data.landed_yaw
		# Se alcanza desde los costados: medio ancho de la caja y un poco de holgura.
		reach_extra = maxf(0.0, minf(box.size.x, box.size.z) * 0.5 + 1.0 - CHARACTER_REACH)
		_push_out_character(shape, box)


## Si el personaje ha quedado dentro de la caja de la nave (al cambiar a una más
## grande), lo saca por el lado más cercano, a un paso del casco.
func _push_out_character(shape: CollisionShape3D, box: BoxShape3D) -> void:
	var ch := get_tree().get_first_node_in_group("character") as Node3D
	if ch == null:
		return
	var local := shape.global_transform.affine_inverse() * ch.global_position
	var half := box.size * 0.5 + Vector3(0.6, 0, 0.6)
	if absf(local.x) >= half.x or absf(local.z) >= half.z:
		return
	if half.x - absf(local.x) < half.z - absf(local.z):
		local.x = signf(local.x if local.x != 0.0 else 1.0) * half.x
	else:
		local.z = signf(local.z if local.z != 0.0 else 1.0) * half.z
	ch.global_position = shape.global_transform * local


## Nombre del modelo en la pista (para las pruebas).
func shown_ship_id() -> String:
	return _shown_id


func interact(_character) -> void:
	base().open_hangar()
