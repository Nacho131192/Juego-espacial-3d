extends Control
## Dibuja la retícula, los marcadores de enemigos y de destinos (base, estación) con un
## chip opaco «nombre · distancia», y flechas en el borde hacia los que no se ven.

const AIM_COLOR := Color(0.914, 0.925, 0.949, 0.85)
const ENEMY_COLOR := Color("#FF9C8A")
const DEST_COLOR := Color("#59B3FF")
const CHIP_FONT := 14
const CHIP_PAD := Vector2(10, 5)
const CHIP_BG := Color(0.102, 0.129, 0.188, 0.85)

var player  # nave del jugador (player.gd)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if player == null or not is_instance_valid(player) or not player.alive:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return

	# Retícula fina: punto 120 m delante de la nave.
	var player_pos: Vector3 = player.global_position
	var player_basis: Basis = player.global_basis
	var aim_world := player_pos - player_basis.z * 120.0
	if not cam.is_position_behind(aim_world):
		var c := cam.unproject_position(aim_world)
		draw_arc(c, 13.0, 0.0, TAU, 40, AIM_COLOR, 2.0, true)
		for d: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			draw_line(c + d * 14.0, c + d * 26.0, AIM_COLOR, 2.0, true)

	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node3D
		if enemy and not enemy.is_queued_for_deletion():
			_marker(cam, player_pos, enemy.global_position, ENEMY_COLOR, "", false)
	for node in get_tree().get_nodes_in_group("destinations"):
		var dest := node as Node3D
		if dest:
			_marker(cam, player_pos, dest.global_position, DEST_COLOR, str(dest.get("label")), true)


## Distancia legible: «850 m» o «2,8 km».
static func distance_text(meters: float) -> String:
	if meters < 1000.0:
		return "%d m" % roundi(meters)
	return ("%.1f km" % (meters / 1000.0)).replace(".", ",")


## Rectángulo del chip de un texto colocado bajo «anchor» (esquina superior izquierda),
## movido para que quepa entero en la pantalla. Nunca recorta el texto.
static func chip_rect(font: Font, text: String, anchor: Vector2, screen: Vector2) -> Rect2:
	var size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, CHIP_FONT) + CHIP_PAD * 2.0
	var pos := anchor
	pos.x = clampf(pos.x, 8.0, maxf(8.0, screen.x - size.x - 8.0))
	pos.y = clampf(pos.y, 8.0, maxf(8.0, screen.y - size.y - 8.0))
	return Rect2(pos, size)


func _chip(font: Font, text: String, anchor: Vector2, color: Color) -> void:
	var r := chip_rect(font, text, anchor, size)
	draw_style_box(UiStyle.plate(CHIP_BG, 5), r)
	var parts := text.split(" · ", true, 1)
	var base := r.position + Vector2(CHIP_PAD.x, CHIP_PAD.y + font.get_ascent(CHIP_FONT))
	draw_string(font, base, parts[0], HORIZONTAL_ALIGNMENT_LEFT, -1, CHIP_FONT, color)
	if parts.size() > 1:
		var w := font.get_string_size(parts[0], HORIZONTAL_ALIGNMENT_LEFT, -1, CHIP_FONT).x
		draw_string(font, base + Vector2(w, 0), " · " + parts[1], HORIZONTAL_ALIGNMENT_LEFT, -1,
			CHIP_FONT, UiStyle.TEXT)


func _marker(cam: Camera3D, from: Vector3, pos: Vector3, color: Color, text: String, diamond: bool) -> void:
	var dist := from.distance_to(pos)
	var font := UiStyle.font(700)
	var label := ("%s · " % text if text != "" else "") + distance_text(dist)
	if not cam.is_position_behind(pos):
		var sp := cam.unproject_position(pos)
		if Rect2(Vector2.ZERO, size).grow(-30.0).has_point(sp):
			var half := 11.0 if diamond else clampf(900.0 / maxf(dist, 1.0), 10.0, 40.0)
			if diamond:
				draw_polyline(PackedVector2Array([sp + Vector2(0, -half), sp + Vector2(half, 0),
					sp + Vector2(0, half), sp + Vector2(-half, 0), sp + Vector2(0, -half)]), color, 2.4, true)
				_chip(font, label, sp + Vector2(-half, half + 6.0), color)
			else:
				draw_rect(Rect2(sp - Vector2(half, half), Vector2(half, half) * 2.0), color, false, 2.0)
				draw_string(font, sp + Vector2(-half, half + 16.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, color)
			return

	# Fuera de pantalla: flecha en el borde apuntando hacia él.
	var local := cam.global_basis.inverse() * (pos - cam.global_position)
	var dir := Vector2(local.x, -local.y)
	if dir.length() < 0.001:
		dir = Vector2.DOWN
	dir = dir.normalized()
	var center := size / 2.0
	# Abajo hay menos sitio: la barra de acciones ocupa el borde inferior.
	var edge := center + Vector2(dir.x * size.x * 0.45, dir.y * size.y * (0.26 if dir.y > 0.0 else 0.37))
	var tip := dir * 16.0
	var side := Vector2(-dir.y, dir.x) * 9.0
	draw_colored_polygon(PackedVector2Array([edge + tip, edge + side, edge - side]),
		UiStyle.TEXT if diamond else color)
	if text != "":
		var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, CHIP_FONT).x
		var anchor := edge - dir * 34.0 - Vector2(w / 2.0 if absf(dir.x) < 0.5 else (w + 20.0 if dir.x > 0.0 else -10.0), 14.0)
		_chip(font, label, anchor, color)
