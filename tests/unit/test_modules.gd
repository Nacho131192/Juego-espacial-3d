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


func test_starter_stats() -> void:
	var l := Loadout.from_ship(_db(), "caza")
	assert_eq(l.hold_capacity(), 20)
	assert_eq(l.max_hull(), 100)
	assert_eq(l.jump_base(), 10.0)
	assert_eq(l.speed_mult(), 1.0)
	assert_eq(l.mining_power(), 1.0)
	assert_eq(l.shield_max(), 0.0)
	assert_eq(l.energy_used(), 10.0)
	assert_eq(l.energy_total(), 12.0)
	assert_eq(l.tool_kinds(), ["laser_combate", "laser_minero"] as Array[String])
	assert_eq(l.slot_keys().size(), 8)


func test_fit_rules() -> void:
	var l := Loadout.from_ship(_db(), "caza")
	assert_true(l.why_not_fit("int_2", "bodega_3").begins_with("No cabe"), l.why_not_fit("int_2", "bodega_3"))
	assert_eq(l.why_not_fit("int_2", "pasaje_2"), "")
	assert_true(l.why_not_fit("core_planta", "planta_1a") != "", "los básicos piden el tamaño exacto")
	assert_true(l.why_not_fit("tool_0", "bodega_1") != "")
	assert_true(l.why_not_fit("core_motores", "planta_2c") != "", "cada básico es de su tipo")
	assert_true(l.why_not_fit("int_1", "escudo_3a").begins_with("Falta energía"), l.why_not_fit("int_1", "escudo_3a"))


func test_weaker_plant_refused() -> void:
	var l := Loadout.from_ship(_db(), "caza")
	assert_eq(l.why_not_fit("int_1", "escudo_2c"), "")
	l.mount("int_1", "escudo_2c")
	assert_eq(l.energy_used(), 12.0)
	assert_true(l.why_not_fit("int_2", "pasaje_2").begins_with("Falta energía"))
	assert_eq(l.why_not_fit("core_planta", "planta_2b"), "")
	assert_eq(l.mount("core_planta", "planta_2b"), "planta_2c")
	assert_eq(l.why_not_fit("int_2", "pasaje_2"), "")
	l.mount("int_2", "pasaje_2")
	assert_true(l.why_not_fit("core_planta", "planta_2c").begins_with("Falta energía"))
	assert_eq(l.unmount("core_planta"), "", "los básicos no se desmontan")
	assert_eq(l.passenger_seats(), 4)
	assert_eq(l.shield_max(), 60.0)


func test_dict_round_trip() -> void:
	var db := _db()
	var l := Loadout.from_ship(db, "caza")
	l.mount("int_1", "escudo_1b")
	assert_eq(Loadout.from_dict(db, l.to_dict()).to_dict(), l.to_dict())
	var d := l.to_dict()
	d["slots"]["int_1"] = "no_existe"
	var l2 := Loadout.from_dict(db, d)
	assert_eq(l2.module_at("int_1"), null)
	assert_eq(l2.slots["int_1"], "")
