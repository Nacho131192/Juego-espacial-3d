extends "res://tests/test_case.gd"

const SYSTEM_SCENE := "res://scenes/space/system.tscn"


func _open(system: String, arrival := "jump", station := "", pos := Vector3.ZERO, fresh := true) -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if fresh:
		GameState.new_game("Test")
		GameState.hold.clear()
	GameState.running = false
	GameState.flags["help_seen_space"] = true
	GameState.system_id = system
	GameState.station_id = station
	GameState.ship_position = pos
	GameState.arrival = arrival
	GameState.location = "space"
	var s = load(SYSTEM_SCENE).instantiate()
	tree.root.add_child(s)
	return s


func _close(s: Node) -> void:
	s.free()
	await (Engine.get_main_loop() as SceneTree).process_frame


func test_builds_from_sheet():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("encrucijada")
	await tree.physics_frame
	assert_eq(tree.get_nodes_in_group("dock_zones").size(), 2)
	assert_eq(tree.get_nodes_in_group("asteroids").size(), 50)
	assert_eq(tree.get_nodes_in_group("enemies").size(), 0)
	assert_eq(s.nearest_planet().display_name, "Vado")
	var vado := Vector3(-7000, 200, -3000)
	var p: Vector3 = s.spawn_point().origin
	assert_true(p.distance_to(vado) < 4000.0, str(p))
	assert_true(p.length() < vado.length())
	# La nave mira hacia el planeta.
	var t: Transform3D = s.spawn_point()
	assert_true((-t.basis.z).dot((vado - p).normalized()) > 0.99)
	var ids := []
	for z in tree.get_nodes_in_group("dock_zones"):
		ids.append(z.station_id)
	ids.sort()
	assert_eq(ids, ["mercado_encrucijada", "puerto_vado"])
	await _close(s)


func test_pirates_and_crystal():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("yunque")
	await tree.physics_frame
	assert_eq(tree.get_nodes_in_group("enemies").size(), 4)
	var rare := 0
	for a in tree.get_nodes_in_group("asteroids"):
		assert_eq(a.common_id, "cobre")
		assert_eq(a.rare_id, "titanio")
		if a.has_rare:
			rare += 1
	assert_true(rare > 10 and rare < 60, str(rare))
	await _close(s)


func test_same_seed_same_layout():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("caldera")
	await tree.physics_frame
	var first: Vector3 = tree.get_nodes_in_group("asteroids")[0].position
	await _close(s)
	var s2 := _open("caldera", "jump", "", Vector3.ZERO, false)
	await tree.physics_frame
	assert_eq(tree.get_nodes_in_group("asteroids")[0].position, first)
	await _close(s2)


func test_leaving_station_spawns_at_its_exit():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("cuna_verde", "station", "granero_cuna")
	await tree.physics_frame
	assert_true(s.player.global_position.distance_to(Vector3(1200, 100, -5200)) < 400.0, str(s.player.global_position))
	await _close(s)


func test_saved_position_is_used():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("cuna_verde", "", "", Vector3(100, 0, 100))
	await tree.physics_frame
	assert_true(s.player.global_position.distance_to(Vector3(100, 0, 100)) < 5.0)
	await _close(s)


func test_scene_for():
	assert_eq(SceneManager.space_scene_for("brasa"), "res://scenes/space/space.tscn")
	assert_eq(SceneManager.space_scene_for("yunque"), SYSTEM_SCENE)
