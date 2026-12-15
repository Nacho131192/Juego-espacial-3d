# Naves, parte 1: módulos y equipamiento (con el caza) — plan de construcción

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** El caza tiene huecos con módulos que se compran, montan, desmontan, guardan y venden en el Taller; energía, escudo, reparto de potencia (V) y panel de nave (I); las partidas guardadas conservan sus cuatro mejoras como módulos.

**Architecture:** Dos fichas nuevas (`ModuleData`, `ShipData`) cargadas por `ContentDB`. Una clase pura `Loadout` (nave equipada: huecos → módulo, cabe/energía/estadísticas) que no toca nada más. `GameState` guarda un `Loadout` en `ship` y la lista `stored_modules`, aplica sus estadísticas (bodega, casco, alcance, minería, escudo) y expone comprar/montar/desmontar/vender con motivo. La nave del espacio lee de ahí velocidad, herramientas y escudo. `Loadout` ya lleva `ship_id` para que la parte 2 pueda tener varias.

**Tech Stack:** Godot 4.8, GDScript, ejecutor de pruebas propio.

**Spec:** [`docs/superpowers/specs/2026-12-15-naves-y-modulos-design.md`](../specs/2026-12-15-naves-y-modulos-design.md) (apartados 5, 7, 8 y 9; la parte 2 queda fuera).

## Global Constraints

- Pruebas: `godot --headless --path . -s res://tests/test_runner.gd` termina en `ALL PASSED` al final de cada tarea. Godot está en `C:/Users/nache/Desktop/Godot_v4.8-stable_win64_console.exe`.
- GDScript con tipos explícitos; nunca `:=` con un valor sin tipo (el proyecto no compila).
- Todo el contenido en fichas `.tres`; las cifras del diseño son provisionales y viven en las fichas.
- Un módulo interno o de herramienta cabe si su tamaño ≤ el del hueco; un básico, solo si su tamaño = el del hueco.
- No se puede montar nada si el gasto total pasaría del total de la planta.
- Toda pantalla nueva en estilo C con `UiStyle` y con maqueta aprobada por el autor antes de construirla (tarea 6).
- Toda tecla nueva va a `scripts/ui/controls_help.gd` (ENTRIES) y al README (sección Controles).
- Todo botón desactivado dice por qué.
- Las partidas guardadas anteriores (versión 3, con `upgrades`) cargan con lo mismo que tenían: bodega 40, casco 150, alcance 14, minería 2 si las compraron.
- Cada tarea acaba con un commit en la rama de trabajo con el pie de autoría de la sesión.

## Review Focus

1. **Partida antigua con las cuatro mejoras:** carga con bodega 40, casco máximo 150, alcance base 14, minería 2, y el gasto cabe en la planta 2C (prueba en la tarea 3).
2. **Desmontar o cambiar una bodega con más carga de la que cabría:** se rechaza con motivo y no cambia nada (prueba en la tarea 3).
3. **Cambiar la planta por una peor que no cubre el gasto actual:** se rechaza con motivo (prueba en la tarea 2).
4. **Daño mayor que el escudo que queda:** el sobrante pasa al casco; sin módulo de escudo todo va al casco como hoy (prueba en la tarea 5).
5. **Sin láser minero montado:** la barra no tiene esa casilla, las teclas 1…n eligen bien y la casilla elegida no se sale de la barra (prueba en la tarea 4).

---

### Task 1: Fichas de módulos y del caza

**Files:**
- Create: `scripts/data/module_data.gd`, `scripts/data/ship_data.gd`, `scripts/tools/gen_modules.gd` (genera las fichas), `data/modules/*.tres`, `data/ships/caza.tres`
- Modify: `scripts/core/content_db.gd`
- Test: `tests/unit/test_modules.gd` (nuevo)

