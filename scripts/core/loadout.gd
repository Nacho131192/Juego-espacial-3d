class_name Loadout
extends RefCounted
## Una nave equipada: qué módulo hay en cada hueco, qué cabe, cuánta energía
## gasta y las estadísticas que salen de todo ello. No toca la partida.
## Ver docs/superpowers/specs/2026-12-15-naves-y-modulos-design.md (apartado 5).

const CORE_KEYS := {"core_planta": "planta", "core_motores": "motores", "core_salto": "salto"}
const KIND_NAMES := {"planta": "la planta de energía", "motores": "los motores", "salto": "el motor de salto"}

var ship_id := ""
## Clave de hueco -> id de módulo ("" si está vacío).
var slots: Dictionary = {}
var content: ContentDB


static func from_ship(db: ContentDB, id: String) -> Loadout:
	var l := Loadout.new()
	l.content = db
	l.ship_id = id
	for key in l.slot_keys():
		l.slots[key] = ""
	var ship := db.ship(id)
	if ship:
		for key: String in ship.default_modules:
			if l.slots.has(key) and db.module(str(ship.default_modules[key])) != null:
				l.slots[key] = str(ship.default_modules[key])
	return l


## Carga una nave guardada. Los módulos que ya no existen dejan el hueco vacío;
## un básico que falta se rellena con el de serie.
static func from_dict(db: ContentDB, d: Dictionary) -> Loadout:
	var l := Loadout.from_ship(db, str(d.get("ship_id", "caza")))
	var saved: Dictionary = d.get("slots", {})
	for key in l.slot_keys():
		if not saved.has(key):
			continue
		var id := str(saved[key])
		var m := db.module(id)
		if m != null and l.slot_type(key) == m.slot_type:
			l.slots[key] = id
		elif not CORE_KEYS.has(key):
			l.slots[key] = ""
	return l


func to_dict() -> Dictionary:
	return {"ship_id": ship_id, "slots": slots.duplicate()}


func ship() -> ShipData:
	return content.ship(ship_id)


## Claves de hueco en orden: básicos, herramientas, internos.
func slot_keys() -> Array[String]:
	var out: Array[String] = ["core_planta", "core_motores", "core_salto"]
	var s := ship()
	if s == null:
		return out
	for i in s.tool_sizes.size():
		out.append("tool_%d" % i)
	for i in s.internal_sizes.size():
		out.append("int_%d" % i)
	return out


func slot_type(key: String) -> String:
	if key.begins_with("core_"):
		return "core"
	return "tool" if key.begins_with("tool_") else "internal"


func slot_size(key: String) -> int:
	var s := ship()
	if s == null:
		return 0
	if key.begins_with("core_"):
		return s.core_size
	var i := key.get_slice("_", 1).to_int()
	var sizes: Array[int] = s.tool_sizes if key.begins_with("tool_") else s.internal_sizes
	return sizes[i] if i < sizes.size() else 0


func module_at(key: String) -> ModuleData:
	return content.module(str(slots.get(key, "")))


## "" si el módulo cabe en el hueco; si no, el motivo.
func why_not_fit(key: String, module_id: String) -> String:
	var m := content.module(module_id)
	if m == null or not slots.has(key):
		return "Ese módulo no existe"
	var size := slot_size(key)
	if slot_type(key) != m.slot_type:
		return "Este hueco es para %s" % {"core": "piezas básicas", "tool": "herramientas", "internal": "módulos internos"}[slot_type(key)]
	if CORE_KEYS.has(key):
		if m.kind != CORE_KEYS[key]:
			return "Este hueco es para %s" % KIND_NAMES[CORE_KEYS[key]]
		if m.size != size:
			return "No cabe: este hueco básico es de tamaño %d" % size
	elif m.size > size:
		return "No cabe: hueco de tamaño %d" % size
	# Energía con el módulo nuevo en lugar del que hay.
	var old := module_at(key)
	var used := energy_used() - (old.energy if old else 0.0) + m.energy
	var total := m.value if m.kind == "planta" else energy_total()
	if used > total + 0.001:
		return "Falta energía: %s de %s" % [_num(used), _num(total)]
	return ""


## Monta el módulo (sin comprobar: usa why_not_fit antes). Devuelve el id que había.
func mount(key: String, module_id: String) -> String:
	var old := str(slots.get(key, ""))
	slots[key] = module_id
	return old


## Desmonta lo que hay en el hueco y devuelve su id. Los básicos no se desmontan.
func unmount(key: String) -> String:
	if CORE_KEYS.has(key) or not slots.has(key):
		return ""
	var old := str(slots[key])
	slots[key] = ""
	return old


func _mounted() -> Array[ModuleData]:
	var out: Array[ModuleData] = []
	for key in slot_keys():
		var m := module_at(key)
		if m:
			out.append(m)
	return out


func _sum(kind: String) -> float:
	var total := 0.0
	for m in _mounted():
		if m.kind == kind:
			total += m.value
	return total


func energy_used() -> float:
	var total := 0.0
	for m in _mounted():
		total += m.energy
	return total


func energy_total() -> float:
	var m := module_at("core_planta")
	return m.value if m else 0.0


func hold_capacity() -> int:
	return roundi(_sum("bodega"))


func max_hull() -> int:
	var s := ship()
	return (s.hull if s else 100) + roundi(_sum("blindaje"))


func jump_base() -> float:
	var m := module_at("core_salto")
	return m.value if m else 0.0


func speed_mult() -> float:
	var s := ship()
	var m := module_at("core_motores")
	return (s.speed_mult if s else 1.0) * (m.value if m else 1.0)


func turn_mult() -> float:
	var s := ship()
	var m := module_at("core_motores")
	return (s.turn_mult if s else 1.0) * (m.value if m else 1.0)


## Suma de los láseres mineros montados.
func mining_power() -> float:
	return _sum("laser_minero")


func shield_max() -> float:
	return _sum("escudo")


func passenger_seats() -> int:
	return roundi(_sum("pasaje"))


## Tipos de herramienta montados, sin repetir, en orden de hueco.
func tool_kinds() -> Array[String]:
	var out: Array[String] = []
	for key in slot_keys():
		if slot_type(key) != "tool":
			continue
		var m := module_at(key)
		if m and not m.kind in out:
			out.append(m.kind)
	return out


static func _num(v: float) -> String:
	var s := ("%.1f" % v).replace(".", ",")
	return s.trim_suffix(",0")
