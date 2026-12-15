extends SceneTree
## Genera las fichas de módulos (data/modules) y de las naves (data/ships).
## Uso: godot --headless --path . -s res://scripts/tools/gen_modules.gd
## Cifras: docs/superpowers/specs/2026-12-15-naves-y-modulos-design.md, apartado 5.4 (provisionales).

const RATINGS := ["C", "B", "A"]
const RATING_PRICE := {"C": 1.0, "B": 1.8, "A": 3.0}
const CORE_PRICE := [300, 800, 2000]
const PLANT := {"C": [8, 12, 16], "B": [10, 15, 20], "A": [12, 18, 24]}
const ENGINES := {"C": 1.0, "B": 1.08, "A": 1.15}
const JUMP := {"C": [8, 10, 12], "B": [9, 12, 14], "A": [10, 14, 16]}
const SHIELD_BASE := [30, 60, 100]
const SHIELD_RATING := {"C": 1.0, "B": 1.2, "A": 1.4}
const SHIELD_ENERGY := {"C": 1.0, "B": 1.5, "A": 2.0}
const SHIELD_PRICE := [600, 1500, 3000]
const SHIELD_PRICE_RATING := {"C": 1.0, "B": 1.5, "A": 2.0}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://data/modules")
	DirAccess.make_dir_recursive_absolute("res://data/ships")
	for size in [1, 2, 3]:
		for r: String in RATINGS:
			var base := int(CORE_PRICE[size - 1] * RATING_PRICE[r])
			_save(_mod("planta_%d%s" % [size, r.to_lower()], "Planta de energía %d%s" % [size, r],
				"Da %d de energía a los módulos." % PLANT[r][size - 1],
				"planta", "core", size, r, base, 0.0, PLANT[r][size - 1]))
			_save(_mod("motores_%d%s" % [size, r.to_lower()], "Motores %d%s" % [size, r],
				"Velocidad y giro × %s." % str(ENGINES[r]), "motores", "core", size, r, base,
				2.0 * size, ENGINES[r]))
			var jump := _mod("salto_%d%s" % [size, r.to_lower()], "Motor de salto %d%s" % [size, r],
				"Alcance de salto: %d años luz con la bodega vacía." % JUMP[r][size - 1],
				"salto", "core", size, r, int(base * 1.3), 2.0 * size, JUMP[r][size - 1])
			if size == 2 and r == "A":
				jump.price = 2500
				jump.requires = {"aleacion_titanio": 2, "ambar_estelar": 1, "circuitos": 2}
				jump.sold_at_kinds = ["industrial"] as Array[String]
				jump.description += " Pide 2 aleaciones de titanio, 2 circuitos y 1 ámbar estelar."
			_save(jump)
			var pts: float = SHIELD_BASE[size - 1] * SHIELD_RATING[r]
			_save(_mod("escudo_%d%s" % [size, r.to_lower()], "Escudo %d%s" % [size, r],
				"%d puntos de escudo: recibe el daño antes que el casco." % roundi(pts),
				"escudo", "internal", size, r, int(SHIELD_PRICE[size - 1] * SHIELD_PRICE_RATING[r]),
				size * SHIELD_ENERGY[r], pts))
		_save(_mod("bodega_%d" % size, "Bodega (tamaño %d)" % size, "%d huecos de carga." % [5, 10, 20][size - 1],
			"bodega", "internal", size, "", [300, 700, 1500][size - 1], 0.0, [5, 10, 20][size - 1]))
		_save(_mod("blindaje_%d" % size, "Blindaje (tamaño %d)" % size, "+%d de casco máximo." % (50 * size),
			"blindaje", "internal", size, "", 1800 * size, 0.0, 50 * size))
	_save(_mod("pasaje_2", "Módulo de pasaje", "4 plazas para pasajeros.", "pasaje", "internal", 2, "", 900, 1.0, 4))
	_save(_mod("laser_combate_1", "Láser de combate", "Dispara a naves enemigas.", "laser_combate", "tool", 1, "", 500, 1.0, 1))
	_save(_mod("laser_minero_1", "Láser minero", "Rompe asteroides y saca mineral.", "laser_minero", "tool", 1, "", 400, 1.0, 1))
	_save(_mod("laser_minero_mk2_1", "Láser minero Mk2", "Rompe los asteroides el doble de rápido.",
		"laser_minero", "tool", 1, "", 1200, 1.5, 2))
	var caza := ShipData.new()
	caza.id = "caza"
	caza.display_name = "Caza"
	caza.description = "La nave vieja que heredaste: pequeña y ágil, sirve para un poco de todo."
	caza.price = 4000
	caza.hull = 100
	caza.core_size = 2
	caza.tool_sizes = [1, 1] as Array[int]
	caza.internal_sizes = [3, 3, 2] as Array[int]
	caza.default_modules = {"core_planta": "planta_2c", "core_motores": "motores_2c",
		"core_salto": "salto_2c", "int_0": "bodega_3", "tool_0": "laser_combate_1", "tool_1": "laser_minero_1"}
	caza.collision_size = Vector3(4.6, 1.2, 4.2)
	caza.nozzles = [Vector3(-0.725, -0.025, 2.46), Vector3(0.725, -0.025, 2.46)] as Array[Vector3]
	caza.guns = [Vector3(-0.275, -0.14, -1.5), Vector3(0.275, -0.14, -1.5)] as Array[Vector3]
	caza.engine_light_pos = Vector3(0, 0.1, 3.6)
	ResourceSaver.save(caza, "res://data/ships/caza.tres")
	# Mula: nave pequeña de carga y minería, el doble de larga que el caza.
	var mula := ShipData.new()
	mula.id = "mula"
	mula.display_name = "Mula"
	mula.description = "Nave pequeña de carga y minería: más bodega y un hueco grande para el láser minero, pero lenta y pesada."
	mula.price = 7000
	mula.hull = 150
	mula.speed_mult = 0.8
	mula.turn_mult = 0.75
	mula.core_size = 2
	mula.tool_sizes = [2, 1] as Array[int]
	mula.internal_sizes = [3, 3, 3, 2] as Array[int]
	mula.default_modules = {"core_planta": "planta_2c", "core_motores": "motores_2c",
		"core_salto": "salto_2c", "int_0": "bodega_3", "int_1": "bodega_3",
		"tool_0": "laser_minero_1", "tool_1": "laser_combate_1"}
	mula.model_path = "res://assets/ships/nave_transporte.glb"
	mula.model_scale = 1.0
	mula.collision_size = Vector3(5.6, 2.0, 9.6)
	mula.nozzles = [Vector3(-1.35, 0.45, 4.6), Vector3(1.35, 0.45, 4.6),
		Vector3(-2.42, 0.31, 0.55), Vector3(2.42, 0.31, 0.55)] as Array[Vector3]
	mula.guns = [Vector3(-0.45, -0.3, -4.8), Vector3(0.45, -0.3, -4.8)] as Array[Vector3]
	mula.engine_light_pos = Vector3(0, 0.4, 5.8)
	# En la base: 17 m de largo (lo que mide la pista), cruzada sobre ella.
	mula.landed_scale = 1.7
	mula.landed_yaw = 90.0
	ResourceSaver.save(mula, "res://data/ships/mula.tres")
	print("fichas generadas")
	quit()


func _mod(id: String, name: String, desc: String, kind: String, slot: String, size: int,
		rating: String, price: int, energy: float, value: float) -> ModuleData:
	var m := ModuleData.new()
	m.id = id
	m.display_name = name
	m.description = desc
	m.kind = kind
	m.slot_type = slot
	m.size = size
	m.rating = rating
	m.price = price
	m.energy = energy
	m.value = value
	return m


func _save(m: ModuleData) -> void:
	ResourceSaver.save(m, "res://data/modules/%s.tres" % m.id)
