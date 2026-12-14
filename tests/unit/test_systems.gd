extends "res://tests/test_case.gd"


func _db() -> ContentDB:
	var db := ContentDB.new()
	db.load_all()
	return db


func test_ten_systems_loaded():
	var db := _db()
	assert_eq(db.systems.size(), 10)
	assert_eq(db.system("brasa").scene_override, "res://scenes/space/space.tscn")
	assert_eq(db.system("cuna_verde").scene_override, "")
	assert_eq(db.station("ojo_de_ambar").display_name, "Estación Mercante Ojo de Ámbar")
	assert_eq(db.system("brasa").display_name, "Brasa")


func test_station_ids_unique_and_cell_sellers():
	var db := _db()
	var seen := {}
	var sellers: Array[String] = []
	for s: SystemData in db.systems.values():
		for st: StationData in s.stations:
			assert_false(seen.has(st.id), "estación repetida " + st.id)
			seen[st.id] = true
			if st.sells_cells:
				sellers.append(st.id)
	sellers.sort()
	assert_eq(sellers, ["bastion_ceniza", "mercado_encrucijada", "ojo_de_ambar", "taller_yunque"])
	assert_eq(seen.size(), 9)
	assert_eq(db.station("bastion_ceniza").cell_price_factor, 2.5)
	assert_eq(db.station("ojo_de_ambar").cell_price_factor, 1.5)


func test_map_positions_and_zones():
	var db := _db()
	assert_eq(db.system("caldera").map_position, Vector2(13, -6))
	assert_eq(db.system("umbral").map_position, Vector2(19, 16))
	assert_eq(db.system("brasa").map_position, Vector2.ZERO)
	var nucleo := 0
	for s: SystemData in db.systems.values():
		if s.zone == "nucleo":
			nucleo += 1
	assert_eq(nucleo, 5)


func test_sheet_contents():
	var db := _db()
	var e := db.system("encrucijada")
	assert_eq(e.planets.size(), 3)
	assert_eq(e.stations.size(), 2)
	assert_eq(e.belts[0].count, 50)
	assert_eq(e.star_type, "gigante_amarilla")
	var y := db.system("yunque")
	assert_eq(y.pirate_count, 4)
	assert_eq(y.danger, 2)
	assert_eq(db.system("relicario").stations.size(), 0)
	assert_eq(db.system("brasa").belts[0].count, 120)
	assert_eq(db.system("brasa").belts[1].count, 40)
	for s: SystemData in db.systems.values():
		assert_true(s.unique != "" and s.blurb != "", "textos de " + s.id)
