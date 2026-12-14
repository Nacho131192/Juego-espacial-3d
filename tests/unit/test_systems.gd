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


func test_belt_minerals():
	var db := _db()
	assert_eq(db.system("yunque").belts[0].common_id, "cobre")
	assert_eq(db.system("yunque").belts[0].rare_id, "titanio")
	assert_eq(db.system("yunque").belts[0].rare_chance, 0.3)
	assert_eq(db.system("relicario").belts[0].rare_id, "ambar_estelar")
	assert_eq(db.system("escarcha").belts[0].common_id, "hielo")
	assert_eq(db.system("umbral").belts[0].common_id, "titanio")
	assert_eq(db.system("brasa").belts[0].rare_id, "cobre")
	assert_eq(db.system("brasa").belts[0].rare_chance, 0.25)
	assert_eq(db.system("brasa").belts[1].rare_chance, 1.0)
	for s: SystemData in db.systems.values():
		for b: BeltData in s.belts:
			assert_true(db.item(b.common_id) != null and db.item(b.rare_id) != null, s.id)


func test_station_market_sheets():
	var db := _db()
	var cuna := db.station("granero_cuna")
	assert_eq(cuna.produces, ["comida"])
	assert_eq(cuna.needs, ["minerales", "piezas"])
	assert_eq(cuna.sells_items, ["semilla_trigo", "queso_algas", "trigo_solar", "pan_estelar", "calabaza_vacio"])
	assert_eq(db.station("taller_yunque").sells_items, ["herramientas_forjadas", "placa_metal", "aleacion_titanio"])
	assert_eq(db.station("puesto_calima").sells_items, ["semilla_raiz", "sal_volcanica", "hierro", "cobre"])
	assert_eq(db.station("ojo_de_ambar").sells_items, ["semilla_brote", "semilla_calabaza", "semilla_helecho", "conserva_tio"])
	assert_eq(db.station("taller_yunque").produces, ["piezas"])
	assert_eq(db.station("taller_yunque").needs, ["comida"])
	assert_eq(db.station("bastion_ceniza").needs, ["lujo", "energia"])
	assert_true(db.station("mercado_encrucijada").sells_rumors)
	assert_false(db.station("ojo_de_ambar").sells_rumors)


func test_each_exclusive_sold_only_at_its_origin():
	var db := _db()
	for it: ItemData in db.items.values():
		if it.group != "exclusiva":
			continue
		var sellers := []
		for s: SystemData in db.systems.values():
			for st: StationData in s.stations:
				if it.id in st.sells_items:
					sellers.append(s.id)
		assert_eq(sellers, [it.exclusive_origin], it.id)


func test_every_seed_is_sold_somewhere():
	var db := _db()
	for c: CropData in db.crops.values():
		var found := false
		for st: StationData in db.stations.values():
			if c.seed_id in st.sells_items:
				found = true
		assert_true(found, c.seed_id)


func test_engine_upgrade_sheet():
	var db := _db()
	var u := db.upgrade("motor_salto")
	assert_eq(u.requires, {"aleacion_titanio": 2, "circuitos": 2, "ambar_estelar": 1})
	assert_eq(u.price, 2500)
	assert_eq(u.sold_at_kinds, ["industrial"])
	assert_eq(u.stat, "jump_range")
	assert_eq(u.value, 4.0)
	assert_eq(db.upgrades.size(), 4)
	assert_eq(db.upgrade("bodega_ampliada").sold_at_kinds, [])
