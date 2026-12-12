extends Node3D
## Proyectil láser: avanza en línea recta y detecta impactos con un rayo
## (así no atraviesa objetos aunque vaya muy rápido).

const ExplosionScript := preload("res://scripts/explosion.gd")

var speed := 150.0
var damage := 1
var collision_mask := 6
var color := Color(0.35, 1.0, 1.0)
var lifetime := 2.5
## "combat" o "mining".
var kind := "combat"


func _ready() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 5.0

	var capsule := CapsuleMesh.new()
	capsule.radius = 0.12
	capsule.height = 2.4
	capsule.radial_segments = 6
	capsule.rings = 2
	capsule.material = mat

	var mesh := MeshInstance3D.new()
	mesh.mesh = capsule
	mesh.rotation.x = PI / 2.0
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return

	var from := global_position
	var to := from - global_basis.z * speed * delta
	var query := PhysicsRayQueryParameters3D.create(from, to, collision_mask)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var target = hit["collider"]
		if target != null and target.has_method("take_damage"):
			target.take_damage(damage, kind)
		var spark = ExplosionScript.new()
		spark.size = 0.8
		spark.color = color
		spark.position = hit["position"]
		get_parent().add_child(spark)
		queue_free()
		return
	global_position = to
