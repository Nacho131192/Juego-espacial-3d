extends "res://tests/test_case.gd"


func test_stack_keys():
	assert_eq(Stack.key("baya_escarcha", 0), "baya_escarcha")
	assert_eq(Stack.key("baya_escarcha", 1), "baya_escarcha#1")
	assert_eq(Stack.key("baya_escarcha", 2), "baya_escarcha#2")
	assert_eq(Stack.key("baya_escarcha", 7), "baya_escarcha#2", "la calidad se limita a 2")
	assert_eq(Stack.id_of("baya_escarcha#2"), "baya_escarcha")
	assert_eq(Stack.id_of("hierro"), "hierro")
	assert_eq(Stack.quality_of("hierro"), 0)
	assert_eq(Stack.quality_of("pan_estelar#1"), 1)
	assert_eq(Stack.quality_of("pan_estelar#x"), 0, "una clave rara no rompe nada")


func test_content_accepts_quality_keys():
	var db := ContentDB.new()
	db.load_all()
	assert_eq(db.item("pan_estelar#2").id, "pan_estelar")
	assert_eq(db.label("pan_estelar#2"), "Pan estelar (excelente)")
	assert_eq(db.label("pan_estelar#1"), "Pan estelar (buena)")
	assert_eq(db.label("pan_estelar"), "Pan estelar")
	assert_eq(db.item("no_existe#1"), null)
