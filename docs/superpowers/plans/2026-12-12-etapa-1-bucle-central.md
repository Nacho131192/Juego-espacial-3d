# Etapa 1: El bucle central. Plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Objetivo:** convertir el prototipo de combate en el juego en miniatura de la Etapa 1. Un sistema solar con base caminable (huerto, fábrica, almacén y cama), una estación comercial, minería, piratas, días y guardado al dormir.

**Arquitectura:**
- La lógica de juego vive en clases puras `RefCounted`, testeables sin escenas: inventario, reloj, huerto, fábrica y mercado.
- Un autoload `GameState` las agrupa, hace avanzar el tiempo y aplica las reglas (dormir, desmayo, muerte, reparación). Otro autoload, `SaveManager`, lo serializa a JSON.
- Las escenas (menú, espacio, base y estación) solo leen y modifican `GameState`. Se cambia entre ellas con el autoload `SceneManager`, que hace un fundido.
- El contenido (objetos, cultivos, recetas y mejoras) son Resources `.tres` cargados por `ContentDB`.

**Tecnología:** Godot 4.8 estándar, GDScript, física Jolt e interpolación física (ya configuradas). No se usan addons externos: los tests van con un ejecutor propio mínimo.

**Diseño:** `docs/superpowers/specs/2026-12-12-juego-espacial-design.md` (secciones 9 y 12). Hay que leerlo junto a este plan.

## Restricciones globales

- **Sin commits ni push.** El autor decide cuándo se sube a GitHub. Los pasos de "commit" de la plantilla se sustituyen por "no se hace commit".
- **Ejecutable de Godot:** `/c/Users/Ignacio.Cortes/Desktop/Godot_v4.8-stable_win64_console.exe` (en adelante `$GODOT`).
- **Importar antes de testear** cuando se crean clases `class_name` o `.tres`: `"$GODOT" --headless --path . --import`.
- **Comando de tests:** `"$GODOT" --headless --path . -s res://tests/test_runner.gd`. Si todo pasa, la salida termina en `ALL PASSED` y el código de salida es 0.
- **Prueba de humo de escenas:** `"$GODOT" --headless --path . --quit-after 600` no debe imprimir `ERROR` ni `SCRIPT ERROR`.
- **Duración del día:** de 06:00 a 02:00 (1200 minutos de juego) en **900 s reales** (15 minutos).
- **Guardado:** **solo al dormir**, en la cama de la base, en la nave o al desmayarse. La muerte no guarda.
- **Desmayo:** se pierde el **5 %** de los créditos, con un máximo de 500. Despiertas donde estabas.
- **Muerte:** despiertas en la base, se vacía la bodega y la reparación cuesta `min(créditos, 300)`. Los créditos nunca quedan en negativo.
- **Mercado:** el precio de venta es `base × variación diaria (0,9–1,1) × 0,97^(unidades vendidas hoy)`, con un suelo de `base × 0,5`. Cada unidad se cobra a su propio precio.
- **Base:** 18 parcelas, 6 utilizables al principio. Reparar cuesta **10 placas de metal** y desbloquea las 18 parcelas y sube el almacén de 200 a 500.
- **Inicio:** 500 créditos. En el almacén: 10 semillas de brote estelar y 4 de calabaza de vacío. Bodega de 20, mochila de 30 y casco de 100.
- **Estilo del código:** identificadores en inglés, textos y comentarios en español. Nombres de acciones de entrada en español, como ya existen en `scripts/controls.gd`.
- **No copiar contenido de juegos existentes.** Todos los nombres son inventados.

## Puntos a vigilar en la revisión

1. **Inventario lleno.** Cosechar o recoger mineral sin espacio no debe hacer desaparecer el objeto: la cosecha no se hace y el fragmento sigue flotando. Tests: Tarea 2 (`add` parcial) y Tarea 4 (`harvest` devuelve vacío si no cabe).
2. **Partida guardada corrupta o antigua.** Un JSON roto o con claves que faltan no cuelga el juego: "Continuar" se desactiva o se usan valores por defecto. Test en la Tarea 7.
3. **El día acaba en cualquier escena** (menú de la estación, inventario abierto). El desmayo se aplica igual porque el reloj vive en `GameState`. Test en la Tarea 7.
4. **Morir o desmayarse con 0 créditos.** Los créditos nunca bajan de 0. Test en la Tarea 7.
5. **Vender muchas unidades de golpe.** El total es igual a la suma de vender una a una, para que no haya trucos de precio. Test en la Tarea 6.

---

## Mapa de archivos

| Archivo | Responsabilidad |
|---|---|
| `tests/test_runner.gd`, `tests/test_case.gd` | Ejecutor de tests mínimo y aserciones. |
| `tests/unit/test_*.gd` | Tests de cada clase de lógica. |
| `scripts/data/item_data.gd`, `crop_data.gd`, `recipe_data.gd`, `upgrade_data.gd` | Clases de ficha de contenido (Resource). |
| `data/items/*.tres`, `data/crops/*.tres`, `data/recipes/*.tres`, `data/upgrades/*.tres` | El contenido de la Etapa 1. |
| `scripts/core/content_db.gd` | Carga y consulta del contenido. |
| `scripts/core/inventory.gd` | Inventario con capacidad en unidades. |
| `scripts/core/game_clock.gd` | Reloj del día. |
| `scripts/core/farm.gd` | Parcelas y crecimiento. |
| `scripts/core/factory.gd` | Una máquina con recetas. |
| `scripts/core/market.gd` | Precios de la estación. |
| `scripts/autoload/game_state.gd` | Estado de la partida y reglas. |
| `scripts/autoload/save_manager.gd` | JSON en `user://`. |
| `scripts/autoload/scene_manager.gd` | Cambio de escena con fundido y mensajes a pantalla completa. |
| `scripts/controls.gd` (modificar) | Acciones nuevas. |
| `scenes/menu/main_menu.tscn` + `scripts/menu/main_menu.gd` | Nueva partida y continuar. |
| `scenes/space/space.tscn` + `scripts/space/space.gd` | Sistema solar (sustituye a `scenes/main.tscn`). |
| `scripts/space/space_hud.gd` | Reloj, créditos, casco, bodega, modo de láser y avisos. |
| `scripts/space/dock_zone.gd` | Zonas para atracar o aterrizar. |
| `scripts/space/ore_pickup.gd` | Fragmento de mineral con imán. |
| `scripts/player.gd`, `enemy.gd`, `asteroid.gd`, `bullet.gd` (modificar) | Láser minero, patrulla, drops y tipo de disparo. |
| `scenes/station/station.tscn` + `scripts/station/station.gd` | Menú de compraventa. |
| `scenes/base/base.tscn` + `scripts/base/base.gd` | Escena a pie. |
| `scenes/base/character.tscn` + `scripts/base/character.gd` | Personaje en tercera persona. |
| `scripts/base/interactable.gd` | Base común de los objetos con los que se interactúa con F. |
| `scripts/base/plot.gd`, `bed.gd`, `landed_ship.gd`, `storage_chest.gd`, `factory_machine.gd`, `repair_console.gd` | Interactuables. |
| `scenes/ui/transfer_ui.tscn` + `scripts/ui/transfer_ui.gd` | Pasar objetos entre dos inventarios. |
| `scenes/ui/factory_ui.tscn` + `scripts/ui/factory_ui.gd` | Elegir receta y recoger. |
| `scenes/ui/dialog_ui.tscn` + `scripts/ui/dialog_ui.gd` | Carta de introducción y mensajes. |
| Borrar al final: `scenes/main.tscn`, `scripts/main.gd` | Lo sustituye `space`. |

