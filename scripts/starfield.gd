extends MultiMeshInstance3D
## Cielo de estrellas: miles de puntos en una esfera lejana.

@export var star_count := 3000
@export var distance := 5000.0


func _ready() -> void:
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	var scale_factor := distance / 5000.0
	for i in star_count:
		var dir := Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized()
		var s := randf_range(5.0, 12.0) * scale_factor
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s), dir * distance))
		var roll := randf()
		var tint := Color(0.8, 0.85, 1.0)
		if roll > 0.9:
			tint = Color(1.0, 0.6, 0.5)
		elif roll > 0.6:
			tint = Color(1.0, 0.9, 0.7)
		var b := randf_range(0.4, 1.0)
		mm.set_instance_color(i, Color(tint.r * b, tint.g * b, tint.b * b))
	multimesh = mm
