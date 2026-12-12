class_name ContentDB
extends RefCounted
## Carga todas las fichas de contenido de res://data.

var items: Dictionary = {}
var crops: Dictionary = {}
var recipes: Dictionary = {}
var upgrades: Dictionary = {}


func load_all(root := "res://data") -> void:
	items = _load_dir(root + "/items")
	crops = _load_dir(root + "/crops")
	recipes = _load_dir(root + "/recipes")
	upgrades = _load_dir(root + "/upgrades")


func item(id: String) -> ItemData:
	return items.get(id)


func crop(id: String) -> CropData:
	return crops.get(id)


func recipe(id: String) -> RecipeData:
	return recipes.get(id)


func upgrade(id: String) -> UpgradeData:
	return upgrades.get(id)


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
