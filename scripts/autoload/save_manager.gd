extends Node
## Guarda y carga la partida como JSON en user://.

var path := "user://savegame.json"


func save_game(data: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("No se pudo guardar la partida en %s" % path)
		return
	f.store_string(JSON.stringify(data, "\t"))


## Devuelve {} si no hay partida o el archivo está dañado.
func load_game() -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var text := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return {}
	return json.data


func has_save() -> bool:
	return not load_game().is_empty()
