extends "res://tests/test_case.gd"

const HelpScript := preload("res://scripts/ui/controls_help.gd")


func test_every_listed_action_exists_and_has_a_key_label():
	for context in ["space", "base", "station"]:
		var entries: Array = HelpScript.ENTRIES[context]
		assert_true(entries.size() > 0, context)
		for e in entries:
			for action in e.get("actions", []):
				assert_true(InputMap.has_action(action), "%s: falta la acción %s" % [context, action])
			assert_true(HelpScript.keys_label(e) != "", "%s: %s sin tecla" % [context, e["text"]])


func test_key_labels_are_readable():
	assert_eq(HelpScript.key_name(KEY_UP), "↑")
	assert_eq(HelpScript.key_name(KEY_SPACE), "Espacio")
	assert_eq(HelpScript.key_name(KEY_W), "W")


func test_toggle_pauses_and_resumes():
	var tree := Engine.get_main_loop() as SceneTree
	var help = tree.root.get_node("ControlsHelp")
	help.open("space")
	assert_true(help.is_open())
	assert_true(tree.paused)
	help.close()
	assert_false(help.is_open())
	assert_false(tree.paused)


func test_first_visit_to_space_shows_controls_once():
	var tree := Engine.get_main_loop() as SceneTree
	var help = tree.root.get_node("ControlsHelp")
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	var space = preload("res://scenes/space/space.tscn").instantiate()
	tree.root.add_child(space)
	await tree.process_frame
	assert_true(help.is_open(), "no se abrió la primera vez")
	assert_true(GameState.flags.get("help_seen_space", false))
	help.close()
	space.free()
	await tree.process_frame


func test_base_shows_controls_after_intro_letter():
	var tree := Engine.get_main_loop() as SceneTree
	var help = tree.root.get_node("ControlsHelp")
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	var base = preload("res://scenes/base/base.tscn").instantiate()
	tree.root.add_child(base)
	await tree.process_frame
	assert_false(help.is_open(), "no debe tapar la carta")
	var letter = base.get_node("HUD").get_child(base.get_node("HUD").get_child_count() - 1)
	letter.close()
	await tree.process_frame
	assert_true(help.is_open(), "no se abrió tras la carta")
	assert_true(GameState.flags.get("help_seen_base", false))
	help.close()
	base.free()
	await tree.process_frame
