# Etapa 2, parte 1: galaxia y viaje · Plan de construcción

> **Para quien lo ejecute:** sub-habilidad obligatoria: `superpowers:executing-plans` (modo nativo, elegido por el autor: Claude construye directamente). Los pasos usan casillas (`- [ ]`) para seguir el avance.

**Objetivo:** poder saltar entre 10 sistemas estelares con células de energía, recorrer cada sistema con supercrucero, recargar junto a ciertas estrellas, pedir remolque si te quedas tirado y guardar en cualquier sistema. Además, el riego pasa a decidir la cantidad de cosecha.

**Arquitectura:** cada sistema es una ficha de datos (`SystemData`, con `PlanetData`, `BeltData` y `StationData`) en `data/systems/`. La lógica sin escenas (distancias, coste, alcance, remolque y aviso) vive en una clase `Galaxy`, y el estado de la partida (sistema actual, deuda, visitados) en `GameState`. La escena de Brasa (`space.tscn`) se conserva. Los demás sistemas usan una escena genérica (`system.tscn`) que se monta a partir de la ficha. Las dos comparten la lógica de vuelo, que se saca a una clase base (`space_flight.gd`).

**Tecnología:** Godot 4.8, GDScript y pruebas con el ejecutor propio (`tests/test_runner.gd`).

**Diseño:** [`docs/superpowers/specs/2026-12-13-etapa-2-galaxia-design.md`](../specs/2026-12-13-etapa-2-galaxia-design.md), sección 6. Estilo: [`docs/superpowers/specs/2026-12-14-guia-de-estilo.md`](../specs/2026-12-14-guia-de-estilo.md).

## Restricciones globales

- Pruebas: `godot --headless --path . -s res://tests/test_runner.gd` debe terminar en `ALL PASSED` al final de cada tarea.
- Las partidas de la Etapa 1 cargan: sin `system_id`, la partida está en `brasa`.
- Brasa conserva su escena y su disposición (`scenes/space/space.tscn`).
- Se guarda solo al dormir (base o nave).
- Textos de interfaz y nombres en español.
- Todo lo nuevo que se vea sigue la guía de estilo (los *shaders* de cielo y planeta salen de `pruebas_estilo/estilo.gd`).
- **No hacer commit ni subir nada sin permiso del autor.** El paso «Commit» de cada tarea se hace solo si el autor lo ha autorizado. Si no, se deja preparado y se avisa.

## Números fijados en este plan

(Provisionales; el diseño permite ajustarlos al equilibrar.)

| Cosa | Valor |
|---|---|
| Unidad de distancia en el mapa | año luz (al) |
| Alcance base con la bodega vacía | 10 al |
| Reducción con la bodega llena | 30 %: `alcance = base × (1 − 0,3 × ocupación)` |
| Coste de un salto | `ceil(distancia / 5)` células |
| Precio de una célula en estación | `260 × factor` (factor 1,5; Ceniza 2,5) |
| Remolque | 150 + 60 × saltos |
| Recarga gratis | 1 célula cada 120 minutos de juego, a menos de 5000 m de la estrella |
| Estrellas con recarga | amarilla, gigante amarilla, blanca y azul |
| Supercrucero | máximo 2000 m/s, llega al máximo en 4 s; sobrecarga ×2 |
| Corte del supercrucero | a 1000 m del destino o de cualquier otro destino; no se activa a menos de 2000 m |
| Túnel de salto | 12 s |
| Cosecha | base 3 por cultivo; `max(1, round(3 × (0,5 + 0,5 × días_regados / días_crecidos)))` |

**Desvío que el autor debe confirmar:** el diseño dice que la sobrecarga «vacía tu escudo», pero el juego aún no tiene escudo, solo casco. Este plan usa un coste equivalente: al cortarse un supercrucero con sobrecarga, la nave queda **sobrecalentada 10 s** (sin turbo y sin disparar).

## Lo que hay que vigilar

1. **Partida de la Etapa 1:** carga en Brasa, con la nave y la granja intactas y con 0 de deuda. *(Prueba en la tarea 4.)*
2. **Bodega llena de células:** las células cuentan como carga, así que reducen el alcance. *(Prueba en la tarea 3.)*
3. **Saltar en mal momento:** con enemigos a menos de 150 m, durante un fundido o mientras duermes, el salto se rechaza con un aviso. *(Prueba en la tarea 10.)*
4. **Deuda mayor que una venta:** se paga en parte, los créditos nunca bajan de 0 y la deuda nunca es negativa. *(Prueba en la tarea 4.)*
5. **Tirado sin créditos ni células** en Relicario (sin estación ni recarga): el remolque funciona igualmente y deja deuda. *(Prueba en la tarea 4.)*

---

### Tarea 1: Riego y cantidad de cosecha

**Archivos:**
- Modificar: `scripts/data/crop_data.gd`, `scripts/core/farm.gd`
- Modificar: `data/items/brote_estelar.tres`, `calabaza_vacio.tres`, `helecho_plasma.tres` (precios)
- Modificar: `data/recipes/conservas.tres`, `data/recipes/celulas.tres`
- Pruebas: `tests/unit/test_farm.gd`, y las que fallen por los precios