**Interfaces:**
- Produces `class_name ModuleData extends Resource`: `id`, `display_name`, `description`, `kind: String` (`"planta"`, `"motores"`, `"salto"`, `"bodega"`, `"escudo"`, `"blindaje"`, `"pasaje"`, `"laser_combate"`, `"laser_minero"`), `slot_type: String` (`"core"`, `"tool"`, `"internal"`), `size: int`, `rating: String` (`""`, `"C"`, `"B"`, `"A"`), `price: int`, `energy: float` (gasto), `value: float` (total de energía, multiplicador de motores, alcance, huecos, puntos de escudo, casco extra, plazas o potencia de minería), `requires: Dictionary`, `sold_at_kinds: Array[String]`.
- Produces `class_name ShipData extends Resource`: `id`, `display_name`, `description`, `price: int`, `hull: int`, `speed_mult: float`, `turn_mult: float`, `core_size: int`, `tool_sizes: Array[int]`, `internal_sizes: Array[int]`, `default_modules: Dictionary` (clave de hueco → id de módulo).
- Claves de hueco: `"core_planta"`, `"core_motores"`, `"core_salto"`, `"tool_0"`, `"tool_1"`…, `"int_0"`, `"int_1"`…
- Produces `ContentDB.modules: Dictionary`, `ContentDB.ships: Dictionary`, `ContentDB.module(id) -> ModuleData`, `ContentDB.ship(id) -> ShipData`.
- Ids de módulo: `planta_<tamaño><calidad>` (p. ej. `planta_2c`), `motores_2b`, `salto_2a`, `escudo_1c`…, `bodega_1`/`bodega_2`/`bodega_3`, `blindaje_1`…`blindaje_3`, `pasaje_2`, `laser_combate_1`, `laser_minero_1`, `laser_minero_mk2_1`.

- [ ] **Step 1: Write the failing tests** en `tests/unit/test_modules.gd`:
  - `test_modules_load`: `ContentDB.new().load_all()`; hay 9 plantas, 9 motores, 9 motores de salto, 9 escudos, 3 bodegas, 3 blindajes, 1 pasaje y 3 láseres (46 fichas); `module("planta_2a").value == 18.0`; `module("salto_2a").value == 14.0`; `module("salto_1a").value == 10.0`; `module("bodega_3").value == 20.0`; `module("escudo_2b").value == 72.0` y `energy == 3.0`; `module("pasaje_2").value == 4.0` y `size == 2`; `module("laser_minero_mk2_1").energy == 1.5`.
  - `test_jump_2a_keeps_materials`: `module("salto_2a").requires == {"aleacion_titanio": 2, "ambar_estelar": 1, "circuitos": 2}` y `sold_at_kinds == ["industrial"]`.
  - `test_caza_sheet`: `ship("caza")`: `core_size == 2`, `tool_sizes == [1, 1]`, `internal_sizes == [3, 3, 2]`, `hull == 100`; `default_modules` monta `planta_2c`, `motores_2c`, `salto_2c`, `bodega_3` en `int_0`, `laser_combate_1` en `tool_0` y `laser_minero_1` en `tool_1`.
- [ ] **Step 2: Run** las pruebas → FAIL.
- [ ] **Step 3: Implement.** Las fichas las escribe `scripts/tools/gen_modules.gd` (un `extends SceneTree` que se ejecuta una vez con `godot --headless --path . -s res://scripts/tools/gen_modules.gd` y guarda con `ResourceSaver`); se dejan en el repositorio tanto el generador como las fichas. Valores (diseño 5.4):

| Tipo | Valor por tamaño 1 / 2 / 3 | Calidad | Gasto | Precio |
|---|---|---|---|---|
| planta | C 8/12/16 · B 10/15/20 · A 12/18/24 | C, B, A | 0 | base 300/800/2000 × C 1 · B 1,8 · A 3 |
| motores | multiplicador C 1,00 · B 1,08 · A 1,15 | C, B, A | 2 × tamaño | igual que planta |
| salto | 1: C 8 · B 9 · A 10 · 2: C 10 · B 12 · A 14 · 3: C 12 · B 14 · A 16 | C, B, A | 2 × tamaño | planta × 1,3; `salto_2a` vale 2.500 y pide materiales |
| escudo | 30/60/100 × C 1,0 · B 1,2 · A 1,4 | C, B, A | tamaño × C 1 · B 1,5 · A 2 | base 600/1500/3000 × C 1 · B 1,5 · A 2 |
| bodega | 5/10/20 | — | 0 | 300/700/1500 |
| blindaje | 50/100/150 | — | 0 | 1800/3600/5400 |
| pasaje | 4 (solo tamaño 2) | — | 1 | 900 |
| láseres | combate: 1 · minero: 1 · minero Mk2: 2 (solo tamaño 1) | — | 1 · 1 · 1,5 | 500 · 400 · 1200 |

  Nombres visibles: «Planta de energía 2C», «Motores 2B», «Motor de salto 2A», «Escudo 1C», «Bodega (tamaño 3)», «Blindaje (tamaño 1)», «Módulo de pasaje», «Láser de combate», «Láser minero», «Láser minero Mk2». `ContentDB.load_all` carga `root + "/modules"` y `root + "/ships"`.
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Naves: fichas de módulos y del caza».

