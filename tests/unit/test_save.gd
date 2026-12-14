extends "res://tests/test_case.gd"

const GameStateScript := preload("res://scripts/autoload/game_state.gd")
const SaveManagerScript := preload("res://scripts/autoload/save_manager.gd")
const TEST_PATH := "user://test_save2.json"


func _sm() -> Node:
	var sm = SaveManagerScript.new()
	sm.path = TEST_PATH
	if FileAccess.file_exists(TEST_PATH):
		DirAccess.remove_absolute(TEST_PATH)
	return sm


func _done(sm: Node) -> void:
	if FileAccess.file_exists(TEST_PATH):
		DirAccess.remove_absolute(TEST_PATH)
	sm.free()


func test_missing_file():
	var sm := _sm()
	assert_false(sm.has_save())
	assert_eq(sm.load_game(), {})
	_done(sm)


func test_corrupt_json():
	var sm := _sm()
	var f := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	f.store_string("{roto")
	f.close()
	assert_eq(sm.load_game(), {})
	assert_false(sm.has_save())
	_done(sm)


func test_save_and_load():
	var sm := _sm()
	sm.save_game({"credits": 5})
	assert_true(sm.has_save())
	assert_eq(int(sm.load_game().get("credits", 0)), 5)
	_done(sm)


func test_partial_dict_loads_defaults():
	var gs = GameStateScript.new()
	gs._ready()
	gs.load_dict({"credits": 77})
	assert_eq(gs.credits, 77)
	assert_eq(gs.hold.capacity, 20)
	assert_eq(gs.storage.capacity, 200)
	assert_eq(gs.clock.day, 1)
	gs.free()


func test_stage1_save_loads_in_brasa():
	var gs = GameStateScript.new()
	gs._ready()
	gs.load_dict({"version": 1, "credits": 77, "location": "space", "ship_position": [5, 6, 7]})
	assert_eq(gs.system_id, "brasa")
	assert_eq(gs.visited, ["brasa"])
	assert_eq(gs.debt, 0)
	assert_eq(gs.ship_position, Vector3(5, 6, 7))
	assert_true(gs.galaxy_seed != 0)
	gs.free()


func test_unknown_system_falls_back_to_brasa():
	var gs = GameStateScript.new()
	gs._ready()
	gs.load_dict({"system_id": "no_existe", "visited": ["no_existe", "yunque"], "debt": -5})
	assert_eq(gs.system_id, "brasa")
	assert_eq(gs.visited, ["brasa", "yunque"])
	assert_eq(gs.debt, 0)
	gs.free()


func test_v2_save_loads_with_default_markets():
	var gs = GameStateScript.new()
	gs._ready()
	gs.load_dict({"version": 2, "credits": 10, "system_id": "yunque",
		"market": {"variation": {"hierro": 1.05}, "sold": {"hierro": 9}}})
	gs.market.variation_range = 0.0
	gs.market.stations = {}
	assert_eq(gs.system_id, "yunque")
	assert_eq(gs.market.price(gs.content.station("ojo_de_ambar"), "hierro"), 12)
	assert_eq(int(gs.to_dict().version), 3)
	gs.free()