**Interfaces:**
- Produce: `CropData.harvest_qty: int = 3`; `Farm.harvest_amount(i: int) -> int`; `Farm.harvest(i, into) -> String` (ahora mete `harvest_amount(i)` unidades); cada parcela guarda `days_watered`.

- [ ] **Paso 1: Cambiar las pruebas.** Sustituir `test_grow_needs_water` por:
```gdscript
func test_grows_without_water_but_yields_less():
	var f := _farm()
	var bag := Inventory.new()
	bag.add("semilla_brote", 2)
	f.till(0); f.plant(0, "semilla_brote", bag)
	f.till(1); f.plant(1, "semilla_brote", bag)
	for d in 2:
		f.water(0)
		f.advance_day()
	assert_true(f.is_ready(0)); assert_true(f.is_ready(1))
	assert_eq(f.harvest_amount(0), 3)
	assert_eq(f.harvest_amount(1), 2)   # round(3 × 0,5) = 2
	assert_eq(f.harvest(0, bag), "brote_estelar")
	assert_eq(bag.count("brote_estelar"), 3)

func test_half_watered_yield():
	# calabaza, 4 días, regada 2 de 4: round(3 × 0,75) = 2
	...
func test_regrow_resets_watering():
	# helecho: tras cosechar, la cuenta de días regados vuelve a 0
	...
```
Ajustar `test_harvest_blocked_when_inventory_full` (una bolsa con hueco para menos de las unidades de la cosecha no cosecha nada) y `test_roundtrip` (incluye `days_watered`).

- [ ] **Paso 2:** ejecutar las pruebas. Deben fallar (`harvest_amount` no existe).
- [ ] **Paso 3: Implementar.** `advance_day` hace crecer todas las parcelas plantadas, y suma 1 a `days_watered` si estaban regadas. `harvest` añade las unidades solo si caben todas (si no, devuelve `""` y no cambia nada). Al rebrotar o vaciar, `days_watered = 0`. Si `load_dict` no trae `days_watered`, toma 0.
- [ ] **Paso 4: Reajustar los precios.** Cultivos: brote 15, calabaza 37 y helecho 20. Recetas: conservas = 3 calabaza → 1, y células = 3 helecho + 1 cristal → 1.
- [ ] **Paso 5:** ejecutar todas las pruebas y corregir las que dependan de los valores viejos (`test_full_loop`, `test_factory`, `test_market`, `test_content`), cambiando solo las cantidades. Esperado: `ALL PASSED`.
- [ ] **Paso 6: Commit** (si el autor lo autoriza): «Riego: crece sin regar pero da menos cosecha».

### Tarea 2: Fichas de sistema

**Archivos:**
- Crear: `scripts/data/system_data.gd`, `planet_data.gd`, `belt_data.gd`, `station_data.gd`
- Crear: `data/systems/<id>.tres` (10 fichas)
- Modificar: `scripts/core/content_db.gd`
- Prueba: `tests/unit/test_systems.gd`

**Interfaces:**
- Produce:
  - `PlanetData`: `display_name`, `kind` («rocoso», «gaseoso», «helado», «volcanico», «oceanico»), `position: Vector3` (m), `radius: float`, `color_a`, `color_b: Color`.
  - `BeltData`: `display_name`, `kind` («cinturon», «anillo», «zona_rocosa»), `center: Vector3`, `size: Vector3`, `count: int`, `crystal_chance: float`.
  - `StationData`: `id`, `display_name`, `kind`, `owner`, `position: Vector3`, `sells_cells: bool`, `cell_price_factor: float = 1.5`.
  - `SystemData`: `id`, `display_name`, `zone` («nucleo» o «frontera»), `map_position: Vector2` (al), `star_type`, `star_color: Color`, `danger: int` (0–3), `pirate_count: int`, `danger_center: Vector3`, `planets: Array[PlanetData]`, `belts: Array[BeltData]`, `stations: Array[StationData]`, `unique: String`, `blurb: String`, `sky_fondo`, `sky_neb1`, `sky_neb2: Color`, `scene_override: String` (solo Brasa: `res://scenes/space/space.tscn`).
  - `ContentDB.systems: Dictionary`, `ContentDB.system(id) -> SystemData` y `ContentDB.station(id) -> StationData`.

- [ ] **Paso 1: Escribir las pruebas** en `test_systems.gd`:
```gdscript
func test_ten_systems_loaded():
	var db := ContentDB.new(); db.load_all()
	assert_eq(db.systems.size(), 10)
	assert_eq(db.system("brasa").scene_override, "res://scenes/space/space.tscn")
	assert_eq(db.station("ojo_de_ambar").display_name, "Estación Mercante Ojo de Ámbar")

func test_station_ids_unique_and_cell_sellers():
	# los id de estación no se repiten; venden células: ojo_de_ambar, taller_yunque, mercado_encrucijada, bastion_ceniza
	...
func test_map_positions():
	assert_eq(db.system("caldera").map_position, Vector2(13, -6))
	...
```
- [ ] **Paso 2:** ejecutar las pruebas. Esperado: FALLAN.
- [ ] **Paso 3: Crear las clases de datos y las 10 fichas** con estos valores (posiciones en metros dentro del sistema; los nombres de sistemas los puso Claude y el autor puede cambiarlos):

