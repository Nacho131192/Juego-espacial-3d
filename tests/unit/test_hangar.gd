extends "res://tests/test_case.gd"
## Varias naves en la base: la Mula y el caza, cada una con su equipo, su carga y su casco.


func _fresh() -> void:
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.location = "base"


func test_new_game_has_caza_and_mula() -> void:
	_fresh()
	assert_eq(GameState.ship.ship_id, "caza")
	assert_eq(GameState.owned_ship_ids(), ["caza", "mula"] as Array[String])


func test_mula_sheet_fits_its_energy() -> void:
	var l := Loadout.from_ship(GameState.content, "mula")
	assert_true(l.energy_used() <= l.energy_total(), "%s / %s" % [l.energy_used(), l.energy_total()])
	assert_eq(l.hold_capacity(), 40)
	assert_eq(l.max_hull(), 150)
	assert_eq(l.slot_keys().size(), 9)
	assert_true(l.speed_mult() < 1.0)
	assert_eq(GameState.content.ship("mula").model_path, "res://assets/ships/nave_transporte.glb")
	assert_true(ResourceLoader.exists(GameState.content.ship("mula").model_path))


func test_switch_keeps_each_ship_cargo() -> void:
	_fresh()
	GameState.hold.add("hierro", 5)
	assert_eq(GameState.switch_ship("mula"), "")
	assert_eq(GameState.ship.ship_id, "mula")
	assert_eq(GameState.hold.total(), 2, "solo sus dos células")
	assert_eq(GameState.hold.count("hierro"), 0)
	assert_eq(GameState.hold.capacity, 40)
	assert_eq(GameState.max_hull, 150)
	GameState.hold.add("cobre", 2)
	assert_eq(GameState.switch_ship("caza"), "")
	assert_eq(GameState.hold.count("hierro"), 5)
	assert_eq(GameState.hold.count("cobre"), 0)
	assert_eq(GameState.hold.capacity, 20)
	assert_eq(GameState.switch_ship("mula"), "")
	assert_eq(GameState.hold.count("cobre"), 2)


func test_switch_keeps_each_ship_hull_and_modules() -> void:
	_fresh()
	GameState.set_hull(60)
	GameState.ship.mount("int_1", "escudo_1c")
	assert_eq(GameState.switch_ship("mula"), "")
	assert_eq(GameState.hull, 150)
	assert_eq(GameState.ship.shield_max(), 0.0)
	assert_eq(GameState.switch_ship("caza"), "")
	assert_eq(GameState.hull, 60)
	assert_eq(GameState.ship.module_at("int_1").id, "escudo_1c")


func test_switch_only_at_base() -> void:
	_fresh()
	GameState.location = "space"
	assert_true(GameState.switch_ship("mula") != "")
	assert_eq(GameState.ship.ship_id, "caza")
	GameState.location = "base"
	assert_true(GameState.switch_ship("caza") != "", "ya estás en ella")
	assert_true(GameState.switch_ship("nave_que_no_existe") != "")


func test_switch_emits_ship_changed() -> void:
	_fresh()
	var seen := [0]
	var f := func() -> void: seen[0] += 1
	GameState.ship_changed.connect(f)
	GameState.switch_ship("mula")
	GameState.ship_changed.disconnect(f)
	assert_true(seen[0] > 0)


func test_save_round_trip_keeps_hangar() -> void:
	_fresh()
	GameState.hold.add("hierro", 3)
	GameState.switch_ship("mula")
	GameState.hold.add("cobre", 4)
	var d := GameState.to_dict()
	_fresh()
	GameState.load_dict(d)
	assert_eq(GameState.ship.ship_id, "mula")
	assert_eq(GameState.hold.count("cobre"), 4)
	assert_eq(GameState.hold.capacity, 40)
	assert_eq(GameState.switch_ship("caza"), "")
	assert_eq(GameState.hold.count("hierro"), 3)


func test_old_save_gets_the_mula() -> void:
	_fresh()
	var d := GameState.to_dict()
	d.erase("hangar")
	_fresh()
	GameState.load_dict(d)
	assert_eq(GameState.owned_ship_ids(), ["caza", "mula"] as Array[String])


const BaseScene := preload("res://scenes/base/base.tscn")


func _open_base() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	_fresh()
	GameState.flags["intro_seen"] = true
	GameState.flags["help_seen_base"] = true
	var base = BaseScene.instantiate()
	tree.root.add_child(base)
	await tree.physics_frame
	return base