---

### Task 1: Ejecutor de tests y contenido de datos

**Archivos:**
- Crear: `tests/test_runner.gd`, `tests/test_case.gd`, `tests/unit/test_content.gd`
- Crear: `scripts/data/item_data.gd`, `scripts/data/crop_data.gd`, `scripts/data/recipe_data.gd`, `scripts/data/upgrade_data.gd`, `scripts/core/content_db.gd`
- Crear: un `.tres` por entrada de las tablas de abajo, llamado `data/<carpeta>/<id>.tres`

**Interfaces:**
- Produce:
  - `class_name ItemData extends Resource` con `@export var id: String`, `display_name: String`, `base_price: int`, `category: String` (`"semilla"`, `"cultivo"`, `"mineral"` o `"producto"`).
  - `class_name CropData extends Resource` con `id`, `seed_id`, `harvest_id: String`, `days_to_grow: int`, `regrows: bool`, `regrow_days: int`.
  - `class_name RecipeData extends Resource` con `id`, `display_name: String`, `inputs: Dictionary` (id → cantidad), `output_id: String`, `output_qty: int`, `minutes: int`.
  - `class_name UpgradeData extends Resource` con `id`, `display_name`, `description: String`, `price: int`, `stat: String` (`"hold_capacity"`, `"mining_power"` o `"max_hull"`), `value: float`.
  - `class_name ContentDB extends RefCounted` con:
    - `func load_all(root := "res://data") -> void`
    - `func item(id: String) -> ItemData`, `crop(id) -> CropData`, `recipe(id) -> RecipeData`, `upgrade(id) -> UpgradeData` (devuelven `null` si no existe)
    - `func crop_for_seed(seed_id: String) -> CropData`
    - `var items`, `crops`, `recipes`, `upgrades: Dictionary` (id → Resource)
  - `tests/test_case.gd`: `extends RefCounted` con `assert_eq(a, b, msg := "")`, `assert_true(c, msg := "")`, `assert_false(c, msg := "")` y `var failures: Array[String]`.

**Contenido** (valores fijados para la Etapa 1):

| item id | display_name | base_price | category |
|---|---|---|---|
| semilla_brote | Semilla de brote estelar | 20 | semilla |
| semilla_calabaza | Semilla de calabaza de vacío | 40 | semilla |
| semilla_helecho | Semilla de helecho de plasma | 70 | semilla |
| brote_estelar | Brote estelar | 45 | cultivo |
| calabaza_vacio | Calabaza de vacío | 110 | cultivo |
| helecho_plasma | Helecho de plasma | 60 | cultivo |
| hierro | Mineral de hierro | 12 | mineral |
| cristal | Cristal | 60 | mineral |
| placa_metal | Placa de metal | 40 | producto |
| celula_energia | Célula de energía | 260 | producto |
| conserva_espacial | Conserva espacial | 170 | producto |

| crop id | seed_id | harvest_id | days | regrows | regrow_days |
|---|---|---|---|---|---|
| brote | semilla_brote | brote_estelar | 2 | false | 0 |
| calabaza | semilla_calabaza | calabaza_vacio | 4 | false | 0 |
| helecho | semilla_helecho | helecho_plasma | 5 | true | 2 |

| recipe id | inputs | output | minutes |
|---|---|---|---|
| placas | hierro ×3 | placa_metal ×1 | 60 |
| celulas | helecho_plasma ×2, cristal ×1 | celula_energia ×1 | 240 |
| conservas | calabaza_vacio ×1 | conserva_espacial ×1 | 180 |

| upgrade id | display_name | price | stat | value |
|---|---|---|---|---|
| bodega_ampliada | Bodega ampliada | 1500 | hold_capacity | 40 |
| laser_minero_mk2 | Láser minero Mk2 | 1200 | mining_power | 2 |
| escudo_reforzado | Casco reforzado | 1800 | max_hull | 150 |

- [x] **Paso 1: Escribir el ejecutor y el test que falla**
  - `test_runner.gd` (`extends SceneTree`). Ejecuta los tests en la **primera llamada a `_process`**, no en `_initialize`, para que los autoloads ya existan. Cada método de test se llama con `await` (los tests de escenas esperan frames):
    1. Lista `res://tests/unit/` con `ResourceLoader.list_directory`.
    2. Para cada `test_*.gd`, lo instancia y llama a cada método que empiece por `test_` (de `get_method_list()`).
    3. Imprime `PASS <script>::<método>` o `FAIL ...` con los mensajes de `failures`.
    4. Al final imprime `ALL PASSED` o `N FAILED` y sale con `quit(0)` o `quit(1)`.
  - `test_content.gd`:

```gdscript
extends "res://tests/test_case.gd"

func _db() -> ContentDB:
	var db := ContentDB.new()
	db.load_all()
	return db

func test_loads_all_stage1_content():
	var db := _db()
	assert_eq(db.items.size(), 11)
	assert_eq(db.crops.size(), 3)
	assert_eq(db.recipes.size(), 3)
	assert_eq(db.upgrades.size(), 3)

func test_references_are_valid():
	var db := _db()
	for c: CropData in db.crops.values():
		assert_true(db.item(c.seed_id) != null, c.id)
		assert_true(db.item(c.harvest_id) != null, c.id)
	for r: RecipeData in db.recipes.values():
		assert_true(db.item(r.output_id) != null, r.id)
		for k in r.inputs: assert_true(db.item(k) != null, r.id + ":" + k)

func test_crop_for_seed():
	assert_eq(_db().crop_for_seed("semilla_helecho").id, "helecho")
	assert_eq(_db().crop_for_seed("hierro"), null)
```