| id | Nombre | Mapa (al) | Estrella | Peligro / piratas / centro | Planetas (nombre, tipo, posición, radio) | Cinturones (nombre, tipo, centro, cantidad, prob. de cristal) | Estaciones (id, nombre, tipo, dueño, posición, células ×factor) |
|---|---|---|---|---|---|---|---|
| brasa | Brasa | (0,0) | enana_naranja | 1 / 4 / (1500,0,1200) | Planetoide de tu base, rocoso, (0,0,0), 60 | Cinturón de Brasa, cinturon, (−900,0,−900), 120, 0; Zona peligrosa, zona_rocosa, (1500,0,1200), 40, 1 | ojo_de_ambar, Estación Mercante Ojo de Ámbar, comercial, Gremio Mercante, (300,40,−2000), sí ×1,5 |
| cuna_verde | Cuna Verde | (6,−3) | amarilla | 0 / 0 / – | Cuna, oceanico, (0,0,−6000), 900; Brote, rocoso, (9000,500,4000), 500 | Campo de Cuna, cinturon, (3000,0,−9000), 60, 0 | granero_cuna, Granero Cuna Verde, agricola, Cooperativa de Cuna, (1200,100,−5200), no |
| yunque | Yunque | (−7,2) | enana_roja | 2 / 4 / (2000,0,−8000) | Forja, volcanico, (−5000,0,−3000), 700; Ascua, rocoso, (8000,−300,6000), 400 | Cinturón del Yunque, cinturon, (2000,0,−8000), 100, 0,3 | taller_yunque, Taller Yunque, industrial, Gremio de Forjadores, (−3800,150,−2600), sí ×1,5 |
| escarcha | Escarcha | (2,8) | blanca | 1 / 2 / (−6000,0,−2000) | Escarcha, helado, (0,0,−7000), 1000; Témpano, helado, (−9000,0,2000), 450 | Anillos de Escarcha, anillo, (0,0,−7000), 80, 0,5 | invernadero_albor, Invernadero Albor, cientifica, Instituto de Escarcha, (1800,200,−5400), no |
| encrucijada | Encrucijada | (−3,−7) | gigante_amarilla | 0 / 0 / – | Encrucijada Prima, gaseoso, (6000,0,−8000), 1400; Vado, rocoso, (−7000,200,−3000), 500; Cruce, helado, (2000,−400,9000), 600 | Escombros del Vado, zona_rocosa, (−8000,0,−1500), 50, 0,2 | mercado_encrucijada, Mercado de la Encrucijada, comercial, Liga del Comercio Libre, (3000,0,−5000), sí ×1,5; puerto_vado, Puerto Vado, comercial, Liga del Comercio Libre, (−5800,200,−2400), no |
| caldera | Caldera | (13,−6) | azul | 2 / 3 / (−4000,0,−7000) | Caldera, volcanico, (0,0,−5000), 800; Fumarola, volcanico, (7000,0,2000), 350 | Escoria, cinturon, (−4000,0,−7000), 90, 0,4 | puesto_calima, Puesto Calima, minera, Prospectores Libres, (1500,0,−3800), no |
| velo_violeta | Velo Violeta | (−14,6) | enana_blanca | 2 / 3 / (5000,0,−3000) | Velo, gaseoso, (0,0,−6000), 1200 | Polvo del Velo, zona_rocosa, (5000,0,−3000), 70, 0,5 | refugio_lila, Refugio Lila, independiente, Ermitaños del Velo, (−2000,300,−4500), no |
| ceniza | Ceniza | (−9,−13) | enana_roja | 3 / 6 / (2000,0,−2000) | Ceniza, rocoso, (−4000,0,−6000), 700 | Chatarral, zona_rocosa, (3000,0,−4000), 60, 0,3 | bastion_ceniza, Bastión Ceniza, pirata, Hermandad de la Ceniza, (−2500,200,−4800), sí ×2,5 |
| relicario | Relicario | (7,15) | gigante_roja | 2 / 2 / (−5000,0,−5000) | Relicario, rocoso, (0,0,−7000), 900; Osario, rocoso, (8000,0,−1000), 400 | Polvo de Ámbar, cinturon, (−5000,0,−5000), 80, 0,3 | (ninguna) |
| umbral | Umbral | (19,16) | azul | 3 / 5 / (4000,0,−6000) | Umbral, helado, (0,0,−9000), 600 | Restos del Borde, cinturon, (4000,0,−6000), 120, 0,6 | (ninguna) |

Tamaño de los cinturones: (2000, 400, 2000), salvo los de Brasa, que conservan sus medidas. `unique` y `blurb` toman el texto de la tabla 6.2 del diseño. Los colores del cielo y de los planetas siguen la paleta del estilo A: cada sistema cambia `sky_neb1` y `sky_neb2` para tener identidad (por ejemplo, Velo Violeta en violeta intenso, Caldera en rojo y naranja, Escarcha en azul hielo).
- [ ] **Paso 4: Cargar `data/systems` en `ContentDB.load_all`.** Las estaciones se indexan desde las fichas.
- [ ] **Paso 5:** ejecutar todas las pruebas. Esperado: `ALL PASSED`.
- [ ] **Paso 6: Commit** (si se autoriza): «Fichas de los 10 sistemas».

