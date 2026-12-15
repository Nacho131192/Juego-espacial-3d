extends "res://tests/test_case.gd"

const SpaceScene := preload("res://scenes/space/space.tscn")


func _open() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.arrival = ""
	GameState.location = "space"
	GameState.ship_position = Vector3(0, 300, 0)
	GameState.flags["help_seen_space"] = true
	var space = SpaceScene.instantiate()
	tree.root.add_child(space)
	await tree.physics_frame
	return space


func _close(space: Node) -> void:
	space.free()
	await (Engine.get_main_loop() as SceneTree).process_frame


func test_bar_follows_tools() -> void:
	var space = await _open()
	assert_eq(space.player.bar_entries(), ["laser_combate", "laser_minero", "dormir"] as Array[String])
	assert_eq(space.player.sleep_slot(), 2)
	await _close(space)


func test_bar_without_mining_laser() -> void:
	var space = await _open()
	var p = space.player
	assert_eq(GameState.unmount_module("tool_1"), "")
	assert_eq(p.bar_entries(), ["laser_combate", "dormir"] as Array[String])
	p.select_slot(5)
	assert_true(p.slot >= 0 and p.slot < 2, "casilla fuera de la barra: %d" % p.slot)
	p.select_slot(1)
	assert_eq(p.slot, p.sleep_slot())
	p.select_slot(0)
	assert_eq(p.laser_mode, "combat")
	await _close(space)


func test_engines_change_speed() -> void:
	var space = await _open()
	GameState.ship.mount("core_motores", "motores_2a")
	GameState.apply_ship()
	assert_true(absf(space.player.max_speed - 65.0 * 1.15) < 0.01, str(space.player.max_speed))
	await _close(space)


func test_two_mining_lasers_add_up() -> void:
	var space = await _open()
	GameState.ship.mount("tool_0", "laser_minero_1")
	GameState.ship.mount("tool_1", "laser_minero_mk2_1")
	GameState.apply_ship()
	assert_eq(GameState.mining_power, 3.0)
	assert_eq(space.player.bar_entries(), ["laser_minero", "dormir"] as Array[String])
	await _close(space)
