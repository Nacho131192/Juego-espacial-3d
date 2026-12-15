extends "res://tests/test_case.gd"


func _db() -> ContentDB:
	var db := ContentDB.new()
	db.load_all()
	return db


func test_modules_load() -> void:
	var db := _db()
	var counts := {}
	for m: ModuleData in db.modules.values():
		counts[m.kind] = int(counts.get(m.kind, 0)) + 1
	for kind in ["planta", "motores", "salto", "escudo"]:
		assert_eq(counts.get(kind, 0), 9, kind)
	assert_eq(counts.get("bodega", 0), 3)
	assert_eq(counts.get("blindaje", 0), 3)
	assert_eq(counts.get("pasaje", 0), 1)
	assert_eq(int(counts.get("laser_combate", 0)) + int(counts.get("laser_minero", 0)), 3)
	assert_eq(db.modules.size(), 46)
	assert_eq(db.module("planta_2a").value, 18.0)
	assert_eq(db.module("salto_2a").value, 14.0)
	assert_eq(db.module("salto_1a").value, 10.0)
	assert_eq(db.module("bodega_3").value, 20.0)
	assert_eq(db.module("escudo_2b").value, 72.0)
	assert_eq(db.module("escudo_2b").energy, 3.0)
	assert_eq(db.module("pasaje_2").value, 4.0)
	assert_eq(db.module("pasaje_2").size, 2)
	assert_eq(db.module("laser_minero_mk2_1").energy, 1.5)


func test_jump_2a_keeps_materials() -> void:
	var m := _db().module("salto_2a")
	assert_eq(m.requires, {"aleacion_titanio": 2, "ambar_estelar": 1, "circuitos": 2})
	assert_eq(m.sold_at_kinds, ["industrial"] as Array[String])


func test_caza_sheet() -> void:
	var s := _db().ship("caza")
	assert_true(s != null, "falta la ficha del caza")
	if s == null:
		return
	assert_eq(s.core_size, 2)
	assert_eq(s.tool_sizes, [1, 1] as Array[int])
	assert_eq(s.internal_sizes, [3, 3, 2] as Array[int])
	assert_eq(s.hull, 100)
	assert_eq(s.default_modules, {"core_planta": "planta_2c", "core_motores": "motores_2c",
		"core_salto": "salto_2c", "int_0": "bodega_3", "tool_0": "laser_combate_1", "tool_1": "laser_minero_1"})