### Tarea 3: Lógica de la galaxia

**Archivos:**
- Crear: `scripts/core/galaxy.gd`
- Prueba: `tests/unit/test_galaxy.gd`

**Interfaces:**
- Consume: `ContentDB.systems`.
- Produce: `class_name Galaxy extends RefCounted` con `content: ContentDB` y:
  - `distance(a: String, b: String) -> float`
  - `jump_cost(a, b) -> int`
  - `jump_range(base_range: float, load_fraction: float) -> float`
  - `can_recharge(id) -> bool`
  - `sells_cells(id) -> bool`
  - `cell_station(id) -> StationData` (la que vende células, o null)
  - `hops_to_cells(from: String, max_range: float) -> Array[String]` (ruta más corta en saltos hasta un sistema que vende células, con el origen incluido; vacía si no hay ruta)
  - `tow_cost(hops: int) -> int`
  - `would_strand(to: String, cells_after: int, max_range: float) -> bool`
  - Constantes `BASE_RANGE := 10.0`, `LOAD_PENALTY := 0.3`, `LY_PER_CELL := 5.0`, `TOW_BASE := 150`, `TOW_PER_HOP := 60`, `RECHARGE_STARS := ["amarilla", "gigante_amarilla", "blanca", "azul"]`.

- [ ] **Paso 1: Escribir las pruebas:**
```gdscript
func test_costs_and_range():
	var g := _galaxy()
	assert_eq(g.jump_cost("brasa", "cuna_verde"), 2)        # 6,7 al
	assert_eq(g.jump_cost("relicario", "umbral"), 3)        # 12,04 al
	assert_eq(g.jump_range(10.0, 1.0), 7.0)
	assert_eq(g.jump_range(10.0, 0.0), 10.0)

func test_full_hold_blocks_escarcha():
	# 8,2 al: se llega vacío (10) y no lleno (7)
	...
func test_umbral_out_of_base_range():
	for id in g.content.systems: if id != "umbral": assert_true(g.distance(id, "umbral") > 10.0)

func test_recharge_and_sellers():
	assert_true(g.can_recharge("cuna_verde")); assert_false(g.can_recharge("brasa"))
	assert_true(g.sells_cells("ceniza")); assert_false(g.sells_cells("relicario"))

func test_tow_route_from_relicario():
	assert_eq(g.hops_to_cells("relicario", 10.0), ["relicario", "escarcha", "brasa"])
	assert_eq(g.tow_cost(2), 270)

func test_would_strand():
	assert_true(g.would_strand("relicario", 0, 10.0))     # ni estación ni recarga
	assert_false(g.would_strand("relicario", 2, 10.0))    # le llega para volver a Escarcha, que recarga
	assert_false(g.would_strand("caldera", 0, 10.0))      # recarga gratis
	assert_false(g.would_strand("yunque", 0, 10.0))       # vende células
```
Regla de `would_strand(to, cells_after, r)`: falso si `to` vende células o permite recargar. Si no, verdadero salvo que exista un vecino `n` a distancia ≤ `r` con `jump_cost(to, n) ≤ cells_after` y que `n` venda células o permita recargar.
- [ ] **Paso 2:** ejecutar. Esperado: FALLAN.
- [ ] **Paso 3: Implementar** `Galaxy`. `hops_to_cells` es una búsqueda en anchura sobre el grafo con aristas de distancia ≤ `max_range`, en orden alfabético de id para que el resultado sea determinista.
- [ ] **Paso 4:** ejecutar todas las pruebas. Esperado: `ALL PASSED`.
- [ ] **Paso 5: Commit** (si se autoriza): «Lógica de la galaxia: distancias, alcance, remolque».

### Tarea 4: Estado de partida: sistema, deuda, células, salto, remolque y guardado

**Archivos:**
- Modificar: `scripts/autoload/game_state.gd`
- Pruebas: `tests/unit/test_game_state.gd`, `tests/unit/test_save.gd`

**Interfaces:**
- Consume: `Galaxy` (tarea 3).
- Produce en `GameState`:
  - `var galaxy: Galaxy`, `var system_id := "brasa"`, `var station_id := ""`, `var visited: Array[String]`, `var debt := 0`, `var galaxy_seed := 0`, `var recharge_minutes := 0.0`, `var pirates_down: Dictionary` (id → `{"day": int, "count": int}`), `var jump_range_bonus := 0.0`.
  - `cells() -> int` (células en la bodega)
  - `current_range() -> float` (con la ocupación de la bodega)
  - `can_jump(to: String) -> bool`
  - `jump(to: String) -> bool` (gasta células, cambia `system_id`, lo marca como visitado, `arrival = "jump"`, `ship_position = Vector3.ZERO`)
  - `tow() -> Dictionary` (`{"to": id, "cost": int}`, o `{}` si no hace falta: estás en un sistema que vende células o ya puedes saltar)
  - `add_debt(n)`
  - `add_recharge(game_minutes: float) -> int` (células añadidas)
  - `pirates_alive(total: int) -> int`
  - `record_pirate_down()`
  - `current_system() -> SystemData`, `current_station() -> StationData`, `cell_price(station: StationData) -> int`, `buy_cells(qty) -> bool`
  - `to_dict()` con `"version": 2` y las claves nuevas; `load_dict` con valores por defecto.