### Task 2: Nave equipada (`Loadout`)

**Files:**
- Create: `scripts/core/loadout.gd`
- Test: `tests/unit/test_modules.gd`

**Interfaces:**
- Consumes: `ModuleData`, `ShipData`, `ContentDB` (tarea 1).
- Produces `class_name Loadout extends RefCounted`:
  - `var ship_id: String`, `var slots: Dictionary` (clave de hueco → id de módulo o `""`), `var content: ContentDB`.
  - `static func from_ship(db: ContentDB, ship_id: String) -> Loadout` (con el equipo de serie).
  - `func slot_keys() -> Array[String]` (en orden: básicos, herramientas, internos), `func slot_type(key: String) -> String`, `func slot_size(key: String) -> int`, `func module_at(key: String) -> ModuleData`.
  - `func why_not_fit(key: String, module_id: String) -> String` (`""` si cabe; si no, el motivo: «No cabe: hueco de tamaño 1», «Este hueco es para motores», «Falta energía: 12,5 de 12»).
  - `func mount(key: String, module_id: String) -> String` (devuelve el id que había, o `""`); `func unmount(key: String) -> String` (devuelve el id quitado; los básicos no se pueden desmontar: `""`).
  - `func energy_used() -> float`, `func energy_total() -> float`, y las estadísticas: `func hold_capacity() -> int`, `func max_hull() -> int` (casco de la nave + blindajes), `func jump_base() -> float`, `func speed_mult() -> float` (nave × motores), `func turn_mult() -> float`, `func mining_power() -> float` (suma de láseres mineros), `func shield_max() -> float`, `func passenger_seats() -> int`, `func tool_kinds() -> Array[String]` (tipos de láser montados, sin repetir, en orden de hueco).
  - `func to_dict() -> Dictionary` (`{"ship_id": …, "slots": {…}}`) y `static func from_dict(db: ContentDB, d: Dictionary) -> Loadout` (ignora ids desconocidos).

- [ ] **Step 1: Write the failing tests:**
  - `test_starter_stats`: `Loadout.from_ship(db, "caza")` da `hold_capacity() == 20`, `max_hull() == 100`, `jump_base() == 10.0`, `speed_mult() == 1.0`, `mining_power() == 1.0`, `shield_max() == 0.0`, `energy_used() == 10.0`, `energy_total() == 12.0`, `tool_kinds() == ["laser_combate", "laser_minero"]`.
  - `test_fit_rules`: `why_not_fit("int_2", "bodega_3")` empieza por «No cabe»; `why_not_fit("int_2", "pasaje_2") == ""`; `why_not_fit("core_planta", "planta_1a")` no es vacío (los básicos piden el tamaño exacto); `why_not_fit("tool_0", "bodega_1")` no es vacío; `why_not_fit("int_1", "escudo_3a")` empieza por «Falta energía».
  - `test_weaker_plant_refused` (Review Focus 3): montar `escudo_2c` en `int_1` (gasto 12 de 12); `why_not_fit("int_2", "pasaje_2")` empieza por «Falta energía» (13 de 12); montar `planta_2b` (15) y luego `pasaje_2` en `int_2` (13 de 15); ahora `why_not_fit("core_planta", "planta_2c")` empieza por «Falta energía» y `mount` no se llama.
  - `test_dict_round_trip`: tras montar `escudo_1b` en `int_1`, `Loadout.from_dict(db, l.to_dict()).to_dict() == l.to_dict()`; un id desconocido en el diccionario deja el hueco vacío sin error.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** `Loadout`. `why_not_fit` comprueba en este orden: tipo de hueco, tamaño (exacto en básicos), energía con el módulo nuevo en lugar del que hay en ese hueco (para la planta, compara el gasto contra el total de la nueva).
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Naves: nave equipada con huecos, energía y estadísticas».