- [x] **Paso 2: Ejecutar los tests y comprobar que fallan.** Importar y lanzar el comando de tests. Esperado: error de carga o `FAIL` (no existe `ContentDB`).
- [x] **Paso 3: Implementar las cuatro clases de datos, `ContentDB` y los 20 `.tres`.**
  - `load_all` recorre las cuatro subcarpetas con `ResourceLoader.list_directory`, que funciona también en juegos exportados, y filtra por `.tres`.
  - Cada `.tres` usa `[gd_resource type="Resource" script_class="ItemData" format=3]` con su `ext_resource` al script.
- [x] **Paso 4: Importar y ejecutar los tests.** Esperado: `ALL PASSED`.
- [x] **Paso 5:** sin commit (lo decide el autor).

### Task 2: Inventario

**Archivos:** crear `scripts/core/inventory.gd` y `tests/unit/test_inventory.gd`.

**Interfaces:**
- Produce `class_name Inventory extends RefCounted` con:
  - `var capacity: int` (unidades totales, 0 = sin límite) y `var items: Dictionary` (id → int)
  - `func _init(cap := 0)`
  - `func add(id: String, qty: int) -> int`: devuelve cuántas unidades entraron (puede ser parcial).
  - `func remove(id: String, qty: int) -> bool`: todo o nada.
  - `func count(id: String) -> int`, `func total() -> int`, `func free_space() -> int` (un número grande si `capacity == 0`), `func has_all(req: Dictionary) -> bool` y `func clear() -> void`
  - `func to_dict() -> Dictionary` y `func load_dict(d: Dictionary) -> void`, que tolera claves ausentes.
  - `signal changed`

- [x] **Paso 1: Escribir los tests que fallan**

```gdscript
extends "res://tests/test_case.gd"

func test_add_partial_when_full():
	var inv := Inventory.new(5)
	assert_eq(inv.add("hierro", 3), 3)
	assert_eq(inv.add("cristal", 4), 2)
	assert_eq(inv.count("cristal"), 2)
	assert_eq(inv.free_space(), 0)

func test_remove_all_or_nothing():
	var inv := Inventory.new()
	inv.add("hierro", 2)
	assert_false(inv.remove("hierro", 3))
	assert_eq(inv.count("hierro"), 2)
	assert_true(inv.remove("hierro", 2))
	assert_false(inv.items.has("hierro"))

func test_has_all():
	var inv := Inventory.new()
	inv.add("helecho_plasma", 2); inv.add("cristal", 1)
	assert_true(inv.has_all({"helecho_plasma": 2, "cristal": 1}))
	assert_false(inv.has_all({"cristal": 2}))

func test_roundtrip_and_tolerant_load():
	var inv := Inventory.new(20)
	inv.add("hierro", 7)
	var copy := Inventory.new()
	copy.load_dict(inv.to_dict())
	assert_eq(copy.capacity, 20)
	assert_eq(copy.count("hierro"), 7)
	copy.load_dict({})
	assert_eq(copy.total(), 0)
```

- [x] **Paso 2: Ejecutar y comprobar que fallan.**
- [x] **Paso 3: Implementar `Inventory`.** Emite `changed` en cada modificación. JSON convierte los int en float, así que `load_dict` los convierte de vuelta con `int()`.
- [x] **Paso 4: Ejecutar y comprobar que pasan.**
- [x] **Paso 5:** sin commit.

### Task 3: Reloj del día

**Archivos:** crear `scripts/core/game_clock.gd` y `tests/unit/test_game_clock.gd`.

**Interfaces:**
- Produce `class_name GameClock extends RefCounted` con:
  - `const DAY_START := 360` (06:00), `const DAY_LENGTH := 1200` (minutos hasta las 02:00), `const REAL_SECONDS_PER_DAY := 900.0`
  - `var day := 1` y `var minute_of_day := 360.0` (de 360 a 1560; más de 1440 significa madrugada)
  - `func tick(real_seconds: float) -> float`: avanza y devuelve los minutos de juego transcurridos, sin pasar de 1560.
  - `func is_over() -> bool` (llega a 1560)
  - `func minutes_until_morning() -> float`: minutos hasta las 06:00 del día siguiente (1800 − minute_of_day).
  - `func start_next_day() -> void`: `day += 1`, minuto 360.
  - `func time_string() -> String` (`"14:05"`, con la hora módulo 24)
  - `func daylight() -> float`: 0 = noche, 1 = mediodía, para la luz de la base.
  - `to_dict()` y `load_dict(d)`.

- [x] **Paso 1: Escribir los tests que fallan**

```gdscript
extends "res://tests/test_case.gd"

func test_full_day_takes_900_seconds():
	var c := GameClock.new()
	var m := c.tick(450.0)
	assert_eq(int(m), 600)
	assert_false(c.is_over())
	c.tick(450.0)
	assert_true(c.is_over())
	assert_eq(c.time_string(), "02:00")

func test_clamps_at_end():
	var c := GameClock.new()
	assert_eq(int(c.tick(5000.0)), 1200)

func test_next_day_and_morning_gap():
	var c := GameClock.new()
	c.tick(900.0)
	assert_eq(int(c.minutes_until_morning()), 240)
	c.start_next_day()
	assert_eq(c.day, 2)
	assert_eq(c.time_string(), "06:00")
```

- [x] **Paso 2: Ejecutar y comprobar que fallan.**
- [x] **Paso 3: Implementar `GameClock`.**
- [x] **Paso 4: Ejecutar y comprobar que pasan.**
- [x] **Paso 5:** sin commit.

### Task 4: Huerto

**Archivos:** crear `scripts/core/farm.gd` y `tests/unit/test_farm.gd`.

**Interfaces:**
- Consume `ContentDB` (Tarea 1) e `Inventory` (Tarea 2).
- Produce `class_name Farm extends RefCounted` con:
  - `enum PlotState { EMPTY, TILLED, PLANTED }`
  - `const TOTAL_PLOTS := 18` y `var unlocked := 6`
  - `var plots: Array[Dictionary]`, donde cada parcela es `{state, crop_id, days_grown, watered}`
  - `var content: ContentDB`
  - `func till(i: int) -> bool`: EMPTY → TILLED; solo `i < unlocked`.
  - `func plant(i: int, seed_id: String, from: Inventory) -> bool`: necesita TILLED y una semilla en `from`, que se consume.
  - `func water(i: int) -> bool`: solo PLANTED.
  - `func is_ready(i: int) -> bool`
  - `func harvest(i: int, into: Inventory) -> String`: devuelve el id cosechado, o `""` si no está lista o no cabe.
    - Si el cultivo rebrota, la parcela sigue PLANTED con `days_grown = days_to_grow - regrow_days`.
    - Si no, vuelve a TILLED.
  - `func advance_day() -> void`: las regadas suman 1 día y se pone `watered = false` en todas.
  - `func unlock_all() -> void`, `to_dict()` y `load_dict(d)`.

