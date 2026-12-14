class_name Stack
extends RefCounted
## Claves de inventario con calidad. Un objeto normal usa su id ("pan_estelar");
## uno de calidad buena o excelente lleva la calidad detrás ("pan_estelar#1", "pan_estelar#2").
## Así el inventario no necesita saber nada de calidades.

const MAX_QUALITY := 2
const QUALITY_NAMES := ["", "buena", "excelente"]
## Cuánto más vale cada calidad al vender.
const QUALITY_FACTOR := [1.0, 1.25, 1.5]


## Grupos de mercancía que tienen calidad. Lo demás (células, abono, restos, minerales)
## es siempre "normal": una célula es una célula.
const GRADED_GROUPS := ["comida", "lujo", "piezas"]


static func is_graded(item: ItemData) -> bool:
	return item != null and item.group in GRADED_GROUPS


static func key(id: String, quality: int) -> String:
	var q := clampi(quality, 0, MAX_QUALITY)
	return id if q == 0 else "%s#%d" % [id, q]


static func id_of(stack_key: String) -> String:
	return stack_key.get_slice("#", 0)


static func quality_of(stack_key: String) -> int:
	if not "#" in stack_key:
		return 0
	var q := stack_key.get_slice("#", 1)
	return clampi(int(q), 0, MAX_QUALITY) if q.is_valid_int() else 0