- [ ] **Paso 1: Escribir las pruebas** (en `test_game_state.gd` salvo que se indique otra):
```gdscript
func test_new_game_starts_in_brasa_visited():
	assert_eq(gs.system_id, "brasa"); assert_eq(gs.visited, ["brasa"]); assert_eq(gs.debt, 0)
	assert_true(gs.galaxy_seed != 0)

func test_jump_spends_cells_and_moves():
	gs.hold.add("celula_energia", 3)
	assert_true(gs.jump("cuna_verde"))
	assert_eq(gs.cells(), 1); assert_eq(gs.system_id, "cuna_verde")
	assert_true("cuna_verde" in gs.visited); assert_eq(gs.arrival, "jump")
	assert_false(gs.jump("caldera"))   # 7,6 al: cuesta 2 y quedan 1

func test_debt_paid_from_income_never_negative():
	gs.credits = 0; gs.add_debt(270)
	gs.add_credits(100); assert_eq(gs.credits, 0); assert_eq(gs.debt, 170)
	gs.add_credits(500); assert_eq(gs.credits, 330); assert_eq(gs.debt, 0)
	gs.add_credits(-1000); assert_eq(gs.credits, 0); assert_eq(gs.debt, 0)

func test_tow_from_relicario_broke():
	gs.system_id = "relicario"; gs.credits = 0
	var t := gs.tow()
	assert_eq(t, {"to": "brasa", "cost": 270})
	assert_eq(gs.system_id, "brasa"); assert_eq(gs.debt, 270); assert_eq(gs.credits, 0)

func test_tow_not_offered_where_cells_sold():
	gs.system_id = "yunque"; assert_eq(gs.tow(), {})

func test_recharge():
	gs.system_id = "cuna_verde"
	assert_eq(gs.add_recharge(119.0), 0); assert_eq(gs.add_recharge(1.0), 1)
	assert_eq(gs.cells(), 1)
	gs.system_id = "brasa"; assert_eq(gs.add_recharge(500.0), 0)

func test_pirates_respawn_daily():
	gs.system_id = "yunque"
	gs.record_pirate_down(); gs.record_pirate_down()
	assert_eq(gs.pirates_alive(4), 2)
	gs.sleep(); assert_eq(gs.pirates_alive(4), 4)

func test_cell_price():
	assert_eq(gs.cell_price(gs.content.station("ojo_de_ambar")), 390)
	assert_eq(gs.cell_price(gs.content.station("bastion_ceniza")), 650)
```
En `test_save.gd`:
```gdscript
func test_stage1_save_loads_in_brasa():
	gs.load_dict({"version": 1, "credits": 77, "location": "space", "ship_position": [5, 6, 7]})
	assert_eq(gs.system_id, "brasa"); assert_eq(gs.visited, ["brasa"]); assert_eq(gs.debt, 0)
	assert_eq(gs.ship_position, Vector3(5, 6, 7))

func test_v2_roundtrip():
	# system_id, visited, debt, galaxy_seed, pirates_down y recharge_minutes sobreviven a to_dict → JSON → load_dict
	...
func test_unknown_system_falls_back_to_brasa():
	gs.load_dict({"system_id": "no_existe"}); assert_eq(gs.system_id, "brasa")
```
- [ ] **Paso 2:** ejecutar. Esperado: FALLAN.
- [ ] **Paso 3: Implementar.**
  - `add_credits(n)`: si `n > 0`, primero paga deuda.
  - `tow()` usa `galaxy.hops_to_cells(system_id, current_range con carga 0)`. Si la ruta tiene un solo elemento (ya vende células) o se puede saltar a algún sistema, devuelve `{}`.
  - `can_jump` exige `galaxy.distance ≤ current_range()` y suficientes células.
  - `pirates_alive` compara con `clock.day`.
  - `galaxy_seed` se fija en `new_game` con `rng.randi()`, y si sale 0, se usa 1.
- [ ] **Paso 4:** ejecutar todas las pruebas. Esperado: `ALL PASSED`.
- [ ] **Paso 5: Commit** (si se autoriza): «Estado de partida: sistemas, salto, deuda, remolque, guardado v2».

### Tarea 5: Compartir el vuelo y el HUD entre sistemas

**Archivos:**
- Crear: `scripts/space/space_flight.gd` (clase base, `extends Node3D`) y `scenes/space/space_hud.tscn` (el HUD sacado de `space.tscn`, con sus estilos)
- Modificar: `scripts/space/space.gd` (pasa a `extends "res://scripts/space/space_flight.gd"`), `scenes/space/space.tscn`, `scripts/space/space_hud.gd`, `scripts/space/dock_zone.gd`
- Pruebas: `tests/unit/test_space_scene.gd`

**Interfaces:**
- Produce en `space_flight.gd`, movido tal cual desde `space.gd`: `player`, `hud`, `overlay`, `enemies_near()`, `do_action()`, `_dock()`, `_try_sleep()`, `_capture_location()`, `_on_zone()`, `_on_passed_out()`, `_stop_ship()`, `_on_player_died()`, la conexión de las zonas y el `location_provider`.
- Ganchos que cada escena implementa: `spawn_point() -> Transform3D` y `build_content()`.
- Los piratas se crean con `GameState.pirates_alive(n)`, y cada pirata destruido llama a `GameState.record_pirate_down()` (señal `destroyed` del enemigo).
- `DockZone` gana `@export var station_id := ""`. Al atracar, `GameState.station_id = zone.station_id`. En `space.tscn`, la zona de la estación lleva `ojo_de_ambar`.
- El HUD muestra `SISTEMA <nombre>`, `CÉLULAS n` y, si hay deuda, `DEUDA n`.

