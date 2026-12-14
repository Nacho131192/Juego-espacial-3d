extends "res://tests/test_case.gd"


func _galaxy() -> Galaxy:
	var db := ContentDB.new()
	db.load_all()
	var g := Galaxy.new()
	g.content = db
	return g


func test_costs_and_range():
	var g := _galaxy()
	assert_true(absf(g.distance("brasa", "cuna_verde") - sqrt(45.0)) < 0.001)
	assert_eq(g.jump_cost("brasa", "cuna_verde"), 2)
	assert_eq(g.jump_cost("relicario", "umbral"), 3)
	assert_eq(g.jump_range(10.0, 1.0), 7.0)
	assert_eq(g.jump_range(10.0, 0.0), 10.0)
	assert_eq(g.jump_range(10.0, 2.0), 7.0, "la ocupación se limita a 1")


func test_full_hold_blocks_escarcha():
	var g := _galaxy()
	var d := g.distance("brasa", "escarcha")
	assert_true(d <= g.jump_range(10.0, 0.0))
	assert_false(d <= g.jump_range(10.0, 1.0))


func test_umbral_out_of_base_range():
	var g := _galaxy()
	for id in g.content.systems:
		if id != "umbral":
			assert_true(g.distance(id, "umbral") > 10.0, id)


func test_frontier_not_one_jump_from_home():
	var g := _galaxy()
	for id in ["caldera", "velo_violeta", "ceniza", "relicario"]:
		assert_true(g.distance("brasa", id) > 10.0, id)


func test_recharge_and_sellers():
	var g := _galaxy()
	assert_true(g.can_recharge("cuna_verde"))
	assert_true(g.can_recharge("encrucijada"))
	assert_false(g.can_recharge("brasa"))
	assert_false(g.can_recharge("velo_violeta"))
	assert_true(g.sells_cells("ceniza"))
	assert_false(g.sells_cells("relicario"))
	assert_eq(g.cell_station("yunque").id, "taller_yunque")
	assert_eq(g.cell_station("cuna_verde"), null)


func test_tow_route_from_relicario():
	var g := _galaxy()
	assert_eq(g.hops_to_cells("relicario", 10.0), ["relicario", "escarcha", "brasa"])
	assert_eq(g.hops_to_cells("brasa", 10.0), ["brasa"])
	assert_eq(g.hops_to_cells("umbral", 10.0), [], "sin ruta con el alcance base")
	assert_eq(g.tow_cost(2), 270)
	assert_eq(g.tow_cost(0), 150)


func test_would_strand():
	var g := _galaxy()
	assert_true(g.would_strand("relicario", 0, 10.0))
	assert_false(g.would_strand("relicario", 2, 10.0))
	assert_false(g.would_strand("caldera", 0, 10.0))
	assert_false(g.would_strand("yunque", 0, 10.0))
	assert_true(g.would_strand("relicario", 2, 8.0), "Escarcha queda fuera de alcance")


func test_neighbors():
	var g := _galaxy()
	assert_eq(g.neighbors("relicario", 10.0), ["escarcha"])
	assert_true("cuna_verde" in g.neighbors("brasa", 10.0))