func test_landed_ship_opens_hangar_and_switches_model() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var base = await _open_base()
	var landed = tree.get_first_node_in_group("landed_ship")
	assert_eq(landed.shown_ship_id(), "caza")
	landed.interact(null)
	await tree.process_frame
	var panel = base.hangar_panel()
	assert_true(panel != null, "no se abrió la ventana de naves")
	assert_eq(panel.ship_ids(), ["caza", "mula"] as Array[String])
	assert_true("En uso" in panel.card_text("caza"), panel.card_text("caza"))
	var use: Button = panel.use_button("mula")
	assert_true(use != null and not use.disabled)
	use.pressed.emit()
	await tree.process_frame
	assert_eq(GameState.ship.ship_id, "mula")
	assert_eq(landed.shown_ship_id(), "mula")
	assert_true(landed.has_node("Nave"))
	assert_true("En uso" in panel.card_text("mula"))
	assert_false(base.character.controls_enabled, "con la ventana abierta no se camina")
	panel.close()
	await tree.process_frame
	assert_true(base.character.controls_enabled)
	base.free()
	await tree.process_frame


func test_hangar_card_shows_cargo_and_stats() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var base = await _open_base()
	GameState.hold.add("hierro", 5)
	base.open_hangar()
	await tree.process_frame
	var panel = base.hangar_panel()
	var caza: String = panel.card_text("caza")
	assert_true("5 / 20" in caza, caza)
	var mula: String = panel.card_text("mula")
	assert_true("2 / 40" in mula, mula)
	assert_true("150" in mula, mula)
	panel.close()
	base.free()
	await tree.process_frame


func test_player_uses_ship_model_and_size() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	_fresh()
	GameState.switch_ship("mula")
	var player = preload("res://scenes/player.tscn").instantiate()
	tree.root.add_child(player)
	await tree.process_frame
	assert_eq((player.collision.shape as BoxShape3D).size, Vector3(5.6, 2.0, 9.6))
	assert_true(player.gun_left.position.z < -4.0)
	player.free()
	await tree.process_frame


func test_can_reach_the_landed_mula() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var base = await _open_base()
	GameState.switch_ship("mula")
	await tree.process_frame
	var landed: Node3D = tree.get_first_node_in_group("landed_ship")
	var box := (landed.get_node("Body/CollisionShape3D") as CollisionShape3D).shape as BoxShape3D
	var half_depth := minf(box.size.x, box.size.z) * 0.5
	# De pie justo delante del costado de la nave, mirándola.
	base.character.global_position = landed.global_position + Vector3(0, 0, half_depth + 0.6)
	base.character.model.look_at(landed.global_position, Vector3.UP)
	base.character._find_target()
	assert_eq(base.character._target, landed)
	base.free()
	await tree.process_frame


func test_remounting_armour_does_not_repair() -> void:
	_fresh()
	GameState.ship.mount("int_2", "blindaje_1")
	GameState.apply_ship()
	GameState.set_hull(40)
	GameState.location = "station"
	assert_eq(GameState.unmount_module("int_2"), "")
	assert_eq(GameState.mount_stored("int_2", "blindaje_1"), "")
	assert_true(GameState.hull <= 40, "casco %d" % GameState.hull)


func test_combat_laser_is_always_key_1() -> void:
	_fresh()
	GameState.switch_ship("mula")
	var player = preload("res://scenes/player.tscn").instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(player)
	assert_eq(player.bar_entries()[0], "laser_combate")
	assert_eq(player.laser_mode, "combat")
	player.free()


func test_mula_starts_with_cells() -> void:
	_fresh()
	GameState.switch_ship("mula")
	assert_true(GameState.cells() >= 2)


func test_switch_moves_character_out_of_the_bigger_ship() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var base = await _open_base()
	var landed: Node3D = tree.get_first_node_in_group("landed_ship")
	base.character.global_position = landed.global_position + Vector3(0, 0, 2.0)
	GameState.switch_ship("mula")
	await tree.process_frame
	var shape := landed.get_node("Body/CollisionShape3D") as CollisionShape3D
	var box := shape.shape as BoxShape3D
	var local: Vector3 = shape.global_transform.affine_inverse() * base.character.global_position
	var inside := absf(local.x) < box.size.x * 0.5 and absf(local.z) < box.size.z * 0.5
	assert_false(inside, "el personaje quedó dentro de la nave: %s" % local)
	base.free()
	await tree.process_frame
