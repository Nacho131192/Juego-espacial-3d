extends "res://tests/test_case.gd"

const EnemyScene := preload("res://scenes/enemy.tscn")


func _open_brasa() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.flags["help_seen_space"] = true
	GameState.arrival = ""
	GameState.ship_position = Vector3(0, 300, 0)
	var s = load("res://scenes/space/space.tscn").instantiate()
	tree.root.add_child(s)
	return s


func test_jump_blocked_cases():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open_brasa()
	await tree.physics_frame
	assert_eq(s.can_start_jump("cuna_verde"), "No tienes células suficientes")
	GameState.hold.add("celula_energia", 2)
	assert_eq(s.can_start_jump("cuna_verde"), "")
	assert_eq(s.can_start_jump("caldera"), "Fuera de alcance")
	var e = EnemyScene.instantiate()
	e.position = s.player.global_position + Vector3(0, 0, 100)
	s.get_node("Enemies").add_child(e)
	assert_eq(s.can_start_jump("cuna_verde"), "Hay enemigos cerca")
	e.free()
	s._sleeping = true
	assert_eq(s.can_start_jump("cuna_verde"), "Ahora no puedes saltar")
	s._sleeping = false
	s.free()
	await tree.process_frame


func test_jump_to_changes_scene():
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.flags["help_seen_space"] = true
	GameState.hold.add("celula_energia", 2)
	await SceneManager.jump_to("cuna_verde", 0.1)
	assert_eq(GameState.system_id, "cuna_verde")
	assert_eq(GameState.cells(), 0)
	assert_eq(tree.current_scene.scene_file_path, "res://scenes/space/system.tscn")
	assert_false(SceneManager.busy)
	tree.current_scene.queue_free()
	await tree.process_frame


func test_tow_moves_to_station_scene():
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.flags["help_seen_space"] = true
	GameState.system_id = "relicario"
	GameState.credits = 0
	await SceneManager.tow(0.1)
	assert_eq(GameState.system_id, "brasa")
	assert_eq(GameState.debt, 270)
	assert_eq(tree.current_scene.scene_file_path, "res://scenes/space/space.tscn")
	var p: Vector3 = tree.current_scene.player.global_position
	assert_true(p.distance_to(Vector3(300, 40, -1820)) < 50.0, str(p))
	tree.current_scene.queue_free()
	await tree.process_frame


func test_recharge_near_star():
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.flags["help_seen_space"] = true
	GameState.system_id = "cuna_verde"
	GameState.arrival = "jump"
	var s = load("res://scenes/space/system.tscn").instantiate()
	tree.root.add_child(s)
	await tree.physics_frame
	assert_eq(s.recharge_tick(200.0), 0, "lejos de la estrella")
	var star_dest = null
	for d in tree.get_nodes_in_group("destinations"):
		if str(d.get("label")) == "Estrella de Cuna Verde":
			star_dest = d
	assert_true(star_dest != null, "la estrella es un destino")
	assert_true(Supercruise.DROP_DISTANCE + star_dest.radius < s.recharge_radius(), "al cortar el supercrucero ya recargas")
	s.player.global_position = Vector3(0, 0, 1200)
	assert_eq(s.recharge_tick(240.0), 2)
	assert_eq(GameState.cells(), 2)
	assert_true("RECARGANDO" in s.hud_supercruise_text())
	s.free()
	await tree.process_frame


func test_ship_cannot_die_while_jumping():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open_brasa()
	await tree.physics_frame
	GameState.hold.add("celula_energia", 2)
	assert_eq(s.SAFE_JUMP_RADIUS, 300.0, "radio de calma = alcance de persecución pirata")
	s.prepare_for_transit()
	var hull: int = GameState.hull
	s.player.take_damage(50, "combat")
	assert_eq(GameState.hull, hull, "invulnerable durante el túnel")
	s.free()
	await tree.process_frame


func test_tow_refused_with_enemies_near():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open_brasa()
	await tree.physics_frame
	GameState.system_id = "relicario"
	var e = EnemyScene.instantiate()
	e.position = s.player.global_position + Vector3(0, 0, 250)
	s.get_node("Enemies").add_child(e)
	assert_false(s.start_tow())
	assert_eq(GameState.system_id, "relicario")
	e.free()
	s.free()
	await tree.process_frame


func test_curtain_cleared_after_jump():
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.flags["help_seen_space"] = true
	GameState.hold.add("celula_energia", 2)
	SceneManager.flash_message("Te has quedado dormido", 0.05)
	await SceneManager.jump_to("cuna_verde", 0.1)
	await tree.create_timer(0.6).timeout
	assert_eq(SceneManager._curtain.modulate.a, 0.0, "la pantalla no se queda en negro")
	assert_eq(SceneManager.message_title.text, "")
	tree.current_scene.queue_free()
	await tree.process_frame


func test_pass_out_mid_jump_saves_arrival_not_old_position():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open_brasa()
	await tree.physics_frame
	GameState.hold.add("celula_energia", 2)
	s.player.global_position = Vector3(500, 0, 500)
	s.prepare_for_transit()
	GameState.jump("cuna_verde")   # a mitad del túnel ya ha cambiado de sistema
	s._capture_location()
	var d: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	assert_eq(d.get("arrival", ""), "jump")
	s.free()
	await tree.process_frame
	GameState.load_dict(d)
	assert_eq(GameState.system_id, "cuna_verde")
	assert_eq(GameState.arrival, "jump")
	assert_eq(GameState.ship_position, Vector3.ZERO)
	GameState.flags["help_seen_space"] = true
	var sys = load("res://scenes/space/system.tscn").instantiate()
	tree.root.add_child(sys)
	await tree.physics_frame
	assert_true(sys.player.global_position.distance_to(sys.arrival_point().origin) < 5.0)
	sys.free()
	await tree.process_frame


func test_normal_save_has_no_arrival():
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.arrival = ""
	assert_eq(GameState.to_dict().get("arrival", ""), "")