- [x] **Paso 1: Escribir los tests que fallan**

```gdscript
extends "res://tests/test_case.gd"

func _farm() -> Farm:
	var db := ContentDB.new(); db.load_all()
	var f := Farm.new(); f.content = db
	return f

func test_grow_needs_water():
	var f := _farm(); var bag := Inventory.new(); bag.add("semilla_brote", 1)
	assert_true(f.till(0)); assert_true(f.plant(0, "semilla_brote", bag))
	assert_eq(bag.count("semilla_brote"), 0)
	f.advance_day()                      # sin regar: no crece
	f.water(0); f.advance_day()
	assert_false(f.is_ready(0))
	f.water(0); f.advance_day()
	assert_true(f.is_ready(0))
	assert_eq(f.harvest(0, bag), "brote_estelar")
	assert_eq(f.plots[0].state, Farm.PlotState.TILLED)

func test_locked_plots():
	var f := _farm()
	assert_false(f.till(6))
	f.unlock_all()
	assert_true(f.till(17))

func test_harvest_blocked_when_inventory_full():
	var f := _farm(); var bag := Inventory.new(1); bag.add("semilla_brote", 1)
	f.till(0); f.plant(0, "semilla_brote", bag)
	for d in 2: f.water(0); f.advance_day()
	bag.add("hierro", 1)
	assert_eq(f.harvest(0, bag), "")
	assert_true(f.is_ready(0))

func test_regrowing_crop():
	var f := _farm(); var bag := Inventory.new(); bag.add("semilla_helecho", 1)
	f.till(0); f.plant(0, "semilla_helecho", bag)
	for d in 5: f.water(0); f.advance_day()
	assert_eq(f.harvest(0, bag), "helecho_plasma")
	assert_eq(f.plots[0].state, Farm.PlotState.PLANTED)
	for d in 2: f.water(0); f.advance_day()
	assert_true(f.is_ready(0))
```

- [x] **Paso 2: Ejecutar y comprobar que fallan.**
- [x] **Paso 3: Implementar `Farm`.**
- [x] **Paso 4: Ejecutar y comprobar que pasan.**
- [x] **Paso 5:** sin commit.

### Task 5: Fábrica

**Archivos:** crear `scripts/core/factory.gd` y `tests/unit/test_factory.gd`.

**Interfaces:**
- Produce `class_name Factory extends RefCounted` con:
  - `var content: ContentDB`, `var recipe_id := ""`, `var minutes_left := 0.0` y `var output_ready := false`
  - `func can_start(recipe_id: String, from: Inventory) -> bool`: sin trabajo en curso ni salida pendiente, y con los ingredientes.
  - `func start(recipe_id: String, from: Inventory) -> bool`: consume los ingredientes.
  - `func advance(minutes: float) -> void`
  - `func is_busy() -> bool`
  - `func collect(into: Inventory) -> bool`: falla sin cambios si no cabe.
  - `to_dict()` y `load_dict(d)`.

- [x] **Paso 1: Escribir los tests que fallan**

```gdscript
extends "res://tests/test_case.gd"

func _factory() -> Factory:
	var db := ContentDB.new(); db.load_all()
	var f := Factory.new(); f.content = db
	return f

func test_full_cycle():
	var f := _factory(); var inv := Inventory.new(); inv.add("hierro", 4)
	assert_true(f.start("placas", inv))
	assert_eq(inv.count("hierro"), 1)
	assert_false(f.start("placas", inv))
	f.advance(59.0); assert_false(f.output_ready)
	f.advance(1.0); assert_true(f.output_ready)
	assert_true(f.collect(inv))
	assert_eq(inv.count("placa_metal"), 1)
	assert_false(f.is_busy())

func test_missing_inputs():
	var f := _factory(); var inv := Inventory.new(); inv.add("helecho_plasma", 2)
	assert_false(f.can_start("celulas", inv))

func test_collect_needs_space():
	var f := _factory(); var inv := Inventory.new(3); inv.add("hierro", 3)
	f.start("placas", inv); f.advance(60.0)
	inv.add("cristal", 3)
	assert_false(f.collect(inv))
	assert_true(f.output_ready)
```

- [x] **Paso 2: Ejecutar y comprobar que fallan.**
- [x] **Paso 3: Implementar `Factory`.**
- [x] **Paso 4: Ejecutar y comprobar que pasan.**
- [x] **Paso 5:** sin commit.

### Task 6: Mercado

**Archivos:** crear `scripts/core/market.gd` y `tests/unit/test_market.gd`.

**Interfaces:**
- Produce `class_name Market extends RefCounted` con:
  - `var content: ContentDB`, `var variation: Dictionary` (id → float) y `var sold_today: Dictionary` (id → int)
  - `func sell_price(id: String) -> int`: precio de la siguiente unidad según la fórmula de las restricciones globales, redondeado con `roundi`.
  - `func sell(id: String, qty: int) -> int`: créditos totales, cobrando cada unidad por separado. Actualiza `sold_today`.
  - `func buy_price(id: String) -> int`: `base_price` fijo para semillas. El resto de objetos no se compra en la Etapa 1 (devuelve −1).
  - `func can_sell(id: String) -> bool`: todo excepto semillas.
  - `func advance_day(rng: RandomNumberGenerator) -> void`: nueva variación entre 0,9 y 1,1 para cada objeto y reinicia `sold_today`.
  - `to_dict()` y `load_dict(d)`.

- [x] **Paso 1: Escribir los tests que fallan**

```gdscript
extends "res://tests/test_case.gd"

func _market() -> Market:
	var db := ContentDB.new(); db.load_all()
	var m := Market.new(); m.content = db
	return m

func test_saturation_and_floor():
	var m := _market()
	assert_eq(m.sell_price("celula_energia"), 260)
	m.sell("celula_energia", 1)
	assert_eq(m.sell_price("celula_energia"), roundi(260 * 0.97))
	m.sell("celula_energia", 100)
	assert_eq(m.sell_price("celula_energia"), 130)

func test_bulk_equals_one_by_one():
	var a := _market(); var b := _market()
	var bulk := a.sell("hierro", 30)
	var single := 0
	for i in 30: single += b.sell("hierro", 1)
	assert_eq(bulk, single)

func test_new_day_resets_and_varies():
	var m := _market(); var rng := RandomNumberGenerator.new(); rng.seed = 7
	m.sell("hierro", 10); m.advance_day(rng)
	var p := m.sell_price("hierro")
	assert_true(p >= roundi(12 * 0.9) and p <= roundi(12 * 1.1))

func test_seeds_not_sellable():
	assert_false(_market().can_sell("semilla_brote"))
	assert_eq(_market().buy_price("semilla_brote"), 20)
```

