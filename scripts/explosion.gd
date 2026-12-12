extends Node3D
## Explosión: bola de fuego que se expande, chispas y destello de luz.
## Ajusta "size" y "color" antes de añadirla a la escena.

var size := 2.0
var color := Color(1.0, 0.55, 0.15)


func _ready() -> void:
	# Bola de fuego
	var fire_mat := StandardMaterial3D.new()
	fire_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fire_mat.albedo_color = color
	fire_mat.emission_enabled = true
	fire_mat.emission = color
	fire_mat.emission_energy_multiplier = 6.0
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 16
	sphere.rings = 8
	sphere.material = fire_mat
	var ball := MeshInstance3D.new()
	ball.mesh = sphere
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ball.scale = Vector3.ONE * size * 0.3
	add_child(ball)

	# Destello
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 6.0
	light.omni_range = size * 6.0
	add_child(light)

	# Chispas
	var spark_mat := StandardMaterial3D.new()
	spark_mat.albedo_color = color
	spark_mat.emission_enabled = true
	spark_mat.emission = color
	spark_mat.emission_energy_multiplier = 4.0
	var spark_mesh := BoxMesh.new()
	spark_mesh.size = Vector3.ONE * 0.12 * clampf(size, 1.0, 4.0)
	spark_mesh.material = spark_mat
	var sparks := CPUParticles3D.new()
	sparks.mesh = spark_mesh
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	sparks.amount = int(clampf(size * 12.0, 8.0, 60.0))
	sparks.lifetime = 1.0
	sparks.spread = 180.0
	sparks.gravity = Vector3.ZERO
	sparks.initial_velocity_min = size * 3.0
	sparks.initial_velocity_max = size * 8.0
	sparks.scale_amount_min = 0.5
	sparks.scale_amount_max = 1.5
	sparks.emitting = true
	add_child(sparks)

	var tween := create_tween().set_parallel()
	tween.tween_property(ball, "scale", Vector3.ONE * size * 2.0, 0.5) \
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(fire_mat, "albedo_color:a", 0.0, 0.5)
	tween.tween_property(fire_mat, "emission_energy_multiplier", 0.0, 0.5)
	tween.tween_property(light, "light_energy", 0.0, 0.6)

	get_tree().create_timer(1.3).timeout.connect(queue_free)
