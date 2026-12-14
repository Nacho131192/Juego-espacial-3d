extends "res://tests/test_case.gd"

const BaseScene := preload("res://scenes/base/base.tscn")


func test_base_scene_layout_and_hoe():
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.flags["intro_seen"] = true
	GameState.flags["help_seen_base"] = true
	var base = BaseScene.instantiate()
	tree.root.add_child(base)
	await tree.physics_frame
	assert_eq(tree.get_nodes_in_group("plots").size(), 18)
	for g in ["bed", "landed_ship", "storage_chest", "factory_machine", "repair_console"]:
		assert_eq(tree.get_nodes_in_group(g).size(), 1, g)
	var plot0 = null
	for p in tree.get_nodes_in_group("plots"):
		if p.index == 0:
			plot0 = p
	plot0.use_tool("hoe", null)
	assert_eq(GameState.farm.plots[0].state, Farm.PlotState.TILLED)
	assert_eq(GameState.location, "base")
	base.free()
	await tree.process_frame