### Task 3: La nave en la partida, guardado y migración

**Files:**
- Modify: `scripts/autoload/game_state.gd`, `tests/unit/test_game_state.gd`, `tests/unit/test_station.gd` (las pruebas de mejoras pasan a módulos)
- Delete: `scripts/data/upgrade_data.gd`, `data/upgrades/*.tres` y `ContentDB.upgrades` / `ContentDB.upgrade()` (las cuatro ids se conservan solo como tabla de migración)
- Test: `tests/unit/test_modules.gd`

**Interfaces:**
- Consumes: `Loadout` (tarea 2).
- Produces en `GameState`:
  - `var ship: Loadout`, `var stored_modules: Array[String]`, `var shield: float`.
  - `func apply_ship() -> void`: pone `hold.capacity`, `max_hull` (y ajusta `hull` si pasa del máximo), `mining_power` y `shield` (sin pasar de `ship.shield_max()`); se llama al empezar, al cargar y tras cada cambio de módulo. `current_range()` usa `ship.jump_base()` en vez de `Galaxy.BASE_RANGE + jump_range_bonus` (y lo mismo en `tow_route`); `jump_range_bonus` desaparece.
  - `func modules_for_sale() -> Array[String]`: los que vende la estación donde estás (todas: tamaños 1 y 2 en C y B y los internos/herramientas sin calidad de tamaño ≤ 2; industriales: todo; se respeta `sold_at_kinds`).
  - `func why_not_buy(key: String, module_id: String) -> String`, `func buy_module(key: String, module_id: String) -> String` (paga, pide materiales de la bodega, monta y manda a guardados el que había; `""` si se hizo, si no el motivo).
  - `func seats_taken() -> int` (devuelve 0 hasta los encargos).
  - `func why_not_unmount(key: String) -> String` (motivos: básico; la bodega quedaría con menos sitio que la carga: «La bodega llevaría más carga de la que cabe»; pasaje con `seats_taken() > 0`: «No puedes desmontar el módulo de pasaje con pasajeros a bordo»), `func unmount_module(key: String) -> String`. `why_not_buy` y `mount_stored` también rechazan un cambio que deje la bodega con menos sitio que la carga.
  - `func mount_stored(key: String, module_id: String) -> String`, `func sell_stored(module_id: String) -> int` (80 % del precio), `const MODULE_RESALE := 0.8`.
  - Guardado: `"version": 4`, `"ship": ship.to_dict()`, `"stored_modules": […]`. Al cargar sin `"ship"`: caza de serie más la migración de `upgrades`: `bodega_ampliada` → `bodega_3` en `int_1`; `escudo_reforzado` → `blindaje_1` en `int_2`; `laser_minero_mk2` → `laser_minero_mk2_1` en `tool_1`; `motor_salto` → `salto_2a` en `core_salto`.

- [ ] **Step 1: Write the failing tests:**
  - `test_new_game_uses_caza`: tras `new_game`, `hold.capacity == 20`, `max_hull == 100`, `current_range()` con bodega vacía `== 10.0`.
  - `test_old_save_keeps_all_four_upgrades`: `load_dict` de un diccionario de versión 3 con `"upgrades": ["bodega_ampliada", "escudo_reforzado", "laser_minero_mk2", "motor_salto"]` y `"hull": 150` da `hold.capacity == 40`, `max_hull == 150`, `hull == 150`, `mining_power == 2.0`, `ship.jump_base() == 14.0`, `ship.energy_used() <= ship.energy_total()`.
  - `test_buy_module_reasons`: sin créditos, `buy_module("int_1", "escudo_1c")` devuelve un motivo que contiene «créditos» y no cambia nada; con créditos se monta, baja el dinero y `shield == ship.shield_max()`.
  - `test_buy_jump_2a_needs_materials_and_industrial`: en `taller_yunque` sin materiales devuelve un motivo con «materiales»; con ellos en la bodega se monta y se gastan; en `ojo_de_ambar` no está en `modules_for_sale()`.
  - `test_cannot_unmount_hold_with_cargo` (Review Focus 2): con dos bodegas de tamaño 3 y 30 de carga, `why_not_unmount("int_1")` contiene «carga» y `unmount_module` no cambia `hold.capacity`.
  - `test_stored_and_sold`: desmontar `escudo_1c` lo deja en `stored_modules`; `sell_stored("escudo_1c")` da el 80 % y lo quita.
  - `test_save_round_trip_v4`: `load_dict(to_dict())` conserva `ship.to_dict()` y `stored_modules`.
  - Adaptar las pruebas antiguas de `buy_upgrade` a `buy_module` con lo que comprueban (bodega 40, casco 150, motor de salto con materiales e industriales).
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** `buy_module` y el resto devuelven motivos legibles (los mismos textos los mostrará la pantalla).
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Naves: la nave equipada en la partida, guardado y paso de las mejoras a módulos».