- [x] **Paso 2: Ejecutar y comprobar que fallan.**
- [x] **Paso 3: Implementar `Market`.** Sin entrada en `variation` se usa 1,0.
- [x] **Paso 4: Ejecutar y comprobar que pasan.**
- [x] **Paso 5:** sin commit.

### Task 7: GameState y SaveManager (reglas de la partida)

**Archivos:**
- Crear: `scripts/autoload/game_state.gd`, `scripts/autoload/save_manager.gd`, `tests/unit/test_game_state.gd`, `tests/unit/test_save.gd`
- Modificar: `project.godot` (autoloads `GameState` y `SaveManager`, detrás de `Controls`)

**Interfaces:**
- Consume las tareas 1 a 6.
- Produce `GameState` (`extends Node`, autoload, también instanciable con `.new()` en tests):
  - `signal day_started(day: int)`, `signal passed_out`, `signal credits_changed(value: int)`, `signal hull_changed(value: int, max_value: int)`
  - Estado:
    - `var content: ContentDB`, `clock: GameClock`, `farm: Farm`, `factory: Factory`, `market: Market`
    - `var backpack`, `hold`, `storage: Inventory`
    - `var player_name := ""`, `credits := 0`, `hull := 100`, `max_hull := 100`, `mining_power := 1.0`
    - `var upgrades: Array[String]` y `flags: Dictionary` (`"intro_seen"`, `"base_repaired"`)
    - `var location := "base"` (`"base"` o `"space"`) y `ship_position := Vector3.ZERO`
    - `var running := false` (el reloj solo corre si es true)
    - `var location_provider: Callable`: la escena de espacio lo registra para que `pass_out()` y `sleep()` guarden la posición de la nave. Si es válido, se llama antes de guardar.
    - `var rng := RandomNumberGenerator.new()` y `var save: SaveManager` (inyectable en tests)
  - Constantes:
    - `START_CREDITS := 500`, `HOLD_START := 20`, `BACKPACK := 30`, `STORAGE_START := 200`, `STORAGE_REPAIRED := 500`
    - `REPAIR_PLATES := 10`, `DEATH_REPAIR_COST := 300`, `PASS_OUT_PERCENT := 0.05`, `PASS_OUT_MAX := 500`
  - `func _ready()`: crea `ContentDB`, lo carga y llama a `reset()`.
  - `func reset()`: crea los subsistemas vacíos con `content` asignado.
  - `func new_game(name: String) -> void`: estado inicial de las restricciones globales (semillas en `storage`), `location = "base"` y `running = true`. No guarda.
  - `func tick(real_seconds: float) -> void`: si `running`, avanza `clock` y `factory`. Si `clock.is_over()`, llama a `pass_out()`. `_process(delta)` llama a `tick(delta)`.
  - `func sleep() -> void`:
    1. `factory.advance(clock.minutes_until_morning())`, `farm.advance_day()`, `market.advance_day(rng)` y `clock.start_next_day()`.
    2. Emite `day_started`.
    3. Llama a `save.save_game(to_dict())`.
  - `func pass_out() -> void`: resta `mini(floori(credits * 0.05), 500)`, emite `passed_out` y llama a `sleep()`.
  - `func ship_destroyed() -> void`: `hold.clear()`, resta `mini(credits, 300)`, casco al máximo, `location = "base"`. No guarda.
  - `func sell(id: String, qty: int, from: Inventory) -> int` y `func buy(id: String, qty: int, into: Inventory) -> bool` (la compra falla sin créditos o sin espacio).
  - `func buy_upgrade(id: String) -> bool`: aplica el stat (`hold.capacity`, `mining_power` o `max_hull` y `hull`).
  - `func repair_base() -> bool`: necesita 10 `placa_metal` en `storage` o `backpack`. Hace `farm.unlock_all()`, sube `storage.capacity` a 500 y pone `flags.base_repaired = true`.
  - `func add_credits(n: int) -> void`, que nunca deja los créditos por debajo de 0.
  - `func to_dict() -> Dictionary` y `func load_dict(d: Dictionary) -> void`, que tolera claves ausentes con los valores de `new_game`.
- Produce `SaveManager` (`extends Node`, autoload):
  - `var path := "user://savegame.json"`
  - `func save_game(data: Dictionary) -> void`, `func has_save() -> bool`
  - `func load_game() -> Dictionary`: devuelve `{}` si no existe o el JSON está roto.

- [x] **Paso 1: Escribir los tests que fallan.** `test_game_state.gd` crea un `GameState` con `.new()`, llama a `_ready()` y asigna `save` con `path = "user://test_save.json"`. Tests:
  - `test_new_game_start_values`: créditos 500, `storage.count("semilla_brote") == 10`, `hold.capacity == 20` y `farm.unlocked == 6`.
  - `test_tick_past_end_passes_out_and_saves`: con 1000 créditos, `tick(900.0)`. Después, `credits == 950`, `clock.day == 2` y `save.has_save()`.
  - `test_pass_out_cap_and_zero`: con 20000 créditos pierde exactamente 500. Con 0 créditos queda en 0.
  - `test_sleep_advances_factory_overnight`: arranca la receta `celulas` a las 23:00 (`minute_of_day = 1380`) y llama a `sleep()`. Después, `factory.output_ready`.
  - `test_ship_destroyed`: 100 créditos y hierro en la bodega. Después, créditos 0, bodega vacía, `hull == max_hull` y `location == "base"`.
  - `test_repair_base`: con 9 placas, `repair_base()` da false. Con 10 da true, `farm.unlocked == 18` y `storage.capacity == 500`.
  - `test_buy_upgrade_hold`: con 1500 créditos, `buy_upgrade("bodega_ampliada")`. Después, `hold.capacity == 40` y créditos 0.
  - `test_buy_fails_without_space_or_money`.
  - `test_roundtrip`: `load_dict(to_dict())` conserva día, minuto, créditos, inventarios, parcelas, fábrica, flags, mejoras, location y ship_position.

  `test_save.gd`:
  - `test_missing_file`: `has_save()` false y `load_game() == {}`.
  - `test_corrupt_json`: escribir `"{roto"` en la ruta de prueba y comprobar `load_game() == {}`.
  - `test_partial_dict_loads_defaults`: `load_dict({"credits": 77})` deja créditos 77 y `hold.capacity == 20`.
  - Cada test borra la ruta de prueba al terminar.
