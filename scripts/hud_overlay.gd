extends Control
## Dibuja la mira, los marcadores de enemigos y de destinos (base, estación),
## y flechas en el borde hacia los que no se ven.

const AIM_COLOR := Color(0.4, 1.0, 1.0, 0.9)
const ENEMY_COLOR := Color(1.0, 0.3, 0.25, 0.9)
const DEST_COLOR := Color(0.45, 0.65, 1.0, 0.95)

var player  # nave del jugador (player.gd)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if player == null or not is_instance_valid(player) or not player.alive:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return

	# Mira: punto 120 m delante de la nave.
	var player_pos: Vector3 = player.global_position
	var player_basis: Basis = player.global_basis
	var aim_world := player_pos - player_basis.z * 120.0
	if not cam.is_position_behind(aim_world):
		var c := cam.unproject_position(aim_world)
		draw_arc(c, 14.0, 0.0, TAU, 32, AIM_COLOR, 2.0)
		for d: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			draw_line(c + d * 20.0, c + d * 30.0, AIM_COLOR, 2.0)

	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node3D
		if enemy and not enemy.is_queued_for_deletion():
			_marker(cam, player_pos, enemy.global_position, ENEMY_COLOR, "", false)
	for node in get_tree().get_nodes_in_group("destinations"):
		var dest := node as Node3D
		if dest:
			_marker(cam, player_pos, dest.global_position, DEST_COLOR, str(dest.get("label")), true)


func _marker(cam: Camera3D, from: Vector3, pos: Vector3, color: Color, text: String, diamond: bool) -> void:
	var dist := from.distance_to(pos)
	var font := get_theme_default_font()
	var label := ("%s  " % text if text != "" else "") + "%d m" % dist
	if not cam.is_position_behind(pos):
		var sp := cam.unproject_position(pos)
		if Rect2(Vector2.ZERO, size).grow(-30.0).has_point(sp):
			var half := 10.0 if diamond else clampf(900.0 / maxf(dist, 1.0), 10.0, 40.0)
			if diamond:
				draw_polyline(PackedVector2Array([sp + Vector2(0, -half), sp + Vector2(half, 0),
					sp + Vector2(0, half), sp + Vector2(-half, 0), sp + Vector2(0, -half)]), color, 2.0)
			else:
				draw_rect(Rect2(sp - Vector2(half, half), Vector2(half, half) * 2.0), color, false, 2.0)
			draw_string(font, sp + Vector2(-half, half + 16.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, color)
			return

	# Fuera de pantalla: flecha en el borde apuntando hacia él.
	var local := cam.global_basis.inverse() * (pos - cam.global_position)
	var dir := Vector2(local.x, -local.y)
	if dir.length() < 0.001:
		dir = Vector2.DOWN
	dir = dir.normalized()
	var center := size / 2.0
	var edge := center + Vector2(dir.x * size.x * 0.45, dir.y * size.y * 0.42)
	var tip := dir * 16.0
	var side := Vector2(-dir.y, dir.x) * 9.0
	draw_colored_polygon(PackedVector2Array([edge + tip, edge + side, edge - side]), color)
	if text != "":
		draw_string(font, edge - dir * 30.0 + Vector2(-30, 5), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, color)
