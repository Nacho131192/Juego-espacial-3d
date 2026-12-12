extends Control
## Dibuja la mira, los marcadores de enemigos en pantalla
## y flechas en el borde hacia los enemigos que no se ven.

const AIM_COLOR := Color(0.4, 1.0, 1.0, 0.9)
const ENEMY_COLOR := Color(1.0, 0.3, 0.25, 0.9)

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

	# Enemigos
	var screen := Rect2(Vector2.ZERO, size)
	var center := size / 2.0
	var font := get_theme_default_font()
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node3D
		if enemy == null or enemy.is_queued_for_deletion():
			continue
		var pos := enemy.global_position
		var dist := player_pos.distance_to(pos)

		if not cam.is_position_behind(pos):
			var sp := cam.unproject_position(pos)
			if screen.grow(-30.0).has_point(sp):
				var half := clampf(900.0 / maxf(dist, 1.0), 10.0, 40.0)
				draw_rect(Rect2(sp - Vector2(half, half), Vector2(half, half) * 2.0), ENEMY_COLOR, false, 2.0)
				draw_string(font, sp + Vector2(-half, half + 16.0), "%d m" % dist,
					HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ENEMY_COLOR)
				continue

		# Fuera de pantalla: flecha en el borde apuntando hacia él.
		var local := cam.global_basis.inverse() * (pos - cam.global_position)
		var dir := Vector2(local.x, -local.y)
		if dir.length() < 0.001:
			dir = Vector2.DOWN
		dir = dir.normalized()
		var edge := center + Vector2(dir.x * size.x * 0.45, dir.y * size.y * 0.42)
		var tip := dir * 16.0
		var side := Vector2(-dir.y, dir.x) * 9.0
		draw_colored_polygon(PackedVector2Array([edge + tip, edge + side, edge - side]), ENEMY_COLOR)