- [x] **Paso 2: Ejecutar y comprobar que fallan.**
- [x] **Paso 3: Implementar `SaveManager` y `GameState`, y registrar los autoloads en `project.godot`.** `Vector3` se guarda como `[x, y, z]`.
- [x] **Paso 4: Ejecutar y comprobar que pasan.**
- [x] **Paso 5:** sin commit.

### Task 8: SceneManager, controles y menú principal

**Archivos:**
- Crear: `scripts/autoload/scene_manager.gd`, `scenes/menu/main_menu.tscn`, `scripts/menu/main_menu.gd`
- Modificar: `scripts/controls.gd` (acciones nuevas), `project.godot` (autoload `SceneManager` y `run/main_scene` = el menú)

**Interfaces:**
- Produce `SceneManager` (autoload `CanvasLayer` en la capa 100 con un `ColorRect` negro y un `Label` centrado):
  - `const MENU := "res://scenes/menu/main_menu.tscn"`, `SPACE := "res://scenes/space/space.tscn"`, `BASE := "res://scenes/base/base.tscn"`, `STATION := "res://scenes/station/station.tscn"`
  - `func go_to(path: String) -> void`: fundido a negro de 0,4 s, cambio de escena y fundido de vuelta.
  - `func flash_message(text: String, seconds := 2.5) -> void`: fundido a negro con texto, pensado para dormir, desmayarse o morir.
  - `func go_to_saved_location() -> void`: BASE o SPACE según `GameState.location`.
- Acciones nuevas en `controls.gd`:
  - `interactuar` [F]
  - `modo_laser` [R]
  - `dormir` [B]
  - `inventario` [Tab]
  - `mover_adelante` [W], `mover_atras` [S], `mover_izquierda` [A], `mover_derecha` [D]
  - `correr` [Shift]
  - `herramienta_1` [1], `herramienta_2` [2], `herramienta_3` [3]
  - `cerrar` [Esc]
- Menú:
  - Título.
  - `LineEdit` de nombre.
  - Botón "Nueva partida": desactivado con el nombre vacío. Llama a `GameState.new_game(nombre)` y `SceneManager.go_to(BASE)`.
  - Botón "Continuar": desactivado si `SaveManager.load_game()` devuelve `{}`. Llama a `GameState.load_dict(...)`, pone `running = true` y llama a `go_to_saved_location()`.
  - Botón "Salir".

- [x] **Paso 1: Implementar SceneManager, acciones y menú.** Hasta la Tarea 9, `SPACE` apunta a `scenes/main.tscn` y la base aún no existe: "Nueva partida" sirve solo para la prueba de humo.
- [x] **Paso 2: Verificar.** Lanzar los tests (siguen en `ALL PASSED`) y la prueba de humo (sin `ERROR`). Comprobar a mano en el editor que el menú aparece al pulsar F5.
- [x] **Paso 3:** sin commit.

### Task 9: El sistema solar (escena de espacio)

**Archivos:**
- Crear: `scenes/space/space.tscn`, `scripts/space/space.gd`, `scripts/space/space_hud.gd`, `scripts/space/dock_zone.gd`
- Modificar: `scripts/enemy.gd` (patrulla), `scripts/player.gd` (casco desde GameState, dormir en la nave), `scripts/hud_overlay.gd` (marcadores de destinos)
- Borrar: `scenes/main.tscn`, `scripts/main.gd`

**Interfaces:**
- Consume `GameState` y `SceneManager`.
- Produce:
  - `dock_zone.gd` (`extends Area3D`) con `@export var destination: String` (`"base"` o `"station"`), `@export var label: String` y `signal player_inside(zone, inside: bool)`.
  - `space.gd`:
    - `func spawn_point() -> Transform3D`: si `GameState.location == "space"`, usa `ship_position`. Si se viene de la base o la estación, aparece 60 m fuera de su zona de atraque.
    - `func enemies_near(pos: Vector3, radius: float) -> bool`.
- `enemy.gd` gana:
  - `@export var home: Vector3` y `@export var aggro_range := 300.0`.
  - Fuera de rango patrulla en círculo alrededor de `home`.
  - `@export var bounty := 50`: al morir se suma con `GameState.add_credits`.
- **Disposición de la escena**, con la base en el origen:
  - Planetoide de la base: esfera de radio 60 con una zona de aterrizaje (DockZone `base`).
  - Estación en `(300, 40, -2000)`, hecha con formas básicas y con DockZone `station`.
  - Cinturón de asteroides comunes: 120 asteroides en una caja de 600×150×600 centrada en `(-900, 0, -900)`.
  - Zona peligrosa centrada en `(1500, 0, 1200)`, de radio 350: 40 asteroides con `has_crystal = true` y 4 piratas con `home` en ese centro.
  - Se reutilizan el cielo, las estrellas y el planeta lejano del `main.tscn` actual. Desaparecen las oleadas y el reciclado de asteroides.
- **HUD** (`space_hud.gd`):
  - Arriba a la izquierda: `Día N · HH:MM`, créditos, barra de casco, `Bodega X/Y` y `Láser: COMBATE/MINERO`.
  - Abajo al centro: avisos ("F: aterrizar en tu base", "F: atracar en la estación", "B: dormir en la nave", "Hay enemigos cerca: no puedes dormir").
  - `hud_overlay.gd` además dibuja un rombo azul con la distancia hacia la base y hacia la estación.
- **Jugador:**
  - El casco sale de `GameState.hull` y `max_hull`.
  - `take_damage` actualiza `GameState.hull`. Al llegar a 0 llama a `GameState.ship_destroyed()`, `SceneManager.flash_message("Tu nave ha sido destruida...")` y `go_to(BASE)`.
  - Con `dormir` y sin enemigos a 150 m: `GameState.location = "space"`, `ship_position = global_position`, `flash_message` y `GameState.sleep()`.
  - Con `interactuar` dentro de una DockZone: `location` = `"base"` o `"space"`, y `go_to(BASE)` o `go_to(STATION)`.
- **Desmayo en el espacio:** `space.gd` escucha `GameState.passed_out` y muestra `flash_message("Te has quedado dormido de agotamiento…")`. Antes del `sleep()` interno, `GameState.pass_out` guarda `ship_position` mediante una función `capture_location()` que la escena activa registra en `GameState.location_provider: Callable`.

- [x] **Paso 1: Escribir el test que falla.** `tests/unit/test_space_scene.gd`:
  - Instancia `space.tscn` en `Engine.get_main_loop().root`, espera 2 frames de física y comprueba que existen 2 DockZones, 4 enemigos en el grupo `enemies` y 160 en `asteroids`.
  - Luego libera la escena.
  - Comprueba `spawn_point()` con `GameState.location = "space"` y `ship_position = Vector3(10, 0, 0)`.
