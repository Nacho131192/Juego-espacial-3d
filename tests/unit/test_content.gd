extends "res://tests/test_case.gd"


func _db() -> ContentDB:
	var db := ContentDB.new()
	db.load_all()
	return db


func test_loads_all_stage1_content():
	var db := _db()
	assert_eq(db.items.size(), 11)
	assert_eq(db.crops.size(), 3)
	assert_eq(db.recipes.size(), 3)
	assert_eq(db.upgrades.size(), 3)


func test_references_are_valid():
	var db := _db()
	for c: CropData in db.crops.values():
		assert_true(db.item(c.seed_id) != null, c.id)
		assert_true(db.item(c.harvest_id) != null, c.id)
	for r: RecipeData in db.recipes.values():
		assert_true(db.item(r.output_id) != null, r.id)
		for k in r.inputs:
			assert_true(db.item(k) != null, r.id + ":" + k)


func test_crop_for_seed():
	assert_eq(_db().crop_for_seed("semilla_helecho").id, "helecho")
	assert_eq(_db().crop_for_seed("hierro"), null)