### Task 4: Herramientas y motores en vuelo

**Files:**
- Modify: `scripts/player.gd`, `scripts/space/space_hud.gd`
- Test: `tests/unit/test_actions.gd` (o un `tests/unit/test_ship_flight.gd` nuevo)

**Interfaces:**
- Consumes: `GameState.ship.tool_kinds()`, `speed_mult()`, `turn_mult()`, `GameState.mining_power`.
- Produces en `player.gd`: `func bar_entries() -> Array[String]` (tipos de herramienta montados + `"dormir"`), `var slot: int` sigue siendo el índice en esa lista; `func sleep_slot() -> int` (sustituye a `SLEEP_SLOT`); `laser_mode` sale del tipo elegido (`"laser_combate"` → `"combat"`, `"laser_minero"` → `"mining"`). Velocidades (`cruise_speed`, `max_speed`, `turbo_speed`) y giros se multiplican por los de la nave al entrar en la escena.
- `space_hud.gd` arma la barra con `bar_entries()`: nombres «Láser combate», «Láser minero», «Dormir» e iconos `laser`, `laser_minero`, `luna`.

- [ ] **Step 1: Write the failing tests:**
  - `test_bar_follows_tools`: con el caza de serie, `bar_entries() == ["laser_combate", "laser_minero", "dormir"]`.
  - `test_bar_without_mining_laser` (Review Focus 5): tras desmontar `tool_1`, `bar_entries() == ["laser_combate", "dormir"]`; `select_slot(5)` deja `slot` dentro de la barra; elegir la última casilla es dormir.
  - `test_engines_change_speed`: con `motores_2a` montado, `player.max_speed` es 1,15 × el de serie (65).
  - `test_two_mining_lasers_add_up`: con `laser_minero_1` en `tool_0` y `laser_minero_mk2_1` en `tool_1`, `GameState.mining_power == 3.0`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** Las teclas 1…n eligen la casilla n si existe; la rueda recorre solo las que hay.
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Naves: barra de herramientas y velocidad según los módulos».

### Task 5: Escudo y reparto de potencia (V)

**Files:**
- Modify: `scripts/autoload/game_state.gd`, `scripts/player.gd`, `scripts/controls.gd` (acción `potencia`, tecla V), `scripts/ui/controls_help.gd`, `README.md`
- Test: `tests/unit/test_ship_flight.gd`

**Interfaces:**
- Produces en `GameState`: `const SHIELD_DELAY := 6.0` (la recarga empieza cuando pasan más de 6 s sin daño; solo cuenta el tiempo que sobra), `const SHIELD_REGEN := 0.10` (fracción del máximo por segundo), `func power_speed_mult() -> float` (1,10 · 1,0 · 0,90 según el modo; `player.gd` lo aplica en cada fotograma sobre las velocidades ya multiplicadas por los motores), `const POWER_MODES := ["equilibrado", "motores", "escudo"]`, `var power_mode := "equilibrado"` (no se guarda; cada partida empieza en equilibrado), `signal shield_changed(value: float, max_value: float)`, `func damage_ship(amount: int) -> void` (escudo primero, el sobrante al casco con `set_hull`), `func tick_shield(delta: float) -> void`, `func cycle_power() -> String` (devuelve el modo nuevo).
- Efectos (diseño 5.5): «motores» → velocidades × 1,10 y recarga × 0,5; «escudo» → recarga × 2 y el daño que entra al escudo × 1/1,2; velocidades × 0,90.
- `player.take_damage` usa `GameState.damage_ship`; la acción `potencia` llama a `cycle_power()` y muestra un aviso con el modo.

