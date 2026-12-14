extends "res://tests/test_case.gd"


func _setup() -> Array:
	var db := ContentDB.new()
	db.load_all()
	var g := Galaxy.new()
	g.content = db
	return [db, g]


func test_no_crop_is_useless():
	var db: ContentDB = _setup()[0]
	var best := Balance.best_farm_per_day(db)
	for id: String in db.crops:
		var v := Balance.farm_per_day(db, id)
		assert_true(v >= best * 0.5, "%s da %.0f frente a %.0f" % [id, v, best])


func test_no_activity_dominates():
	var s := _setup()
	var db: ContentDB = s[0]
	var values := {
		"granja": Balance.best_farm_per_day(db),
		"minería segura": Balance.home_mining_per_day(db, 0),
		"minería peligrosa": Balance.home_mining_per_day(db, 1),
		"comercio": Balance.best_trade_per_day(db, s[1]),
	}
	var lo: float = values.values().min()
	var hi: float = values.values().max()
	assert_true(lo > 0.0, str(values))
	assert_true(hi <= lo * 2.0, str(values))


func test_trade_pays_the_fuel():
	var s := _setup()
	var db: ContentDB = s[0]
	# Toda exclusiva tiene al menos un destino a un salto donde llevarla da beneficio tras pagar las células.
	for it: ItemData in db.items.values():
		if it.group == "exclusiva":
			assert_true(Balance.best_route(db, s[1], it.id).profit > 0.0, it.id)


func test_factory_adds_value():
	var db: ContentDB = _setup()[0]
	for r: RecipeData in db.recipes.values():
		var cost := 0
		for k in r.inputs:
			cost += db.item(k).base_price * int(r.inputs[k])
		assert_true(db.item(r.output_id).base_price * r.output_qty > cost, r.id)
