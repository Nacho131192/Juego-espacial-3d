extends "res://tests/test_case.gd"

const SpaceScene := preload("res://scenes/space/space.tscn")


func test_space_scene_layout():
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.running = false
	GameState.arrival = ""
	GameState.location = "space"
	GameState.ship_position = Vector3(0, 300, 0)
	GameState.flags["help_seen_space"] = true
	var space = SpaceScene.instantiate()
	tree.root.add_child(space)
	await tree.physics_frame
	await tree.physics_frame
	assert_eq(tree.get_nodes_in_group("dock_zones").size(), 2)
	assert_eq(tree.get_nodes_in_group("enemies").size(), 4)
	assert_eq(tree.get_nodes_in_group("asteroids").size(), 160)
	assert_eq(space.spawn_point().origin, Vector3(0, 300, 0))
	assert_true(space.player.global_position.distance_to(Vector3(0, 300, 0)) < 5.0)
	GameState.arrival = "base"
	assert_true(space.spawn_point().origin.distance_to(Vector3(0, 140, 0)) < 1.0)
	# Al desatracar, la nave mira lejos de la estación.
	GameState.arrival = "station"
	var t: Transform3D = space.spawn_point()
	var to_station: Vector3 = space.station_zone.global_position - t.origin
	assert_true((-t.basis.z).dot(to_station) < 0.0, "la nave mira hacia la estación")
	GameState.arrival = ""
	# Al desmayarse en vuelo, la nave se detiene.
	space.player.speed = 50.0
	space.player.throttle = 50.0
	space._stop_ship()
	assert_eq(space.player.speed, 0.0)
	assert_eq(space.player.throttle, 0.0)
	space.free()
	await tree.process_frame
	assert_false(GameState.location_provider.is_valid())