- [ ] **Paso 1: Ampliar `test_space_scene_layout`.** Comprobar que con `pirates_down` de hoy en 3 aparece 1 pirata, que el texto del HUD contiene `"CÉLULAS 0"` y `"SISTEMA Brasa"`, y que la zona de la estación tiene `station_id == "ojo_de_ambar"`. El resto de comprobaciones actuales se mantienen (2 zonas, 160 asteroides…).
- [ ] **Paso 2:** ejecutar. Esperado: FALLA.
- [ ] **Paso 3: Mover el código**, sin cambiar su comportamiento, y extraer el HUD a su propia escena instanciada desde `space.tscn`.
- [ ] **Paso 4:** ejecutar todas las pruebas. Esperado: `ALL PASSED`. Comprobar a ojo con una captura (`pruebas_estilo/captura.gd` adaptado a cargar `space.tscn`) que Brasa se ve igual que antes.
- [ ] **Paso 5: Commit** (si se autoriza): «Vuelo y HUD compartidos entre sistemas».

### Tarea 6: Estación según el sistema y compra de células

**Archivos:**
- Modificar: `scripts/station/station.gd`
- Prueba: `tests/unit/test_station.gd` (nueva)

**Interfaces:**
- Consume: `GameState.current_station()`, `cell_price()` y `buy_cells()`.
- Produce: la cabecera usa `current_station().display_name`; desaparece la constante `STATION_NAME`. Si la estación vende células, aparece la fila «Célula de energía — N cr» en comprar. La cabecera muestra `DEUDA n` si la hay.

- [ ] **Paso 1: Escribir la prueba.** Instanciar `station.tscn` con `GameState.station_id = "bastion_ceniza"`, `system_id = "ceniza"` y créditos 1000. Comprobar que la cabecera contiene «Bastión Ceniza» y que `GameState.buy_cells(1)` deja 350 créditos y 1 célula. Con `station_id = "granero_cuna"`, `buy_cells(1)` devuelve `false`.
- [ ] **Paso 2:** ejecutar. Esperado: FALLA.
- [ ] **Paso 3: Implementar.** `station_id` vacío (partida vieja atracada) equivale a `ojo_de_ambar`.
- [ ] **Paso 4:** ejecutar todas las pruebas. Esperado: `ALL PASSED`.
- [ ] **Paso 5: Commit** (si se autoriza): «Estación según el sistema; venta de células».

### Tarea 7: Escena genérica de sistema

**Archivos:**
- Crear: `scenes/space/system.tscn`, `scripts/space/system.gd` (`extends space_flight.gd`), `scenes/space/station_body.tscn` (copia del nodo `Station` de `space.tscn` con su `DockZone`, configurable)
- Crear: `scripts/visual/space_sky.gdshader` y `scripts/visual/planet.gdshader` (sacados de `pruebas_estilo/estilo.gd`)
- Modificar: `scripts/autoload/scene_manager.gd`
- Prueba: `tests/unit/test_system_scene.gd`

**Interfaces:**
- Consume: `GameState.current_system()`, `galaxy_seed`, `pirates_alive()` y `arrival`.
- Produce:
  - `SceneManager.space_scene_for(system_id: String) -> String`: `scene_override` si existe; si no, `res://scenes/space/system.tscn`.
  - `go_to_saved_location()` la usa.
  - `system.gd` tiene `star_position() -> Vector3` (siempre `Vector3.ZERO`), `arrival_point() -> Transform3D`, `nearest_planet() -> PlanetData` y `layout_seed() -> int` (`hash([galaxy_seed, system_id])`).