- [x] **Paso 2: Ejecutar y comprobar que falla.**
- [x] **Paso 3: Implementar la escena, el HUD, las DockZones y los cambios en enemigo y jugador, y borrar `main.tscn` y `main.gd`.**
- [x] **Paso 4: Verificar.** Tests en `ALL PASSED` y prueba de humo limpia. A mano: volar a la estación en menos de 2 minutos a velocidad de crucero, ver el aviso de atraque y que los piratas solo atacan dentro de su zona.
- [x] **Paso 5:** sin commit.

### Task 10: Minería

**Archivos:**
- Crear: `scripts/space/ore_pickup.gd`
- Modificar: `scripts/asteroid.gd`, `scripts/bullet.gd`, `scripts/player.gd`, `scripts/space/space_hud.gd`

**Interfaces:**
- `bullet.gd` gana `var kind := "combat"` (o `"mining"`) y llama a `target.take_damage(damage, kind)`. `player.gd`, `enemy.gd` y `asteroid.gd` aceptan el segundo parámetro, con `kind := "combat"` por defecto.
- `asteroid.gd` gana:
  - `@export var has_crystal := false`
  - `static func roll_drops(radius: float, has_crystal: bool, rng: RandomNumberGenerator) -> Dictionary`: devuelve `{ "hierro": n, "cristal": m }`, con `n + m = ceili(radius)`. Si hay cristal, cada fragmento tiene un 30 % de ser cristal; si no, todo es hierro.
  - Si lo destruye un disparo `"mining"`, genera esos fragmentos. Si lo destruye `"combat"`, no suelta nada.
  - El daño de los disparos mineros contra asteroides es `GameState.mining_power`.
- `ore_pickup.gd` (`extends Area3D`):
  - `var item_id: String`.
  - Una piedra pequeña de color: gris para hierro y cian emisivo para cristal.
  - A menos de 25 m del jugador se acerca. A menos de 3 m hace `GameState.hold.add(item_id, 1)`: si devuelve 1 desaparece; si no, se queda y el HUD avisa "Bodega llena".
  - Desaparece a los 120 s.
- `player.gd`: `modo_laser` alterna entre combate (cian, daño 1, máscara 2|4) y minero (naranja, cadencia 0,25 s, daño 1 solo contra asteroides, máscara 4).

- [x] **Paso 1: Escribir los tests que fallan.** En `tests/unit/test_mining.gd`, `test_roll_drops_counts`:
  - `roll_drops(4.2, false, rng)` da `{hierro: 5, cristal: 0}`.
  - Con `has_crystal` y semilla fija, la suma sigue siendo 5.
  - En 1000 tiradas de radio 10 con cristal, la proporción de cristal está entre 0,25 y 0,35.
- [x] **Paso 2: Ejecutar y comprobar que fallan.**
- [x] **Paso 3: Implementar.**
- [x] **Paso 4: Verificar.** Tests y prueba de humo. A mano: minar un asteroide, ver los fragmentos ir a la bodega, llenar la bodega y ver el aviso con los fragmentos aún flotando.
- [x] **Paso 5:** sin commit.

### Task 11: Estación comercial

**Archivos:** crear `scenes/station/station.tscn` y `scripts/station/station.gd`.

**Interfaces:**
- Consume `GameState.sell`, `buy`, `buy_upgrade` y `market.sell_price` / `buy_price`, y `SceneManager.go_to`.
- Pantalla (Control a pantalla completa con fondo de color, sin 3D) con tres pestañas:
  - **Vender:** lista de la bodega con el precio por unidad de ese momento y botones "Vender 1" y "Vender todo".
  - **Comprar:** las 3 semillas con su precio, cantidad ×1 o ×10, a la bodega.
  - **Mejoras:** las 3 mejoras con descripción, precio y botón. Desactivado si ya la tienes o no te llega.
- Arriba: créditos, `Día N · HH:MM` (el reloj sigue corriendo) y bodega X/Y.
- Botón "Desatracar": `GameState.location = "space"`, `ship_position` = punto de salida de la estación y `go_to(SPACE)`.
- Si llega `passed_out` estando aquí: `flash_message` y te quedas en la estación (ya es otro día).

- [x] **Paso 1: Implementar.**
- [x] **Paso 2: Verificar.** Tests y prueba de humo. A mano: vender 10 de hierro y ver que el precio baja unidad a unidad; comprar semillas; comprar la bodega ampliada y ver 40 en el HUD al desatracar.
- [x] **Paso 3:** sin commit.

### Task 12: La base caminable

**Archivos:**
- Crear: `scenes/base/base.tscn`, `scripts/base/base.gd`, `scenes/base/character.tscn`, `scripts/base/character.gd`
- Crear: `scripts/base/interactable.gd`, `plot.gd`, `bed.gd`, `landed_ship.gd`, `storage_chest.gd`, `factory_machine.gd`, `repair_console.gd`

**Interfaces:**
- `interactable.gd` (`extends Area3D`): `@export var prompt := ""`, `func get_prompt() -> String`, `func interact(character) -> void` y `func use_tool(tool: String, character) -> void` (vacía por defecto).
- `character.gd` (`CharacterBody3D`):
  - Se mueve con `mover_*` relativo a la cámara, a 5 m/s (8 al correr), con gravedad.
  - Cámara en tercera persona que se gira con el ratón capturado y tiene `SpringArm3D`.
  - Herramienta activa (los ids que recibe `use_tool` son `"hoe"`, `"water"` y `"seed"`): `herramienta_1` = azada, `herramienta_2` = regadera, `herramienta_3` = semillas (pulsar otra vez cambia de tipo de semilla entre las que lleves en la mochila).
  - Clic izquierdo: `use_tool` sobre el interactuable más cercano delante, a menos de 2,5 m. Tecla `interactuar`: `interact`.
  - `signal prompt_changed(text: String)`.
- Plot (`plot.gd`):
  - `@export var index: int`.
  - Su aspecto refleja `GameState.farm.plots[index]`: tierra lisa, labrada, húmeda (más oscura) y planta en 3 tamaños más "lista" con brillo.
  - Las parcelas bloqueadas (`index >= unlocked`) se ven con escombros y avisan "Repara la base para usar esta parcela".
  - Azada → `till`, regadera → `water`, semillas → `plant(index, seed, GameState.backpack)` y `interactuar` → `harvest` a la mochila (si devuelve "", avisa "Mochila llena").
