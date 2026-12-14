extends "res://tests/test_case.gd"


func _db() -> ContentDB:
	var db := ContentDB.new()
	db.load_all()
	return db


func test_loads_all_content():
	var db := _db()
	assert_eq(db.items.size(), 40)
	assert_eq(db.crops.size(), 7)
	assert_eq(db.recipes.size(), 10)


func test_new_items_and_groups():
	var db := _db()
	assert_eq(db.item("trigo_solar").group, "comida")
	assert_eq(db.item("trigo_solar").base_price, 38)
	assert_eq(db.item("flor_nebulosa").group, "lujo")
	assert_eq(db.item("flor_nebulosa").fresh_days, 1)
	assert_eq(db.item("celula_energia").group, "energia")
	assert_eq(db.item("brote_estelar").fresh_days, 3)
	assert_eq(db.item("helecho_plasma").fresh_days, 2)
	assert_eq(db.item("calabaza_vacio").fresh_days, 0)
	assert_eq(db.item("hierro").group, "minerales")
	assert_eq(db.item("placa_metal").group, "piezas")
	assert_eq(db.item("queso_algas").exclusive_origin, "cuna_verde")
	assert_eq(db.item("queso_algas").group, "exclusiva")
	assert_eq(db.item("abono").group, "otros")
	assert_eq(db.recipe("perfume").inputs, {"flor_nebulosa": 2, "fluorita_vacio": 1})
	assert_eq(db.recipe("abono").output_qty, 2)
	assert_eq(db.recipe("mermelada").minutes, 90)
	assert_eq(db.crop("baya").regrow_days, 2)
	assert_true(db.crop("baya").regrows)
	assert_eq(db.crop("flor").days_to_grow, 7)
	assert_eq(db.crop_for_seed("semilla_trigo").id, "trigo")


func test_every_sellable_item_has_group():
	var db := _db()
	var groups := ["comida", "minerales", "piezas", "lujo", "energia", "exclusiva", "otros"]
	var exclusives := 0
	for it: ItemData in db.items.values():
		if it.category == "semilla":
			continue
		assert_true(it.group in groups, it.id + " sin grupo")
		if it.group == "exclusiva":
			exclusives += 1
			assert_true(db.system(it.exclusive_origin) != null, it.id)
	assert_eq(exclusives, 8)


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