- [ ] **Paso 1: Escribir las pruebas:**
```gdscript
func test_builds_from_sheet():
	GameState.new_game("T"); GameState.running = false
	GameState.system_id = "encrucijada"; GameState.arrival = "jump"
	var s = load("res://scenes/space/system.tscn").instantiate(); tree.root.add_child(s)
	await tree.physics_frame
	assert_eq(tree.get_nodes_in_group("dock_zones").size(), 2)
	assert_eq(tree.get_nodes_in_group("asteroids").size(), 50)
	assert_eq(tree.get_nodes_in_group("enemies").size(), 0)
	# llegada junto al planeta más cercano a la estrella (Vado, a unos 7620 m)
	var p: Vector3 = s.spawn_point().origin
	assert_true(p.distance_to(Vector3(-7000, 200, -3000)) < 4000.0)
	assert_true(p.length() < Vector3(-7000, 200, -3000).length())

func test_same_seed_same_layout():
	# dos montajes con la misma semilla colocan el primer asteroide en el mismo sitio
	...
func test_scene_for():
	assert_eq(SceneManager.space_scene_for("brasa"), "res://scenes/space/space.tscn")
	assert_eq(SceneManager.space_scene_for("yunque"), "res://scenes/space/system.tscn")
```
- [ ] **Paso 2:** ejecutar. Esperado: FALLAN.
- [ ] **Paso 3: Implementar** `build_content()`, que monta, siguiendo la guía de estilo:
  - la estrella: esfera emisiva en el origen, con tamaño según el tipo, más una `DirectionalLight3D` que apunta desde el origen;
  - los planetas: `SphereMesh` de 24 segmentos con `planet.gdshader` y sus colores, en el grupo `destinations` con su nombre;
  - los cinturones: asteroides de `asteroid.tscn` con `has_crystal = rng.randf() < crystal_chance`, colocados con el RNG sembrado por `layout_seed()`. El tipo «anillo» los reparte en corona alrededor de `center`;
  - las estaciones: `station_body.tscn` con `station_id`, etiqueta y `exit_point = posición + (0, 0, 180)`;
  - los piratas: `pirates_alive(pirate_count)` alrededor de `danger_center`;
  - el entorno: cielo con `space_sky.gdshader` y los colores de la ficha, AgX, resplandor y SSAO según la guía.

  `spawn_point()` usa `arrival_point()` cuando `arrival == "jump"`: a `radio + 2500` m del planeta más cercano, en dirección a la estrella, mirando al planeta. Si no, usa `ship_position` o la salida de la estación.
- [ ] **Paso 4:** ejecutar todas las pruebas. Esperado: `ALL PASSED`. Hacer una captura de `encrucijada` y de `velo_violeta` y revisarlas a ojo con la guía de estilo.
- [ ] **Paso 5: Commit** (si se autoriza): «Escena genérica de sistema a partir de la ficha».

### Tarea 8: Supercrucero y panel del sistema

**Archivos:**
- Crear: `scripts/space/supercruise.gd` (`class_name Supercruise extends RefCounted`, lógica pura) y `scripts/ui/system_panel.gd` (basado en `modal_panel.gd`)
- Modificar: `scripts/space/space_flight.gd`, `scripts/space/space_hud.gd`, `scripts/controls.gd`, `scripts/ui/controls_help.gd`, `README.md` (tabla de controles)
- Pruebas: `tests/unit/test_supercruise.gd` y `tests/unit/test_controls_help.gd`

**Interfaces:**
- Produce en `Supercruise`:
  - `MAX_SPEED := 2000.0`, `RAMP := 4.0`, `OVERCHARGE := 2.0`, `DROP_DISTANCE := 1000.0`, `MIN_ENGAGE := 2000.0` y `OVERHEAT_SECONDS := 10.0`
  - `speed_after(current: float, delta: float, overcharge: bool) -> float`
  - `can_engage(ship: Vector3, target: Vector3) -> bool`
  - `should_drop(ship: Vector3, target: Vector3, others: Array[Vector3]) -> bool`
  - `eta(ship: Vector3, target: Vector3, speed: float) -> float`
- Acciones nuevas: `supercrucero` (J), `panel_sistema` (N) y `mapa_galactico` (M; se usa en la tarea 9). La sobrecarga es `turbo` (Shift) mientras el supercrucero está activo.
- El HUD muestra `SUPERCRUCERO → <destino> · 12 s` y `SOBRECALENTADO` cuando toque.

- [ ] **Paso 1: Escribir las pruebas:**
```gdscript
func test_ramp_and_overcharge():
	assert_eq(Supercruise.speed_after(0.0, 2.0, false), 1000.0)
	assert_eq(Supercruise.speed_after(1900.0, 1.0, false), 2000.0)
	assert_eq(Supercruise.speed_after(2000.0, 4.0, true), 4000.0)

func test_engage_and_drop():
	assert_false(Supercruise.can_engage(Vector3.ZERO, Vector3(0, 0, -1500)))
	assert_true(Supercruise.should_drop(Vector3(0, 0, -9100), Vector3(0, 0, -10000), []))
	assert_true(Supercruise.should_drop(Vector3.ZERO, Vector3(0, 0, -10000), [Vector3(0, 0, -900)]))

func test_eta():
	assert_eq(Supercruise.eta(Vector3.ZERO, Vector3(0, 0, -20000), 2000.0), 10.0)
```
En `test_controls_help.gd`: el menú de «space» incluye las filas de J, N y M.
- [ ] **Paso 2:** ejecutar. Esperado: FALLAN.
- [ ] **Paso 3: Implementar.**
  - **Panel N:** lista los destinos del grupo `destinations` (nombre, tipo y distancia), lo que compra y vende cada estación (texto de `kind`; el detalle llega en la parte 2), los cinturones con sus minerales y el peligro. Al pulsar un destino, queda como objetivo marcado.
  - **J:** activa o corta el supercrucero hacia el objetivo. La nave se orienta y avanza con `speed_after`, y los controles de vuelo quedan bloqueados salvo J y Shift.
  - **Corte:** cuando `should_drop` es verdadero, o al recibir daño, la velocidad vuelve a la de crucero.
  - **Sobrecalentado:** después de usar la sobrecarga, durante `OVERHEAT_SECONDS` se bloquean el turbo y el disparo.
- [ ] **Paso 4:** ejecutar todas las pruebas. Esperado: `ALL PASSED`.
- [ ] **Paso 5: Commit** (si se autoriza): «Supercrucero y panel del sistema».