- [ ] **Step 1: Write the failing tests:**
  - `test_shield_absorbs_then_hull` (Review Focus 4): con `escudo_1c` (30), `damage_ship(40)` deja `shield == 0` y `hull == 90`.
  - `test_no_shield_all_to_hull`: sin escudo, `damage_ship(15)` deja `hull == 85`.
  - `test_shield_regen_waits`: tras vaciar el escudo `escudo_1c`, `tick_shield(5.0)` y `tick_shield(1.0)` lo dejan en 0; otro `tick_shield(1.0)` lo deja en 3,0.
  - `test_power_cycle_and_effects`: `cycle_power()` da «motores» y luego «escudo» y luego «equilibrado»; en «escudo», `damage_ship(12)` con 30 de escudo deja `shield == 20`.
  - `test_power_key_in_help`: `ControlsHelp.ENTRIES["space"]` tiene una entrada con la acción `potencia` en el grupo «VUELO».
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** Ayuda: «Reparto de potencia: equilibrado, motores o escudo». README: fila «V · Reparto de potencia: equilibrado / motores (más rápido) / escudo (recarga antes)».
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Naves: escudo y reparto de potencia».

### Task 6: Maquetas de las pantallas nuevas (parada para el autor)

**Files:**
- Modify: el lienzo «Interfaces de Nave 3D» (https://claude.ai/artifact/9sCYi96WGDNbvujDs9DG1f): pantallas nuevas «16 · Equipamiento» (pestaña Taller), «17 · Panel de nave» (I) y el cambio de la «03 · Espacio» (barra de escudo e indicador de potencia), en estilo C y con el mismo formato que las demás.

- [ ] **Step 1:** Leer el `SKILL.md` del tipo del lienzo y una de las maquetas existentes (`project/TallerNave.dc.html`) para seguir su formato.
- [ ] **Step 2:** Dibujar las tres maquetas con cifras de ejemplo del caza (diseño 8.1, 8.3 y 8.4): lista de huecos agrupada, módulos que caben con comparación «ahora → con esta pieza» en verde o rojo claro, barra de energía, botones con motivos de desactivado.
- [ ] **Step 3:** Publicar y **parar**: enseñar el enlace al autor y esperar su aprobación o sus cambios. Las tareas 7 y 8 no empiezan sin ella.

### Task 7: Pantalla de equipamiento (pestaña Taller)

**Files:**
- Create: `scripts/ui/outfitting.gd` (pieza reutilizable: la usará también el hangar de la parte 2)
- Modify: `scripts/station/station.gd` (la página Taller usa `Outfitting` en la columna izquierda y conserva «Reparar casco» y «Tu nave», que añade escudo y energía)
- Test: `tests/unit/test_station.gd`

**Interfaces:**
- Consumes: la API de módulos de `GameState` (tarea 3).
- Produces `class_name Outfitting extends VBoxContainer`: `signal changed`, `var allow_buy := true` (en el hangar será `false`), `func refresh() -> void`, `func select_slot(key: String) -> void`, `func offer_rows() -> Array[Dictionary]` (para las pruebas: `{"id", "price", "why", "compare"}` de los módulos que caben o se muestran para el hueco elegido), `func compare_text(module_id: String) -> Array[String]` (líneas «Bodega 20 → 30», «Energía 10 / 12 → 11 / 12», «Alcance 10,0 → 12,0 al», «Escudo — → 36»).

- [ ] **Step 1: Write the failing tests:**
  - `test_taller_lists_slots`: en `ojo_de_ambar`, la página Taller tiene un `Outfitting` con 8 huecos del caza (3 básicos, 2 herramientas, 3 internos) y los rótulos «HERRAMIENTAS», «BÁSICOS», «INTERNOS».
  - `test_compare_hold`: con `int_1` elegido, `compare_text("bodega_2")` contiene «Bodega 20 → 30».
  - `test_disabled_offer_says_why`: con 0 créditos, toda fila de `offer_rows()` tiene `why` no vacío y la pantalla muestra ese texto en vez del botón.
  - `test_buy_from_screen`: con créditos, pulsar «Comprar y montar» de `escudo_1c` en `int_1` monta el módulo y `GameState.ship.shield_max() == 30.0`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** según la maqueta aprobada en la tarea 6. Quita `upgrade_list`, `_fill_upgrades` y `_buy_upgrade` de `station.gd`.
- [ ] **Step 4: Run** → `ALL PASSED`; captura de la pestaña con `pruebas_estilo/captura_interfaz.gd -- taller <salida.png>` a 1600 × 900 y a 1280 × 720, comparada con la maqueta.
- [ ] **Step 5: Commit** «Naves: pantalla de equipamiento en el Taller».

### Task 8: Panel de nave (I) y HUD del espacio

**Files:**
- Create: `scripts/ui/ship_panel.gd` (extiende `modal_panel.gd`, no pausa, como el panel del sistema)
- Modify: `scripts/space/space_flight.gd` (abre y cierra con la acción `panel_nave`), `scripts/controls.gd` (tecla I), `scripts/space/space_hud.gd`, `scripts/ui/controls_help.gd`, `README.md`
- Test: `tests/unit/test_space_scene.gd`, `tests/unit/test_supercruise.gd`

**Interfaces:**
- Produces `space_hud.gd`: `var shield_bar: UiStyle.FillBar` (fila «ESCUDO» encima de «CASCO»; oculta si `ship.shield_max() == 0`), `var power_label: Label` (modo activo en naranja).
- Produces `ship_panel.gd`: `func module_lines() -> Array[String]` (una por módulo montado con su gasto).

- [ ] **Step 1: Write the failing tests:**
  - `test_shield_row_only_with_shield`: con el caza de serie la fila de escudo no se ve; tras montar `escudo_1c` y un fotograma, se ve y `shield_bar.fraction == 1.0`.
  - `test_power_indicator`: tras `GameState.cycle_power()`, `power_label.text` contiene «Motores».
  - `test_ship_panel_lists_modules`: `space.open_ship_panel()` da un panel cuyo `module_lines()` tiene 6 líneas con el caza de serie y contiene «Planta de energía 2C»; con el panel abierto, `player.controls_enabled == false`; al cerrarlo vuelve a `true`.
  - `test_panel_key_in_help`: `ControlsHelp.ENTRIES["space"]` tiene la acción `panel_nave` en el grupo «NAVEGACIÓN».
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** según las maquetas aprobadas. Ayuda: «Panel de nave: módulos, energía, escudo y carga». README: fila «I · Panel de nave».
- [ ] **Step 4: Run** → `ALL PASSED`; capturas del espacio con escudo y del panel.
- [ ] **Step 5: Commit** «Naves: panel de nave y escudo en el HUD».

### Task 9: Equilibrado y cierre

**Files:**
- Modify: `scripts/tools/balance.gd` y `tests/unit/test_balance.gd` (comprobaciones de módulos), `docs/equilibrado.md` (sección «Módulos»), `docs/superpowers/specs/2026-12-14-etapa-2-parte-3-encargos-design.md` (apartado 7.4: el módulo de pasaje ocupa un hueco de tamaño 2, ya no resta 6 huecos), `docs/superpowers/plans/2026-12-14-etapa-2-parte-3-encargos-entrega-1.md` (tarea 2 reescrita para usar `buy_module("int_…", "pasaje_2")`, `Loadout.passenger_seats()` y `why_not_unmount`, sin `MODULE_SPACE` ni `hold_base`)
- Test: `tests/unit/test_balance.gd`

- [ ] **Step 1: Write the failing tests** en `test_balance.gd`:
  - `test_every_module_fits_somewhere_on_the_caza`: cada módulo de tamaño ≤ 2 (y los básicos de tamaño 2) tiene al menos un hueco del caza donde `why_not_fit` no habla de tamaño ni de tipo.
  - `test_caza_can_carry_passengers_and_cargo`: caza de serie + `pasaje_2` en `int_2` cabe en energía.
  - `test_prices_rise_with_rating`: para cada tipo y tamaño con calidad, precio C < B < A.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** lo que falte; documentar en `docs/equilibrado.md` la tabla de módulos y cuánto tarda el jugador en pagar cada uno con lo que gana en un día (usar `scripts/tools/balance.gd`). Actualizar el README (sección de la Etapa 2 y plan de desarrollo) con «Naves, parte 1: módulos».
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Naves: equilibrado de módulos y encargos adaptados al módulo de pasaje».
