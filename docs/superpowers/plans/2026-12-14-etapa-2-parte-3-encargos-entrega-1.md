# Encargos, primera entrega: plan de construcción

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Encargos jugables en las estaciones y en el tablón de la base, con diario, módulo de pasaje y los tipos carga, pasajeros, suministro, temporada, mineral y explorar.

**Architecture:** Un módulo puro `Contracts` (generar ofertas, describirlas, guardarlas) que vive dentro de `GameState`, igual que `Market` o `Farm`. `GameState` aplica las reglas que tocan la partida (aceptar, requisitos, entregar, vencer, morir) y guarda. La interfaz es una pieza reutilizable `ContractBoard` que usan la pestaña de la estación y el tablón de la base, más un diario aparte. Los números viven en una ficha de datos `data/contracts/ajustes.tres`.

**Tech Stack:** Godot 4.8, GDScript, ejecutor de pruebas propio (`tests/test_runner.gd`).

**Orden:** se ejecuta **después** del plan de interfaz (`2026-12-14-interfaz-estilo-c.md`). Las pantallas de este plan usan `UiStyle` y siguen las maquetas del [lienzo](https://claude.ai/artifact/9sCYi96WGDNbvujDs9DG1f): «Encargos» (C · Placas de taller), 14 · Tablón y 15 · Bitácora.

**Spec:** [`docs/superpowers/specs/2026-12-14-etapa-2-parte-3-encargos-design.md`](../specs/2026-12-14-etapa-2-parte-3-encargos-design.md) (apartado 8, entrega 1).

## Global Constraints

- Pruebas: `godot --headless --path . -s res://tests/test_runner.gd` termina en `ALL PASSED` al final de cada tarea.
- GDScript con tipos explícitos: `var x: int = d["qty"]`, nunca `:=` con un valor sin tipo (el proyecto no compila).
- Las partidas guardadas anteriores cargan sin encargos y sin módulo.
- Textos de la interfaz en español, sin anglicismos. Guía de estilo: `docs/superpowers/specs/2026-12-14-guia-de-estilo.md`.
- Como mucho **3 encargos activos**.
- Si un encargo falla: se pierde el pago y se retira la carga del encargo; en los pedidos, lo tuyo sigue siendo tuyo.
- Requisitos de nave: transporte → capacidad libre en la bodega; pasajeros → módulo de pasaje (plazas libres); pedidos y explorar → ninguno.
- Módulo de pasaje: 4 plazas, resta 6 huecos de bodega, 900 créditos (provisional), se monta y desmonta en el Taller, no se desmonta con pasajeros a bordo.
- Cada tarea acaba con un commit en la rama de trabajo con el pie de autoría de la sesión.
- Toda pantalla nueva usa `UiStyle` (placas, botones, rótulos, iconos `caja`, `pasajeros`, `pedido`, `explorar`, `mineral`, `diamante`) y su maqueta.

## Review Focus

1. **Aceptar desde el tablón de la base con la bodega llena:** se rechaza con el motivo y no entra nada en la bodega (prueba en la tarea 4).
2. **Dormir con un encargo de carga vencido:** la carga desaparece de la bodega aunque el jugador esté en la base (prueba en la tarea 4).
3. **Guardar y cargar con carga de encargo en la bodega:** tras cargar sigue teniendo su nombre, ocupa sitio y no se puede vender (prueba en la tarea 4).
4. **Montar el módulo con la bodega casi llena o desmontarlo con pasajeros a bordo:** se rechaza con motivo y la capacidad no cambia (prueba en la tarea 2).
5. **Pasar la carga de un encargo a la mochila con TAB:** no se puede; la fila sale sin botón y con una nota (prueba en la tarea 9).

---

### Task 1: Ficha de ajustes y objetos de encargo

**Files:**
- Create: `scripts/data/contract_tuning.gd`, `data/contracts/ajustes.tres`
- Modify: `scripts/core/content_db.gd`, `scripts/core/market.gd`
- Test: `tests/unit/test_contracts.gd` (nuevo)

**Interfaces:**
- Produces: `class_name ContractTuning extends Resource` con `@export var offers_min := 3`, `@export var offers_max := 4`, `@export var offers_by_station: Dictionary` (id → número fijo), `@export var station_types: Dictionary` (id de estación → `Array` de tipos), `@export var params: Dictionary` (tipo → `Dictionary` de números), `@export var cargo_names: Array[String]`.
- Produces: `ContentDB.contract_tuning: ContractTuning`; `ContentDB.register_item(it: ItemData) -> void`; `ContentDB.unregister_item(id: String) -> void`.
- Produces: objetos de categoría `"encargo"`: `Market.can_sell(id)` devuelve `false` para ellos.

- [ ] **Step 1: Write the failing tests** en `tests/unit/test_contracts.gd` (extiende `res://tests/test_case.gd`):
  - `test_tuning_loads`: `ContentDB.new().load_all()`; `db.contract_tuning != null`; `db.contract_tuning.station_types["ojo_de_ambar"]` contiene `"carga"`; `db.contract_tuning.offers_by_station["mercado_encrucijada"] == 5`.
  - `test_registered_cargo_is_not_sellable`: crea `ItemData` con `id = "encargo_x"`, `category = "encargo"`, `display_name = "Cajas de repuestos (para Taller Yunque)"`; `db.register_item(it)`; `db.label("encargo_x")` es ese nombre; un `Market` con ese `content` da `can_sell("encargo_x") == false`; tras `db.unregister_item("encargo_x")`, `db.item("encargo_x") == null`.
- [ ] **Step 2: Run** `godot --headless --path . -s res://tests/test_runner.gd` → los dos FAIL.
- [ ] **Step 3: Implement.** `ContentDB.load_all` carga `root + "/contracts/ajustes.tres"`. `register_item` mete la ficha en `items`; `unregister_item` la quita. `Market.can_sell` añade `and it.category != "encargo"`. Contenido de `ajustes.tres` (todos los números provisionales, se ajustan en la tarea 5):

| Clave | Valor |
|---|---|
| `offers_by_station` | `{"mercado_encrucijada": 5}` |
| `station_types` | tabla 7.1 del diseño, completa (también los tipos de la entrega 2) |
| `params.carga` | `qty_min 6, qty_max 12, days_base 1, days_per_jump 2, pay_base 450, pay_per_jump 650, pay_per_unit 15` |
| `params.pasajeros` | `qty_min 1, qty_max 4, days_base 1, days_per_jump 2, pay_base 400, pay_per_jump 600, pay_per_unit 120` |
| `params.suministro` | `qty_min 3, qty_max 8, days_base 3, value_factor 1.6` |
| `params.temporada` | `qty_min 15, qty_max 30, days_min 5, days_max 8, value_factor 1.5` |
| `params.mineral` | `qty_min 8, qty_max 20, days_base 3, value_factor 1.5` |
| `params.explorar` | `days_base 2, days_per_jump 2, pay_base 500, pay_per_jump 700` |
| `cargo_names` | `["Cajas de repuestos", "Contenedor sellado", "Bidones de agua", "Material médico", "Piezas de recambio"]` |

- [ ] **Step 4: Run** las pruebas → `ALL PASSED`.
- [ ] **Step 5: Commit** «Encargos: ficha de ajustes y objetos de encargo que no se venden».

### Task 2: Módulo de pasaje

**Files:**
- Create: `data/upgrades/modulo_pasaje.tres`
- Modify: `scripts/autoload/game_state.gd`, `scripts/station/station.gd` (pestaña Taller)
- Test: `tests/unit/test_contracts.gd`

**Interfaces:**
- Produces en `GameState`: `const MODULE_SPACE := 6`, `const MODULE_SEATS := 4`, `var hold_base := HOLD_START`, `var module_installed := false`, `func passenger_seats() -> int`, `func seats_taken() -> int` (suma `qty` de los encargos activos de tipo `"pasajeros"`; hasta la tarea 4 devuelve 0), `func seats_free() -> int`, `func set_passenger_module(installed: bool) -> String` (`""` si se hizo, si no el motivo), `func _refresh_hold_capacity() -> void`.
- La mejora: `id "modulo_pasaje"`, `display_name "Módulo de pasaje"`, `stat "passenger_seats"`, `value 4`, `price 900`, `sold_at_kinds ["comercial"]`, descripción «4 plazas para pasajeros. Ocupa 6 huecos de la bodega.».

- [ ] **Step 1: Write the failing tests:**
  - `test_module_takes_hold_space`: partida nueva (como `_gs()` de `test_game_state.gd`), créditos 2000, `station_id = "ojo_de_ambar"`; `buy_upgrade("modulo_pasaje")` es `true`; `hold.capacity == 14`; `passenger_seats() == 4`.
  - `test_module_with_big_hold`: con `bodega_ampliada` y el módulo, `hold.capacity == 34`.
  - `test_module_refuses_full_hold`: módulo desmontado con `set_passenger_module(false)`, bodega con 16 unidades; `set_passenger_module(true)` devuelve un texto no vacío y `hold.capacity == 20`.
  - `test_module_save_load`: con el módulo desmontado, `load_dict(to_dict())` deja `module_installed == false` y `hold.capacity == 20`; montado, 14.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** `_apply_upgrade`: `"hold_capacity"` pone `hold_base = int(u.value)`; `"passenger_seats"` pone `module_installed = true`; ambos llaman a `_refresh_hold_capacity()`, que fija `hold.capacity = hold_base - (MODULE_SPACE if module_installed else 0)`. `buy_upgrade("modulo_pasaje")` falla si `hold.total() > hold.capacity - MODULE_SPACE`. `set_passenger_module`: sin la mejora comprada → «No tienes el módulo de pasaje.»; al montar con la bodega demasiado llena → «Deja 6 huecos libres en la bodega para montar el módulo.»; al desmontar con `seats_taken() > 0` → «No puedes desmontarlo con pasajeros a bordo.». Guardado: clave `"module_installed"` (por defecto `false`); en `load_dict`, tras aplicar mejoras y cargar la bodega, poner el valor guardado y llamar a `_refresh_hold_capacity()`; `reset()` vuelve a `hold_base = HOLD_START` y `module_installed = false`. En el Taller, la fila del módulo comprado muestra «Desmontar» o «Montar» (sin coste) y el motivo en `info` si falla.
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Módulo de pasaje: 4 plazas a cambio de 6 huecos de bodega».

### Task 3: Rutas y generador de ofertas

**Files:**
- Create: `scripts/core/contracts.gd`
- Modify: `scripts/core/galaxy.gd`
- Test: `tests/unit/test_contracts.gd`

**Interfaces:**
- Produces: `Galaxy.route(from: String, to: String, max_range: float) -> Array[String]` (ruta más corta en saltos, origen y destino incluidos; vacía si no hay).
- Produces: `class_name Contracts extends RefCounted` con:
  - `const MAX_ACTIVE := 3`, `const READY_TYPES := ["carga", "pasajeros", "suministro", "temporada", "mineral", "explorar"]`, `const TRANSPORT := ["carga", "pasajeros"]`, `const ORDERS := ["suministro", "temporada", "mineral"]`, `const ROUTE_RANGE := 14.0` (el mejor motor del juego).
  - `var content: ContentDB`, `var galaxy: Galaxy`, `var offers: Dictionary` (estación → `Array` de encargos), `var active: Array` (encargos), `var offers_day := -1`.
  - `func generate(day: int, galaxy_seed: int, visited: Array[String]) -> void`
  - `func offers_at(station_id: String) -> Array`, `func find(id: String) -> Dictionary` (activo u oferta; `{}` si no está)
  - `func describe(c: Dictionary) -> String`, `func to_dict() -> Dictionary`, `func load_dict(d: Dictionary) -> void`
- **Encargo** (`Dictionary` guardable tal cual): `"id"` String (`"d%d-%s-%d" % [día, estación, n]`), `"type"`, `"origin"` (estación que lo ofrece), `"dest"` (estación donde se entrega; en pedidos y explorar, `origin`), `"system"` (sistema de `dest`; en explorar, el sistema que hay que visitar), `"item"` (id pedido o `""`), `"qty"` (unidades o pasajeros), `"delivered"` 0, `"deadline"` (último día válido), `"reward"` (créditos), `"cargo"` (`""` hasta aceptar), `"cargo_name"`, `"explored"` false, `"jumps"` (saltos con `ROUTE_RANGE`), `"extra"` (`Dictionary` objeto → cantidad, recompensa además de los créditos; casi siempre vacío).

- [ ] **Step 1: Write the failing tests:**
  - `test_route`: `galaxy.route("brasa", "brasa", 10.0) == ["brasa"]`; para cada vecino `n` de Brasa a 10 a.l., `route("brasa", n, 10.0).size() == 2`.
  - `test_generate_is_reproducible`: dos `Contracts` con la misma semilla, día y `visited` dan `offers` iguales (`var_to_str` igual); otro día da otras.
  - `test_offer_counts_and_types`: con semilla 7, día 3: `mercado_encrucijada` tiene 5 ofertas; las demás estaciones con tipos listos, entre 3 y 4; todo `type` está en `READY_TYPES` y en `station_types` de su estación; `bastion_ceniza` tiene 0 (solo tiene tipos de la entrega 2).
  - `test_offers_make_sense` (recorre 20 días): transporte → `dest` en otro sistema y `galaxy.route(origen, system, ROUTE_RANGE)` no vacía; pedidos → `item` existe, no está en `sells_items` de `origin`, suministro es salida de alguna receta, temporada es un cultivo cosechable (`harvest_id`), mineral tiene `group == "minerales"`; explorar → `system` no está en `visited`; `deadline > día`; `reward > 0`.
  - `test_no_explore_when_all_visited`: con `visited` = todos los sistemas, ninguna oferta de explorar.
  - `test_some_offers_give_seeds`: en 30 días de ofertas hay alguna con `extra` no vacío; todo `extra` es una semilla que la estación de origen no vende.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** `route` es una búsqueda en anchura como `hops_to_cells`. `generate` usa por estación un `RandomNumberGenerator` con `seed = hash([galaxy_seed, day, station_id, "encargos"])`, recorre las estaciones en orden alfabético, elige el número (`offers_by_station` o entre `offers_min` y `offers_max`, pero nunca más que tipos listos × 2) y para cada oferta un tipo de los listos de esa estación. Fórmulas (los números salen de `params`):
  - Transporte: `jumps = route.size() - 1`; `deadline = day + days_base + days_per_jump * jumps`; `reward = pay_base + pay_per_jump * jumps + pay_per_unit * qty`. Carga lleva `cargo_name` al azar de `cargo_names`.
  - Pedidos: `reward = roundi(value_factor * base_price * qty)`; suministro y mineral `deadline = day + days_base`; temporada `deadline = day + randi_range(days_min, days_max)`. Si no hay objeto posible, se elige otro tipo.
  - Explorar: un sistema no visitado con ruta; `reward = pay_base + pay_per_jump * jumps`; `deadline = day + days_base + days_per_jump * jumps * 2` (ida y vuelta).
  - Recompensa extra: con un 15 % de probabilidad, `extra = {semilla: 2}` con una semilla que vende otra estación y no la de origen.
  - `describe` devuelve una línea, por ejemplo «Carga: 8 × Cajas de repuestos a Taller Yunque (Yunque)», «Pasajeros: 3 personas a Puerto Vado (Encrucijada)», «Suministro: 6 × Pan estelar», «Temporada: 24 × Trigo solar», «Mineral: 12 × Cobre», «Explorar: visita Umbral y vuelve con los datos».
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Encargos: rutas y generador de ofertas».

### Task 4: Reglas de la partida

**Files:**
- Modify: `scripts/autoload/game_state.gd`
- Test: `tests/unit/test_contracts.gd`

**Interfaces:**
- Consumes: `Contracts` (tarea 3), `ContentDB.register_item/unregister_item` (tarea 1), módulo (tarea 2).
- Produces en `GameState`:
  - `var contracts: Contracts`; `signal contract_news(text: String)`
  - `func block_reason(c: Dictionary) -> String` (`""` si se puede aceptar)
  - `func accept_contract(id: String) -> bool`
  - `func missing_text(c: Dictionary) -> String` (`""` si se puede entregar ya; si no, lo que falta)
  - `func deliver_contract(id: String) -> int` (créditos cobrados; 0 si no se pudo)
  - `func abandon_contract(id: String) -> void`
  - `func reachable_now(system: String) -> bool` (ruta con el alcance del motor y la bodega vacía)
  - `func board_stations() -> Array[String]` (estaciones del sistema de la base: hoy `["ojo_de_ambar"]`)
  - `LEDGER_KINDS` y `LEDGER_NAMES` ganan `"encargos"` («Encargos»).

- [ ] **Step 1: Write the failing tests** (partida nueva con `_gs()`, mercado sin estados; para fijar un encargo, cogerlo de `contracts.offers_at(...)` filtrando por `type`, regenerando días si hace falta):
  - `test_accept_carga_loads_hold`: aceptar una carga de `qty` 8 pone 8 unidades de `c.cargo` en la bodega; `content.label(c.cargo)` contiene el nombre de la estación de destino; `market.can_sell(c.cargo) == false`; la oferta ya no está en `offers_at`.
  - `test_accept_refused_when_hold_full` *(Review Focus 1)*: bodega con 18 de 20; `block_reason` contiene «bodega»; `accept_contract` es `false`; la bodega no cambia.
  - `test_limit_of_three`: con 3 aceptados, `block_reason` del cuarto es «Ya tienes 3 encargos. Termina o abandona uno.».
  - `test_passengers_need_module`: sin módulo, `block_reason` menciona «Módulo de pasaje»; con módulo y 4 plazas, aceptar uno de 3 deja `seats_free() == 1`; `set_passenger_module(false)` devuelve el motivo de los pasajeros.
  - `test_deliver_carga`: `station_id = c.dest`, `deliver_contract` paga `c.reward`, quita la carga de la bodega, `unregister_item(c.cargo)` hecho y el encargo sale de `active`; en otra estación devuelve 0.
  - `test_passenger_early_bonus`: entregar 2 días antes del plazo paga `roundi(c.reward * 1.2)`; 5 días antes, `× 1.3`.
  - `test_order_partial_delivery`: temporada de 20 con 12 en la bodega: `deliver_contract` devuelve 0, `delivered == 12`, la bodega pierde los 12, `missing_text` dice «Te faltan 8 …»; con 8 más cobra `c.reward`. Suministro: un pan estelar de calidad buena paga ese tramo `× 1.25` (se entregan primero los de calidad normal).
  - `test_explore`: aceptar explorar, `jump` al sistema (con células y alcance puestos a mano), volver a `station_id = c.origin` y entregar cobra; sin haber ido, `missing_text` dice «Aún no has visitado …». `block_reason` de una oferta de explorar cuyo sistema ya visitaste: «Ya has visitado …».
  - `test_expire_removes_cargo` *(Review Focus 2)*: carga aceptada, `location = "base"`, dormir hasta pasar `deadline`: la carga ya no está en la bodega, el encargo no está en `active` y se emitió `contract_news` con «fallado».
  - `test_due_tomorrow_news`: al despertar el día `deadline - 1`, `contract_news` incluye «vence mañana».
  - `test_extra_reward`: un encargo con `extra = {"semilla_trigo": 2}` entregado mete 2 semillas en la bodega; con la bodega llena, paga en su lugar el precio base de las semillas.
  - `test_ship_destroyed_fails_cargo_and_passengers`: con una carga, unos pasajeros y un pedido activos, `ship_destroyed()` deja solo el pedido.
  - `test_save_load_keeps_contracts` *(Review Focus 3)*: con una carga aceptada, `load_dict(to_dict())`: el encargo sigue activo, la carga sigue en la bodega con su nombre y `market.can_sell` es `false`; las ofertas del día son las mismas.
  - `test_old_save_loads`: `load_dict` de un diccionario sin `"contracts"` deja `active` vacío y ofertas generadas para el día cargado.
  - `test_board_stations`: `board_stations() == ["ojo_de_ambar"]`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.**
  - `reset()` crea `contracts` (con `content` y `galaxy`); `new_game` llama a `contracts.generate(clock.day, galaxy_seed, visited)`. `sleep()`, tras `clock.start_next_day()`, falla los encargos con `deadline < clock.day`, avisa («vence mañana») de los que tienen `deadline == clock.day + 1` y regenera. `accept_contract` emite «Encargo aceptado: …».
  - `block_reason` por orden: 3 activos; explorar con el sistema ya visitado; transporte de carga sin hueco («Necesitas %d huecos libres en la bodega (tienes %d).»); pasajeros sin plazas («Necesitas %d plazas de pasajero libres: compra el Módulo de pasaje en el Taller.» sin módulo, «Te faltan plazas de pasajero libres.» con él).
  - `accept_contract`: si `block_reason` no es `""`, `false`. Carga: `cargo = "encargo_" + id`, registra un `ItemData` (`category "encargo"`, `group "otros"`, `display_name "%s (para %s)" % [cargo_name, nombre de dest]`) y mete `qty` en la bodega. Pasa de `offers` a `active`.
  - `deliver_contract`: solo si estás atracado en `c.dest` (`station_id`). Transporte: quita la carga y desregistra. Pasajeros: bono `+10 %` por día de antelación (`deadline - clock.day`), hasta `+30 %`. Pedidos: entrega lo que haya en la bodega hasta completar, de menor a mayor calidad, sumando a un acumulado el factor de calidad de cada unidad; al completar cobra `roundi(reward * acumulado / qty)`. Explorar: cobra si `explored`. Cobro con `add_credits` (paga deuda primero) y `_record` en el libro bajo `"encargos"`. Emite `contract_news` «Encargo cumplido: +%d créditos».
  - `_fail(c, why)`: quita la carga de la bodega si queda, desregistra, saca de `active` y emite «Encargo fallado: %s (%s)». Los pasajeros de un encargo fallado se dan por bajados al momento (el diseño dice «en la siguiente estación»; para el jugador no cambia nada y evita guardar ese estado).
  - `seats_taken()` (tarea 2) pasa a sumar `qty` de los activos de tipo `"pasajeros"`.
  - Recompensa extra al cobrar: `extra` entra en la bodega; lo que no quepa se paga a precio base.
  - `jump(to)`: marca `explored = true` en los de explorar con `system == to`.
  - `ship_destroyed()`: antes de vaciar la bodega, falla los de tipo carga y pasajeros.
  - Guardado: `"contracts": contracts.to_dict()` (ofertas, activos, `offers_day`). `load_dict` carga, vuelve a registrar los objetos de carga de los activos y, si `offers_day != clock.day`, regenera.
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Encargos: aceptar, entregar, vencer, abandonar y guardar».

### Task 5: Equilibrado

**Files:**
- Modify: `scripts/tools/balance.gd`, `tests/unit/test_balance.gd`, `docs/equilibrado.md`, `data/contracts/ajustes.tres`

**Interfaces:**
- Produces: `Balance.contracts_per_day(db: ContentDB, galaxy: Galaxy) -> float`: un encargo de carga de un salto al día desde Brasa, con `qty` media, menos las células de ida y vuelta (`2 × jump_cost × precio base de la célula`), con el mejor destino a un salto.

- [ ] **Step 1: Write the failing test:** en `test_no_activity_dominates`, añadir `"encargos": Balance.contracts_per_day(db, s[1])` al diccionario de actividades.
- [ ] **Step 2: Run** → si pasa sin tocar nada, igualmente seguir; si falla, el mensaje muestra las cifras.
- [ ] **Step 3: Implement** `contracts_per_day` y ajustar `params.carga` (y en proporción pasajeros y explorar) en `ajustes.tres` hasta que la regla «ninguna actividad da más del doble que otra» se cumpla con margen. Añadir la fila «Encargos: carga de un salto» a `Balance.report` y a la tabla de `docs/equilibrado.md`, más una línea en «Suposiciones» y en «Cambios que salieron de esta hoja» si cambia algún número.
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Equilibrado: los encargos entran en la hoja».

### Task 6: Pestaña Encargos en la estación

**Files:**
- Create: `scripts/ui/contract_board.gd`
- Modify: `scenes/station/station.tscn` (pestaña nueva `Encargos` con un `ScrollContainer`), `scripts/station/station.gd`
- Test: `tests/unit/test_station.gd`

**Interfaces:**
- Produces: `class_name ContractBoard extends VBoxContainer` con `signal changed(text: String)` y `func show_for(station_ids: Array[String], deliver_at: String) -> void` (`deliver_at` `""` = sin parte de entregar). Cada oferta: una fila con `describe(c)`, «Plazo: quedan N días (día D)», «%d cr», los requisitos en verde o rojo, «Tu alcance actual no llega a <sistema>» si `reachable_now` es `false`, y el botón **Aceptar** (desactivado con `block_reason` como texto de ayuda y visible debajo). Debajo, «Para entregar aquí»: los activos con `dest == deliver_at`, con **Entregar** (desactivado con `missing_text`). Sin ofertas: «Hoy no hay encargos en esta estación.».

- [ ] **Step 1: Write the failing tests:**
  - `test_contracts_tab_lists_offers`: abrir Ojo de Ámbar (helper `_open`); existe la pestaña `Encargos` y hay al menos un botón «Aceptar».
  - `test_contracts_tab_deliver_button`: con una carga activa cuyo `dest` es la estación abierta, aparece «Entregar» habilitado; al pulsarlo (`emit_signal("pressed")`) sube `GameState.credits`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** `ContractBoard` según la maqueta «Encargos» (filas con icono por tipo, requisitos en verde `✓` o rojo `✕`, precio en melocotón, columna «Para entregar aquí» con barra de avance y placa de bitácora) y la pestaña: `station.gd` llama a `board.show_for([st.id], st.id)` en `_refresh()` y pone en `info` los textos de `changed`.
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Estación: pestaña Encargos».

### Task 7: Diario, avisos y mapa

**Files:**
- Create: `scripts/ui/contract_log.gd`
- Modify: `scripts/controls.gd`, `scripts/ui/controls_help.gd`, `scripts/space/space_flight.gd`, `scripts/base/base.gd`, `scripts/ui/galaxy_map.gd`
- Test: `tests/unit/test_contracts.gd`, `tests/unit/test_controls_help.gd`

**Interfaces:**
- Produces: acción `"bitacora"` = `[KEY_B]`; entrada de ayuda en `space` y `base`: «Bitácora de encargos: activos, plazos y destino».
- Produces: `class_name ContractLog extends "res://scripts/ui/modal_panel.gd"` con `func open() -> void`, según la maqueta 15 (días que quedan en grande, en naranja si queda 2 o menos; el marcado con borde naranja). Título «Bitácora de encargos (N / 3)». Por encargo: `describe`, «Quedan N días», pago, avance («12 / 20 entregados», «Datos: pendiente / conseguidos»), botón **Marcar destino** y botón **Abandonar** (el primer clic cambia el texto a «¿Seguro? Pierdes el pago y la carga», el segundo abandona). Sin encargos: «No tienes encargos. Míralos en la estación o en el tablón de la base.».
- Produces: `GameState.marked_contract: String` (no se guarda); `space_flight.gd`: `func select_station_target(station_id: String) -> bool` (busca en el grupo `destinations` el de `label` igual al nombre de la estación y lo hace destino del supercrucero).

- [ ] **Step 1: Write the failing tests:**
  - `test_log_lists_active`: con un encargo activo, `ContractLog.new()` + `open()`: algún `Label` contiene `describe(c)` y existe un botón «Abandonar».
  - `test_log_abandon_needs_two_clicks`: el primer `pressed` deja el encargo activo; el segundo lo quita.
  - En `test_controls_help.gd`: la ayuda de `space` y la de `base` incluyen «Bitácora».
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** B abre el diario en el espacio (como el mapa, sin panel abierto) y en la base (como TAB, si no hay ventana abierta). `space_flight.gd` conecta `GameState.contract_news` a `hud.show_warning` y `base.gd` a su `show_warning` (desconectar en `_exit_tree`). «Marcar destino» pone `marked_contract`; si el destino está en el sistema actual, llama a `select_station_target`. ``base.gd` y `space_hud.gd` añaden la placa fija «ENCARGOS · N / 3» (maquetas 02 y 03) con cada activo y sus días; `contract_news` también entra en `GameState.night_report` (plan de interfaz, tarea 8). `galaxy_map.gd` dibuja un rombo melocotón junto a los sistemas de los encargos activos (más grande en el marcado) y `system_info` añade «Encargos: N» cuando haya.
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Bitácora de encargos (B), avisos y marcas en el mapa».

### Task 8: Tablón de encargos en la base

**Files:**
- Create: `scripts/base/contract_board_spot.gd`, `scripts/ui/contract_board_ui.gd`
- Modify: `scripts/visual/models/industry_models.gd`, `scripts/visual/base_models.gd`, `scripts/base/base.gd`
- Test: `tests/unit/test_base_scene.gd`

**Interfaces:**
- Consumes: `ContractBoard` (tarea 6), `GameState.board_stations()` (tarea 4).
- Produces: `IndustryModels.notice_board() -> Node3D` (unos 15 000 triángulos en calidad alta: dos postes con zapata, tejadillo, tablero de corcho con marco, una docena de hojas clavadas con chinchetas, un farol; 1,6 m de ancho, 2,2 m de alto, frente a −Z) y `BaseModels.notice_board()` con caché, como los demás.
- Produces: `contract_board_spot.gd` (extiende `interactable.gd`, `prompt = "E: tablón de encargos"`, `interact` llama a `base().open_contract_board()`); `ContractBoardUI` (extiende `modal_panel.gd`, maqueta 14, rótulo «TABLÓN DE ENCARGOS · EN TU BASE», título «Ojo de Ámbar · Brasa», chips de encargos y bodega, nota «Lo que aceptes se carga en la bodega de tu nave.», contiene un `ContractBoard` con `show_for(GameState.board_stations(), "")`).

- [ ] **Step 1: Write the failing test** `test_contract_board_in_base`: instanciar la base; hay un nodo en el grupo `interactables` con el texto «tablón» en `get_prompt()`, a menos de 4 m de la consola de reparación; `open_contract_board()` añade un `ContractBoardUI` al HUD.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** `base.gd` crea en `_apply_new_look()` un `Node3D` con `contract_board_spot.gd` en `(0.6, 0, 10)` mirando a −Z, con el modelo y un `StaticBody3D` de caja `1.7 × 2.2 × 0.4`. `open_contract_board()` usa `_open_modal` como el almacén. Ver el modelo con `ver_modelo …/tablon.png IndustryModels notice_board "[]"` desde dos ángulos antes de dar la tarea por hecha.
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Base: tablón de encargos».

### Task 9: La carga del encargo no sale de la nave y repaso final

**Files:**
- Modify: `scripts/ui/transfer_ui.gd`
- Test: `tests/unit/test_contracts.gd`

- [ ] **Step 1: Write the failing test** `test_transfer_hides_cargo_move` *(Review Focus 5)*: con una carga aceptada, abrir `TransferUI` entre mochila y bodega; la fila de la carga no tiene botón y lleva la nota «carga de encargo»; la carga sigue en la bodega.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** en `_fill`: los objetos de categoría `"encargo"` salen como `Label` con «(carga de encargo: no se puede sacar)» en vez de botón.
- [ ] **Step 4: Run** → `ALL PASSED`. Después, partida de prueba guiada por el guion de capturas: sacar capturas de la pestaña Encargos (`pruebas_estilo/captura_estacion.gd` con la pestaña de índice 3), del diario y del tablón, y revisarlas.
- [ ] **Step 5: Commit** «Encargos: la carga no se saca de la nave».