### Tarea 9: Mapa galáctico, salto con túnel, remolque y recarga

**Archivos:**
- Crear: `scripts/ui/galaxy_map.gd`, `scripts/ui/jump_tunnel.gd` y `scripts/visual/jump_tunnel.gdshader`
- Modificar: `scripts/space/space_flight.gd`, `scripts/autoload/scene_manager.gd`, `scripts/space/space_hud.gd`
- Pruebas: `tests/unit/test_galaxy_map.gd` y `tests/unit/test_jump.gd`

**Interfaces:**
- Consume: `Galaxy`, `GameState.can_jump`, `jump`, `tow`, `add_recharge` y `space_scene_for`.
- Produce:
  - `galaxy_map.gd`: `system_info(id: String) -> String` (texto de la ficha según esté visitado o no) y `jump_warning(id) -> String` (`""` o el aviso rojo).
  - `SceneManager.jump_to(system_id: String, seconds := 12.0)`: túnel, cambio de escena y fundido.
  - `space_flight.can_start_jump() -> String` (`""` si se puede; si no, el motivo).

- [ ] **Paso 1: Escribir las pruebas:**
```gdscript
func test_info_unvisited_is_basic():
	var t: String = GalaxyMap.system_info("caldera")       # no visitado
	assert_true("2 planetas" in t and "volcánico" in t)
	assert_true("cristal" in t)            # minerales posibles
	assert_true("Prospectores Libres" in t)
	assert_false("Puesto Calima" in t)     # el nombre de la estación no se sabe hasta llegar

func test_info_visited_is_full():
	GameState.visited.append("caldera")
	assert_true("Puesto Calima" in GalaxyMap.system_info("caldera"))

func test_red_warning():
	GameState.system_id = "escarcha"; GameState.hold.clear(); GameState.hold.add("celula_energia", 2)
	assert_true(GalaxyMap.jump_warning("relicario") != "")
	GameState.hold.add("celula_energia", 2)
	assert_eq(GalaxyMap.jump_warning("relicario"), "")
```
En `test_jump.gd`:
```gdscript
func test_jump_blocked_cases():
	# con un enemigo a 100 m → "Hay enemigos cerca"; con SceneManager.busy → no salta; sin células → "No tienes células suficientes"
	...
func test_jump_to_changes_scene():
	GameState.hold.add("celula_energia", 2)
	await SceneManager.jump_to("cuna_verde", 0.1)
	assert_eq(GameState.system_id, "cuna_verde")
	assert_eq(tree.current_scene.scene_file_path, "res://scenes/space/system.tscn")
```
- [ ] **Paso 2:** ejecutar. Esperado: FALLAN.
- [ ] **Paso 3: Implementar.**
  - **Mapa (M):** vista 2D con la estrella de cada sistema en su color, tu sistema resaltado, el círculo de alcance actual, y las líneas a los sistemas alcanzables con su coste en células. Al elegir un sistema se ve su información y el botón «Saltar (N células)», con el aviso rojo encima si toca. Si `GameState.tow()` sería posible, aparece el botón «Pedir remolque (N cr)».
  - **Túnel:** capa a pantalla completa con un *shader* de estelas radiales del color de la estrella de destino. El cambio de escena se hace a mitad del túnel.
  - **Remolque:** fundido con el mensaje «Te remolcan hasta <estación>… Coste: N cr» y aparición junto a esa estación.
  - **Recarga:** en `space_flight._process`, si `GameState.galaxy.can_recharge(system_id)` y la nave está a menos de 5000 m de `star_position()`, se suman los minutos de juego a `add_recharge`. El HUD muestra «RECARGANDO» y un aviso por cada célula añadida.
  - Brasa no tiene estrella física ni permite recargar, así que `star_position()` no hace falta allí.
- [ ] **Paso 4:** ejecutar todas las pruebas. Esperado: `ALL PASSED`.
- [ ] **Paso 5: Commit** (si se autoriza): «Mapa galáctico, salto con túnel, remolque y recarga».

### Tarea 10: Comprobación final de la parte 1

**Archivos:**
- Modificar: `README.md` (qué trae la Etapa 2, parte 1, y los controles nuevos)
- Prueba: `tests/unit/test_full_loop.gd` (se añade un caso)

- [ ] **Paso 1: Prueba de viaje completo** en `test_full_loop.gd`:
  1. Partida nueva.
  2. Comprar 2 células en Ojo de Ámbar.
  3. Saltar a Cuna Verde.
  4. Recargar 240 minutos (2 células).
  5. Saltar de vuelta a Brasa.
  6. Dormir en la nave.
  7. Cargar la partida.

  Comprobar que quedas en Brasa con 0 células, con `visited` igual a `["brasa", "cuna_verde"]` y con el día 2.
- [ ] **Paso 2:** ejecutar todas las pruebas. Esperado: `ALL PASSED`.
- [ ] **Paso 3:** hacer capturas de Brasa, Cuna Verde, Velo Violeta y el mapa galáctico, revisarlas con la guía de estilo y enseñárselas al autor.
- [ ] **Paso 4: Commit** (si se autoriza): «Etapa 2, parte 1: galaxia y viaje».