- Bed: `interactuar` hace `flash_message("Buenas noches…")` y `GameState.sleep()`.
- LandedShip: `interactuar` hace `GameState.location = "space"` y `go_to(SPACE)`.
- StorageChest y FactoryMachine abren las interfaces de la Tarea 13. Hasta entonces, imprimen un aviso.
- RepairConsole: ver la Tarea 13.
- **Disposición:**
  - Suelo de roca de unos 60×60.
  - Plataforma de aterrizaje con la nave del jugador (la `Model` de `player.tscn` instanciada sin script).
  - Habitáculo con cama.
  - Huerto de 18 parcelas en 3 filas de 6.
  - Máquina de fábrica, almacén y consola de reparación.
  - Cielo negro con estrellas.
  - Un `DirectionalLight3D` cuya energía y color siguen `GameState.clock.daylight()`.
- HUD de la base: `Día N · HH:MM`, créditos, herramienta activa, semilla elegida con su cantidad y aviso de interacción.
- `base.gd`: al entrar, `GameState.location = "base"`. Escucha `passed_out` y muestra `flash_message`.

- [x] **Paso 1: Escribir el test que falla.** `tests/unit/test_base_scene.gd` instancia `base.tscn` y comprueba que hay 18 nodos en el grupo `plots`, y uno en cada grupo `bed`, `landed_ship`, `storage_chest`, `factory_machine` y `repair_console`. Simula `plot.use_tool("hoe", null)` sobre la parcela 0 y comprueba `GameState.farm.plots[0].state == TILLED`.
- [x] **Paso 2: Ejecutar y comprobar que falla.**
- [x] **Paso 3: Implementar.**
- [x] **Paso 4: Verificar.** Tests y prueba de humo. A mano: caminar, labrar, plantar, regar, dormir y ver que la planta crece. Comprobar que la luz cambia con la hora y que despegar lleva al espacio junto a la base.
- [x] **Paso 5:** sin commit.

### Task 13: Interfaces de la base e Hito 1 de la historia

**Archivos:** crear `scenes/ui/transfer_ui.tscn`, `scripts/ui/transfer_ui.gd`, `scenes/ui/factory_ui.tscn`, `scripts/ui/factory_ui.gd`, `scenes/ui/dialog_ui.tscn` y `scripts/ui/dialog_ui.gd`.

**Interfaces:**
- `transfer_ui.gd`: `func open(left: Inventory, left_name: String, right: Inventory, right_name: String) -> void`.
  - Dos listas con cantidades.
  - Clic en un objeto pasa 1 unidad al otro lado; con Shift pasa todas las que quepan (usa `add` parcial y `remove`).
  - Muestra la capacidad de cada lado.
  - `cerrar` o `inventario` cierra. Mientras está abierta, el personaje no se mueve y el ratón queda libre.
  - El almacén abre `backpack ↔ storage`. `inventario` en la nave aterrizada (o en cualquier sitio de la base) abre `backpack ↔ hold`.
- `factory_ui.gd`: `func open() -> void`.
  - Muestra las 3 recetas con ingredientes, tiempo en horas y si los tienes (se toman de `backpack` y luego de `storage`, en ese orden).
  - Botón "Fabricar" llama a `GameState.factory.start`, después de mover los ingredientes a un inventario temporal combinado.
  - Muestra el progreso o "Listo". Botón "Recoger" → `collect` al almacén.
- Para no depender del orden de inventarios, `GameState` gana:
  - `func take_from_base(req: Dictionary) -> bool`: consume de la mochila y después del almacén. Es todo o nada.
  - Lo usan la fábrica y la reparación. Test nuevo en `test_game_state.gd`: `test_take_from_base_mixed` (5 placas en la mochila y 5 en el almacén cubren 10).
  - `repair_base` pasa a usar `take_from_base`.
- `dialog_ui.gd`: `func show_text(title: String, body: String) -> void`, cerrable con F o Esc.
- **Hito 1:**
  - En la primera entrada a la base con `flags.intro_seen == false`, se muestra la carta del familiar. Texto inventado, de unos 80–120 palabras: te deja la base, la nave vieja, pide repararla con placas de metal del hierro del cinturón y menciona "unas ruinas que nadie más debe encontrar". Después, `intro_seen = true`.
  - RepairConsole muestra "Reparar base: 10 placas de metal (tienes N)". Si `repair_base()` tiene éxito, los escombros desaparecen de las parcelas bloqueadas y aparece un mensaje de logro.

- [x] **Paso 1: Escribir el test que falla:** `test_take_from_base_mixed`.
- [x] **Paso 2: Ejecutar y comprobar que falla.**
- [x] **Paso 3: Implementar `take_from_base`, las tres interfaces, la carta y la consola.**
- [x] **Paso 4: Verificar.** Tests y prueba de humo. A mano: carta al empezar, pasar hierro de la bodega a la mochila, fabricar placas, recoger, reparar con 10 placas y ver las 18 parcelas.
- [x] **Paso 5:** sin commit.

### Task 14: Recorrido completo y limpieza

**Archivos:**
- Crear: `tests/unit/test_full_loop.gd`
- Modificar: `README.md` (controles nuevos y el bucle de la Etapa 1)

**Interfaces:** consume todo lo anterior.

- [x] **Paso 1: Escribir el test del bucle completo**, con lógica pura sobre `GameState.new()` y el guardado en una ruta de prueba. `test_three_day_loop`:
  1. `new_game("Test")`.
  2. Mover 6 semillas de brote del almacén a la mochila. Labrar, plantar y regar 6 parcelas.
  3. Añadir 9 de hierro a la bodega (simula la minería), pasarlos al almacén y llamar a `factory.start("placas", ...)` mediante `take_from_base`.
  4. `tick(900.0)` (desmayo y día 2). Regar, recoger las placas y dormir (día 3).
  5. Cosechar 6 brotes, venderlos con `sell` y comprobar que los créditos suben.
  6. Guardar con `sleep()`, crear un `GameState` nuevo y llamar a `load_dict(save.load_game())`.
  7. Comprobar día 4, mismos créditos y el contenido del almacén.
- [x] **Paso 2: Ejecutar.** Esperado: `ALL PASSED`. Si algo falla, el error está en la tarea dueña de esa parte: corregir allí.
- [x] **Paso 3: Actualizar el README** con los controles a pie, los nuevos de la nave (R, F, B, Tab) y una línea sobre el bucle.
- [x] **Paso 4: Verificación final**, con el criterio de terminado del diseño (sección 9):
  - Tests en `ALL PASSED` y prueba de humo limpia.
  - Comprobación a mano por parte del autor: nueva partida, jugar tres días completando minar → fabricar → cultivar → vender, dormir, salir y "Continuar" exactamente donde se dejó.
- [x] **Paso 5:** sin commit. Preguntar al autor si quiere subirlo.
