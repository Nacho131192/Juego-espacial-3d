class_name ContentDB
extends RefCounted
## Carga todas las fichas de contenido de res://data.

var items: Dictionary = {}
var crops: Dictionary = {}
var recipes: Dictionary = {}
var upgrades: Dictionary = {}
var systems: Dictionary = {}
var stations: Dictionary = {}
var modules: Dictionary = {}
var ships: Dictionary = {}
## id de estación → id de su sistema.
var station_systems: Dictionary = {}


func load_all(root := "res://data") -> void:
	items = _load_dir(root + "/items")
	crops = _load_dir(root + "/crops")
	recipes = _load_dir(root + "/recipes")
	upgrades = _load_dir(root + "/upgrades")
	systems = _load_dir(root + "/systems")
	modules = _load_dir(root + "/modules")
	ships = _load_dir(root + "/ships")
	stations = {}
	station_systems = {}
	for s: SystemData in systems.values():
		for st: StationData in s.stations:
			stations[st.id] = st
			station_systems[st.id] = s.id


## Ficha de un objeto. Acepta claves con calidad ("pan_estelar#2").
func item(id: String) -> ItemData:
	return items.get(Stack.id_of(id))


func crop(id: String) -> CropData:
	return crops.get(id)


func recipe(id: String) -> RecipeData:
	return recipes.get(id)


func upgrade(id: String) -> UpgradeData:
	return upgrades.get(id)


## Nombre para mostrar de un objeto del inventario.
func label(key: String) -> String:
	var it := item(key)
	if it == null:
		return key
	var q := Stack.quality_of(key)
	return it.display_name if q == 0 else "%s (%s)" % [it.display_name, Stack.QUALITY_NAMES[q]]


func module(id: String) -> ModuleData:
	return modules.get(id)


func ship(id: String) -> ShipData:
	return ships.get(id)


func system(id: String) -> SystemData:
	return systems.get(id)


func station(id: String) -> StationData:
	return stations.get(id)


func station_system(station_id: String) -> String:
	return station_systems.get(station_id, "")


func crop_for_seed(seed_id: String) -> CropData:
	for c: CropData in crops.values():
		if c.seed_id == seed_id:
			return c
	return null


func _load_dir(path: String) -> Dictionary:
	var result := {}
	for file in ResourceLoader.list_directory(path + "/"):
		if not file.ends_with(".tres"):
			continue
		var res = load(path + "/" + file)
		if res != null and "id" in res:
			result[res.id] = res
	return result
