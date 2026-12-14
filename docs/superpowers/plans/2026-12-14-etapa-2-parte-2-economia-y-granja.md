# Etapa 2, parte 2: economía y granja · Plan de construcción

> **Para quien lo ejecute:** sub-habilidad obligatoria: `superpowers:executing-plans` (modo nativo: Claude construye directamente). Los pasos usan casillas (`- [ ]`).

**Objetivo:** que cada estación tenga su propio mercado (tipo, precios que reaccionan, estados de escasez y excedente, mercancía exclusiva), que haya contenido nuevo que solo se consigue viajando (cultivos, minerales, recetas, mejora de motor) y que la granja y la fábrica ganen profundidad (calidad, abono, frescura, semillas recuperadas, modos de fábrica, acciones en bloque).

**Arquitectura:** la identidad sigue en fichas de datos: cada objeto gana grupo, frescura y origen exclusivo; cada estación, qué produce, qué necesita y qué vende. `Market` pasa de un mercado único a llevar el estado de cada estación (variación, presión de precios y estado). La calidad no cambia el inventario: un objeto de calidad buena o excelente es otra clave (`baya_escarcha#1`), y una clase pequeña (`Stack`) traduce claves. El inventario guarda además el «día medio de cosecha» de cada montón para la frescura. `GameState` une todo al vender y comprar.

**Tecnología:** Godot 4.8, GDScript y el ejecutor de pruebas propio.

**Diseño:** [`docs/superpowers/specs/2026-12-13-etapa-2-galaxia-design.md`](../specs/2026-12-13-etapa-2-galaxia-design.md), sección 7 (incluida la 7.6).

El plan tiene **dos bloques**, y el juego queda jugable al acabar cada uno:
- **Bloque A, economía (tareas 1–8):** contenido nuevo, mercados por estación, estados, exclusivas, precios conocidos, libro de cuentas, mejora de motor y equilibrado.
- **Bloque B, granja y fábrica (tareas 9–13):** calidad y abono, frescura, modos de fábrica, acciones en bloque y panel de «listo».

## Restricciones globales

- `godot --headless --path . -s res://tests/test_runner.gd` termina en `ALL PASSED` al final de cada tarea.
- Las partidas guardadas de la Etapa 1 y de la parte 1 (versiones 1 y 2) siguen cargando. El guardado pasa a la versión 3.
- Textos de interfaz en español. Todo lo que se vea sigue la guía de estilo.
- Ninguna tecla nueva choca con las de `scripts/controls.gd`, y todas salen en el menú de controles (H).
- **No hacer commit ni subir nada sin permiso del autor.**
- Los números de este plan son provisionales: la tarea 8 (hoja de equilibrado) puede cambiarlos, y entonces se actualizan las pruebas que los citan.

## Números fijados en este plan

> **Nota tras construirlo:** varios de estos números cambiaron en la tarea 8. Los definitivos están en [`docs/equilibrado.md`](../../equilibrado.md) y en las fichas de `data/`.

| Cosa | Valor |
|---|---|
| Grupos de mercancía | `comida`, `minerales`, `piezas`, `lujo`, `energia`, `exclusiva`, `otros` (las semillas siguen sin poder venderse) |
| Estación que **produce** un grupo | lo compra y lo vende a ×0,7 |
| Estación que **necesita** un grupo | lo compra a ×1,4 |
| Margen al comprar a la estación | precio de venta ×1,15 |
| Presión por unidad | vender: ×0,97; comprar: ×1,03; límites 0,5 y 1,6 |
| Recuperación diaria de la presión | se acerca a 1 un 40 % cada día |
| Variación diaria | ±10 %, por estación |
| Estado de estación | 10 % al día de entrar; dura 3–5 días; escasez ×1,6 al comprarte; excedente ×0,6 en lo que vende |
| Exclusiva | +8 % por año luz desde su origen, hasta ×2 |
| Calidad | normal ×1, buena ×1,25, excelente ×1,5; claves `id`, `id#1`, `id#2` |
| Frescura | tras `fresh_days` días, −10 % por día, mínimo 40 % |
| Semilla recuperada | 10 %; 40 % con abono |
| Fábrica | rápido: tiempo ×0,5 y calidad −1; cuidadoso: tiempo ×2 y calidad +1 |
| Mejora de motor | alcance +4 al (de 10 a 14); 2500 cr + 2 aleación + 2 circuitos + 1 ámbar; solo en estaciones industriales |
| Rumores | 50 cr; revelan el mercado de las estaciones de 3 sistemas |
| Arranque | 2 células en la bodega |

**Contenido nuevo** (precio base por unidad; cada cosecha da 3)

| Objeto | Grupo | Precio | Notas |
|---|---|---|---|
| Trigo solar | comida | 30 | 3 días; semilla 35 cr en Cuna Verde; no caduca |
| Baya de escarcha | comida | 28 | 4 días, rebrota cada 2; semilla 120 cr en Escarcha; fresca 2 días |
| Raíz de magma | comida | 90 | 6 días; semilla 90 cr en Caldera; no caduca |
| Flor de nebulosa | lujo | 130 | 7 días; semilla 150 cr en Velo Violeta; fresca 1 día |
| Cobre | minerales | 20 | común en Yunque; raro (25 %) en el cinturón de Brasa |
| Hielo | minerales | 15 | común en los anillos de Escarcha |
| Titanio | minerales | 45 | raro (30 %) en Yunque; común en Umbral |
| Ámbar estelar | minerales | 150 | raro (30 %) en Relicario |
| Fluorita de vacío | minerales | 110 | rara en Velo Violeta (50 %) y Umbral (60 %) |
| Pan estelar | comida | 85 | 2 trigo → 1; 60 min |
| Mermelada de escarcha | comida | 150 | 3 bayas + 1 hielo → 1; 90 min |
| Aleación de titanio | piezas | 140 | 2 titanio + 1 hierro → 1; 120 min |
| Circuitos | piezas | 150 | 2 cobre + 1 cristal → 1; 120 min |
| Estofado de magma | comida | 190 | 1 raíz + 1 calabaza → 1; 90 min |
| Perfume de nebulosa | lujo | 520 | 2 flores + 1 fluorita → 1; 180 min |
| Restos de cosecha | otros | 2 | 1 por cosecha |
| Abono | otros | 25 | 3 restos + 1 hielo → 2; 30 min |

Los objetos de la Etapa 1 reciben grupo: brote, calabaza, helecho y conserva → `comida`; hierro y cristal → `minerales`; placa → `piezas`; célula → `energia`. Frescura: brote 3 días, helecho 2.

**Exclusivas** (grupo `exclusiva`; se compran solo en su estación de origen, al precio base)

| Objeto | Origen (estación) | Precio |
|---|---|---|
| Conserva del tío | Brasa (ojo_de_ambar) | 70 |
| Queso de algas | Cuna Verde (granero_cuna) | 80 |
| Herramientas forjadas | Yunque (taller_yunque) | 120 |
| Licor de hielo | Escarcha (invernadero_albor) | 100 |
| Especias de la Liga | Encrucijada (mercado_encrucijada) | 90 |
| Sal volcánica | Caldera (puesto_calima) | 110 |
| Seda de nebulosa | Velo Violeta (refugio_lila) | 160 |
| Reliquias de contrabando | Ceniza (bastion_ceniza) | 200 |

**Estaciones**

| Estación | Produce | Necesita | Vende además |
|---|---|---|---|
| ojo_de_ambar | – | – | semillas de brote, calabaza y helecho |
| granero_cuna | comida | minerales, piezas | semilla de trigo solar |
| taller_yunque | piezas | comida | mejora de motor |
| invernadero_albor | – | energia, piezas | semilla de baya de escarcha |
| mercado_encrucijada | – | – | rumores |
| puerto_vado | – | lujo | – |
| puesto_calima | minerales | comida | semilla de raíz de magma |
| refugio_lila | – | comida, energia | semilla de flor de nebulosa |
| bastion_ceniza | – | lujo, energia | – |

## Lo que hay que vigilar

1. **Partida vieja:** una partida de la versión 1 o 2 carga con mercados nuevos por defecto, inventarios sin fecha de cosecha (cuentan como recién cosechados) y parcelas sin abono. *(Prueba en la tarea 3.)*
2. **Comprar y vender en la misma estación** nunca da beneficio, ni repitiendo. *(Prueba en la tarea 3.)*
3. **Montones mezclados:** juntar frescos de días distintos promedia la edad; mover una parte entre inventarios conserva la edad; la calidad nunca se mezcla (son claves distintas). *(Pruebas en las tareas 9 y 10.)*
4. **Bodega llena al cosechar o recoger:** si no caben la cosecha, los restos y la semilla recuperada, no se pierde nada: la cosecha exige sitio para sus unidades, y los extras solo entran si caben. *(Prueba en la tarea 9.)*
5. **Receta con ingredientes de varias calidades:** el producto toma la calidad más baja usada, y se gastan primero los de mejor calidad. *(Prueba en la tarea 11.)*

---

## Bloque A: economía

### Tarea 1: Objetos nuevos, grupos y minerales en los asteroides

**Archivos:**
- Modificar: `scripts/data/item_data.gd`, `scripts/data/belt_data.gd`, `scripts/asteroid.gd`, `scripts/space/ore_pickup.gd`, `scripts/space/space.gd`, `scripts/space/system.gd`, `scripts/ui/galaxy_map.gd`, `scripts/ui/system_panel.gd`
- Crear: fichas en `data/items/`, `data/crops/` y `data/recipes/` (tabla de arriba); modificar las fichas de `data/systems/` (minerales)
- Pruebas: `tests/unit/test_content.gd`, `tests/unit/test_mining.gd`, `tests/unit/test_systems.gd`

**Interfaces:**
- Produce:
  - `ItemData.group: String`, `ItemData.fresh_days: int = 0` (0 = no caduca), `ItemData.exclusive_origin: String = ""` (id del sistema), `ItemData.color: Color` (tinte del fragmento y del asteroide).
  - `BeltData.common_id := "hierro"`, `BeltData.rare_id := "cristal"`; `crystal_chance` pasa a llamarse `rare_chance` (las fichas se regeneran).
  - `asteroid.gd`: `common_id`, `rare_id`, `has_rare` (sustituye a `has_crystal`); `static roll_drops(r: float, common: String, rare: String, has_rare: bool, rng) -> Dictionary`.
  - Minerales por sistema: Brasa cinturón hierro + cobre 25 %, zona peligrosa hierro + cristal 100 %; Cuna hierro; Yunque cobre + titanio 30 %; Escarcha hielo + cristal 50 %; Encrucijada hierro + cristal 20 %; Caldera hierro + cristal 40 %; Velo hierro + fluorita 50 %; Ceniza hierro + cristal 30 %; Relicario hierro + ámbar 30 %; Umbral titanio + fluorita 60 %.

- [ ] **Paso 1: Pruebas.**
```gdscript
func test_new_items_and_groups():        # test_content.gd
	assert_eq(db.item("trigo_solar").group, "comida")
	assert_eq(db.item("flor_nebulosa").group, "lujo"); assert_eq(db.item("flor_nebulosa").fresh_days, 1)
	assert_eq(db.item("celula_energia").group, "energia"); assert_eq(db.item("brote_estelar").fresh_days, 3)
	assert_eq(db.item("queso_algas").exclusive_origin, "cuna_verde")
	assert_eq(db.recipe("perfume").inputs, {"flor_nebulosa": 2, "fluorita_vacio": 1})
	assert_eq(db.crop("baya").regrow_days, 2); assert_eq(db.crop_for_seed("semilla_trigo").id, "trigo")
	# todo ingrediente y producto de toda receta existe como objeto; todo objeto no semilla tiene grupo
func test_roll_drops_uses_belt_minerals():   # test_mining.gd
	var d := Asteroid.roll_drops(10.0, "cobre", "titanio", true, rng)
	assert_eq(d.get("cobre", 0) + d.get("titanio", 0), 10); assert_false(d.has("hierro"))
func test_belt_minerals():               # test_systems.gd
	assert_eq(db.system("yunque").belts[0].common_id, "cobre"); assert_eq(db.system("relicario").belts[0].rare_id, "ambar_estelar")
```
Además: en Yunque los fragmentos son de cobre o titanio (escena), y el mapa dice «minerales posibles: cobre, titanio».
- [ ] **Paso 2:** ejecutar; deben fallar.
- [ ] **Paso 3: Implementar.** Las fichas nuevas se generan con un script de un solo uso guardado en la carpeta temporal (como en la parte 1) y luego se borran del proyecto. El fragmento y el asteroide raro toman el color del mineral. `minerals_text` y `system_info` leen `common_id` y `rare_id`.
- [ ] **Paso 4:** ejecutar todas las pruebas: `ALL PASSED`.

### Tarea 2: Fichas de estación: qué produce, necesita y vende

**Archivos:**
- Modificar: `scripts/data/station_data.gd`, fichas de `data/systems/`, `scripts/data/upgrade_data.gd`, `data/upgrades/`
- Crear: `data/upgrades/motor_salto.tres`
- Prueba: `tests/unit/test_systems.gd`

**Interfaces:**
- Produce: `StationData.produces: Array[String]`, `needs: Array[String]`, `sells_items: Array[String]` (semillas y exclusiva), `sells_rumors: bool`. `UpgradeData.requires: Dictionary` (objeto → cantidad), `UpgradeData.sold_at_kinds: Array[String]` (vacío = en todas). Nuevo valor de `stat`: `"jump_range"` (suma `value` a `GameState.jump_range_bonus`).

- [ ] **Paso 1: Pruebas:** `granero_cuna` produce `["comida"]`, necesita `["minerales", "piezas"]` y vende `["semilla_trigo", "queso_algas"]`; `mercado_encrucijada.sells_rumors`; cada exclusiva la vende exactamente una estación, la de su sistema de origen; `motor_salto` requiere `{"aleacion_titanio": 2, "circuitos": 2, "ambar_estelar": 1}`, cuesta 2500 y se vende en `["industrial"]`.
- [ ] **Paso 2:** fallan. **Paso 3:** implementar y regenerar fichas. **Paso 4:** `ALL PASSED`.

### Tarea 3: Mercado por estación

**Archivos:**
- Modificar: `scripts/core/market.gd`, `scripts/autoload/game_state.gd`
- Pruebas: `tests/unit/test_market.gd`, `tests/unit/test_game_state.gd`, `tests/unit/test_save.gd`

**Interfaces:**
- Produce en `Market` (estado por estación en `stations: Dictionary`, id → `{"variation": {}, "pressure": {}, "state": {}}`):
  - `price(station: StationData, id: String) -> int` — lo que la estación te paga por la siguiente unidad (base × tipo × variación × presión × estado; exclusivas: base × distancia, sin tipo).
  - `sell(station, id, qty, multiplier := 1.0) -> int`
  - `buy_price(station, id) -> int` (−1 si no lo vende; vende: `sells_items`, los objetos de los grupos que produce y, donde `sells_cells`, las células al precio de `cell_price_factor`)
  - `buy(station, id, qty) -> int` (coste total; sube la presión)
  - `can_sell(id) -> bool`
  - `advance_day(day: int, galaxy_seed: int)` — variación, recuperación de presión y estados (tarea 4)
  - `trend(station, id) -> int` (−1, 0, 1 frente al precio sin presión ni variación, umbral 5 %)
  - `to_dict()` / `load_dict()` (el formato viejo se ignora sin error)
- `GameState.sell(key, qty, from) -> int` y `GameState.buy(id, qty, into) -> bool` usan `current_station()` (sin estación atracada: `ojo_de_ambar`). `buy_cells` pasa por `Market.buy`. Guardado `"version": 3`.
- `exclusive_factor(item, system_id) -> float` en `Galaxy`: `min(1 + 0.08 × distancia(origen, sistema), 2.0)`.

- [ ] **Paso 1: Pruebas** (con variación fijada a 1 en la prueba):
```gdscript
func test_kind_factors():
	assert_eq(m.price(yunque, "pan_estelar"), 119)      # 85 × 1,4
	assert_eq(m.price(cuna, "pan_estelar"), 59)         # 85 × 0,7 = 59,5 (el redondeo lo deja en 59)
	assert_eq(m.price(ojo, "pan_estelar"), 85)
	assert_eq(m.buy_price(cuna, "pan_estelar"), 68)     # 59,5 × 1,15
	assert_eq(m.buy_price(yunque, "pan_estelar"), -1)
func test_pressure_and_recovery():
	m.sell(ojo, "hierro", 10); assert_eq(m.price(ojo, "hierro"), 9)        # 12 × 0,97^10
	m.advance_day(2, 1); m.advance_day(3, 1); m.advance_day(4, 1)
	assert_true(m.price(ojo, "hierro") >= 11)
func test_no_profit_in_same_station():
	# comprar 10 de pan en Cuna y venderlos allí mismo: el total cobrado < el total pagado; repetido 3 veces, igual
func test_exclusive_grows_with_distance():
	assert_eq(m.price(granero_cuna, "queso_algas"), 80)
	assert_eq(m.price(taller_yunque, "queso_algas"), 80 * 2)     # 13,9 al → tope ×2
	assert_eq(m.price(ojo, "queso_algas"), 123)                    # 6,7 al → ×1,537
func test_old_market_save_loads():
	m.load_dict({"variation": {"hierro": 1.05}, "sold": {"hierro": 3}}); assert_eq(m.price(ojo, "hierro"), 12)
```
En `test_game_state.gd`: vender en Yunque con `station_id = "taller_yunque"` paga ×1,4; comprar pan en Cuna lo mete en la bodega y sube el siguiente precio. En `test_save.gd`: una partida de la versión 2 carga con mercados por defecto.
- [ ] **Paso 2:** fallan. **Paso 3:** implementar; adaptar las pruebas viejas de `test_market.gd` a la nueva firma conservando lo que comprueban. **Paso 4:** `ALL PASSED`.

### Tarea 4: Estados de estación

**Archivos:**
- Modificar: `scripts/core/market.gd`
- Prueba: `tests/unit/test_market.gd`

**Interfaces:**
- Produce: `Market.state_of(station_id) -> Dictionary` (`{}` o `{"kind": "escasez"|"excedente", "group": String, "days_left": int}`), `Market.state_text(station_id) -> String` («Escasez de comida: paga más», «Excedente de piezas: vende más barato» o `""`), `Market.set_state(station_id, kind, group, days)` (para pruebas y rumores).
- Reglas: en `advance_day`, cada estación sin estado tira `rng` sembrado con `hash([galaxy_seed, station_id, day])`: 10 % de entrar. Excedente solo de un grupo que produce; escasez de un grupo entre comida, minerales, piezas, lujo y energía que no produce. Si puede haber de los dos tipos, 50 % cada uno. Dura 3–5 días y `days_left` baja cada día.

- [ ] **Paso 1: Pruebas:** con `set_state("taller_yunque", "escasez", "comida", 3)`, `price(yunque, "pan_estelar") == 190` (85 × 1,4 × 1,6); con excedente de piezas, `buy_price(yunque, "placa_metal")` baja a ×0,6; tras 3 `advance_day` el estado desaparece; con la misma semilla y los mismos días, los estados son idénticos; en 200 días simulados, cada estación pasa entre el 15 % y el 45 % de los días con estado.
- [ ] **Paso 2:** fallan. **Paso 3:** implementar. **Paso 4:** `ALL PASSED`.

### Tarea 5: La estación por dentro: comprar, vender, flechas, estado y mejora de motor

**Archivos:**
- Modificar: `scripts/station/station.gd`, `scripts/autoload/game_state.gd`, `scripts/core/content_db.gd`
- Pruebas: `tests/unit/test_station.gd`, `tests/unit/test_game_state.gd`

**Interfaces:**
- Produce: la lista de compra sale de `Market.buy_price` (semillas, mercancías producidas, exclusiva, células); la de venta muestra precio y flecha (▲ ▼ ＝) con `Market.trend`; un rótulo muestra `state_text`. Las mejoras se filtran por `sold_at_kinds` y muestran sus requisitos. `GameState.buy_upgrade(id)` exige y consume `requires` de la bodega, y aplica `jump_range`. `ContentDB.label(key) -> String` (nombre con la calidad entre paréntesis; se usa desde la tarea 9).

- [ ] **Paso 1: Pruebas:** en `taller_yunque` aparece «Motor de salto mejorado» y en `ojo_de_ambar` no; comprarlo sin los materiales falla y con ellos deja `current_range() == 14` con la bodega vacía y gasta 2500 cr y los 5 objetos; en `granero_cuna` la lista de compra incluye «Semilla de trigo solar», «Queso de algas» y «Pan estelar»; con escasez activa, el rótulo de estado contiene «Escasez»; guardar y cargar conserva la mejora y el alcance.
- [ ] **Paso 2:** fallan. **Paso 3:** implementar. **Paso 4:** `ALL PASSED`; captura de la estación de Yunque para revisar que todo cabe.

### Tarea 6: Precios conocidos, rumores y mapa

**Archivos:**
- Modificar: `scripts/autoload/game_state.gd`, `scripts/station/station.gd`, `scripts/ui/galaxy_map.gd`
- Pruebas: `tests/unit/test_game_state.gd`, `tests/unit/test_galaxy_map.gd`

**Interfaces:**
- Produce: `GameState.known: Dictionary` (id de estación → `{"day": int, "state": String, "prices": {id: int}}`); `GameState.learn_station(station_id)` (se llama al atracar); `GameState.buy_rumors() -> Array[String]` (50 cr; aprende las estaciones de 3 sistemas distintos del actual, elegidos con `hash([galaxy_seed, day])`; devuelve sus nombres; `[]` si no hay dinero o la estación no vende rumores). El mapa, en cada sistema con estaciones conocidas, añade por estación: «compra caro: …», «vende barato: …», el estado y «(visto el día N)».

- [ ] **Paso 1: Pruebas:** antes de atracar, `system_info("yunque")` no contiene «compra caro»; tras `learn_station("taller_yunque")` contiene «compra caro: comida» y «visto el día 1»; `buy_rumors()` en `mercado_encrucijada` con 100 cr deja 50 y aprende estaciones de 3 sistemas; en `ojo_de_ambar` devuelve `[]`; `known` sobrevive a guardar y cargar.
- [ ] **Paso 2:** fallan. **Paso 3:** implementar (botón «Comprar rumores (50 cr)» en la estación). **Paso 4:** `ALL PASSED`.

### Tarea 7: Libro de cuentas y 2 células al empezar

**Archivos:**
- Modificar: `scripts/autoload/game_state.gd`, `scripts/station/station.gd`
- Pruebas: `tests/unit/test_game_state.gd`, y las que asumían la bodega vacía al empezar

**Interfaces:**
- Produce: `GameState.ledger: Dictionary` (día → `{"granja": int, "mineria": int, "comercio": int, "piratas": int}`, se conservan 7 días); `GameState.bought: Dictionary` (clave → unidades compradas aún sin vender); `GameState.ledger_text(day) -> String`. Reglas: al vender, las unidades que constan como compradas cuentan como `comercio`; el resto, por grupo: minerales y piezas → `mineria`; lo demás → `granja`. Las recompensas de piratas → `piratas`. La deuda pagada no cambia el apunte. `START_HOLD := {"celula_energia": 2}`.

- [ ] **Paso 1: Pruebas:** vender 5 de hierro apunta en `mineria`; comprar 4 de pan en Cuna y vender 6 en Yunque apunta 4 en `comercio` y 2 en `granja`; una partida nueva tiene `cells() == 2`; el día 9 solo quedan los días 3 a 9 en el libro.
- [ ] **Paso 2:** fallan. **Paso 3:** implementar; corregir las pruebas que daban por hecha una bodega vacía (cada una vacía la bodega en su preparación o ajusta la cuenta). **Paso 4:** `ALL PASSED`.

### Tarea 8: Hoja de equilibrado

**Archivos:**
- Crear: `scripts/tools/balance.gd` (`class_name Balance`), `docs/equilibrado.md`
- Prueba: `tests/unit/test_balance.gd`

**Interfaces:**
- Produce: `Balance.farm_per_day(db, crop_id) -> float` (18 parcelas regadas, venta a precio base, semillas descontadas, repartido por sus días); `Balance.best_farm_per_day(db)`; `Balance.mining_per_day(db, common_id, rare_id, rare_chance, hold := 20, trips := 4)`; `Balance.trade_per_day(db, galaxy, item_id, to_system, hold := 20, trips := 1)` (beneficio de la exclusiva menos el valor de las células del viaje de ida y vuelta); `Balance.report(db, galaxy) -> String`.

- [ ] **Paso 1: Prueba:** `test_no_activity_dominates`: entre la mejor granja, la mejor minería y la mejor ruta de exclusiva, el máximo es como mucho 2 veces el mínimo; y ningún cultivo da menos de la mitad que el mejor por parcela y día.
- [ ] **Paso 2:** ejecutar; probablemente falla. **Paso 3:** ajustar precios base (solo los de la tabla de este plan, y los multiplicadores si hace falta) hasta que pase, actualizar las pruebas que citen los valores cambiados y escribir `docs/equilibrado.md` con la tabla de `Balance.report` y las suposiciones. **Paso 4:** `ALL PASSED`.

**Fin del bloque A:** capturas de dos estaciones y del mapa con precios conocidos, y aviso al autor.

---

## Bloque B: granja y fábrica

### Tarea 9: Calidad, abono, restos y semillas recuperadas

**Archivos:**
- Crear: `scripts/core/stack.gd` (`class_name Stack`)
- Modificar: `scripts/core/farm.gd`, `scripts/core/content_db.gd`, `scripts/core/market.gd`, `scripts/autoload/game_state.gd`, `scripts/base/plot.gd`, `scripts/base/character.gd`, `scripts/controls.gd`, `scripts/ui/controls_help.gd`, `scripts/ui/transfer_ui.gd`, `scripts/station/station.gd`
- Pruebas: `tests/unit/test_stack.gd`, `tests/unit/test_farm.gd`, `tests/unit/test_actions.gd`

**Interfaces:**
- Produce:
  - `Stack.key(id: String, quality: int) -> String` (`quality` 0 → `id`), `Stack.id_of(key) -> String`, `Stack.quality_of(key) -> int`, `Stack.QUALITY_NAMES := ["", "buena", "excelente"]`, `Stack.QUALITY_FACTOR := [1.0, 1.25, 1.5]`.
  - `ContentDB.item(key)` acepta claves con calidad; `ContentDB.label(key)`.
  - Parcela: `fertilized: bool`. `Farm.fertilize(i: int, from: Inventory) -> bool` (parcela plantada y sin abono; gasta 1 `abono`).
  - `Farm.harvest_quality(i) -> int`: sin abono 0; con abono 1; con abono y regada todos los días 2.
  - `Farm.harvest(i, into, day := 0, rng: RandomNumberGenerator = null) -> String`: mete `harvest_amount(i)` unidades de `Stack.key(harvest_id, calidad)`; después, si caben, 1 `restos_cosecha` y, con probabilidad 10 % (40 % con abono), 1 semilla. Sin `rng` no hay semilla. Al rebrotar, la parcela pierde el abono.
  - `GameState.sell` multiplica por `Stack.QUALITY_FACTOR`.
  - Herramienta nueva en la base: «Abono» (acción `herramienta_4`, tecla 4), cuarta casilla de la barra.

- [ ] **Paso 1: Pruebas:**
```gdscript
func test_stack_keys():
	assert_eq(Stack.key("baya_escarcha", 0), "baya_escarcha"); assert_eq(Stack.key("baya_escarcha", 2), "baya_escarcha#2")
	assert_eq(Stack.id_of("baya_escarcha#2"), "baya_escarcha"); assert_eq(Stack.quality_of("hierro"), 0)
func test_fertilized_and_watered_is_excellent():
	# brote con abono regado 2 de 2 días → 3 × "brote_estelar#2"; con abono y sin regar → 2 × "brote_estelar#1"
func test_harvest_extras_only_if_they_fit():
	# bolsa con sitio justo para 3: entran los 3 brotes, no los restos; la cosecha no falla
func test_seed_recovery_rates():
	# 1000 cosechas con rng sembrado: sin abono entre 70 y 130 semillas; con abono entre 350 y 450
func test_quality_sells_for_more():
	# vender 1 "pan_estelar#2" en ojo_de_ambar = 128 (85 × 1,5)
```
En `test_actions.gd`: con la herramienta 4 y abono en la mochila, E sobre una parcela plantada la abona y el aviso de la parcela dice «con abono».
- [ ] **Paso 2:** fallan. **Paso 3:** implementar. Todas las pantallas que muestran inventarios usan `ContentDB.label`. **Paso 4:** `ALL PASSED`.

### Tarea 10: Frescura

**Archivos:**
- Modificar: `scripts/core/inventory.gd`, `scripts/core/farm.gd`, `scripts/autoload/game_state.gd`, `scripts/ui/transfer_ui.gd`, `scripts/station/station.gd`, `scripts/core/market.gd`
- Pruebas: `tests/unit/test_inventory.gd`, `tests/unit/test_game_state.gd`

**Interfaces:**
- Produce:
  - `Inventory.born: Dictionary` (clave → día medio de cosecha, `float`); `Inventory.add(id, qty, born_day := NAN) -> int` (con día: promedia ponderando por unidades; sin día y sin montón previo: no apunta nada); `Inventory.born_of(key) -> float` (`NAN` si no consta); `Inventory.move(key, qty, to: Inventory) -> int` (lleva el día consigo); `remove` borra el día al vaciar el montón; se guarda y se carga.
  - `Farm.harvest` apunta `day`.
  - `GameState.freshness(key: String, inv: Inventory) -> float`: 1 si el objeto no caduca o no consta el día; si no, `max(0.4, 1 − 0.1 × max(0, día_actual − born − fresh_days))`.
  - `GameState.sell` multiplica por la frescura; `transfer_ui` y la fábrica usan `move`.

- [ ] **Paso 1: Pruebas:**
```gdscript
func test_born_average_and_move():
	inv.add("baya_escarcha", 2, 1.0); inv.add("baya_escarcha", 2, 3.0); assert_eq(inv.born_of("baya_escarcha"), 2.0)
	inv.move("baya_escarcha", 3, other); assert_eq(other.born_of("baya_escarcha"), 2.0); assert_eq(inv.count("baya_escarcha"), 1)
	inv.remove("baya_escarcha", 1); assert_true(is_nan(inv.born_of("baya_escarcha")))
func test_freshness_curve():
	# baya (fresh_days 2) cosechada el día 1: día 3 → 1,0; día 4 → 0,9; día 9 → 0,4; día 20 → 0,4
	# trigo (no caduca) → 1,0 siempre; montón sin fecha (partida vieja) → 1,0
func test_stale_sells_for_less():
	# 1 baya de 5 días de más en ojo_de_ambar = 14 (28 × 0,5)
```
- [ ] **Paso 2:** fallan. **Paso 3:** implementar; la estación muestra «pasado: −30 %» junto al precio. **Paso 4:** `ALL PASSED`.

### Tarea 11: Fábrica: calidad y modos

**Archivos:**
- Modificar: `scripts/core/factory.gd`, `scripts/autoload/game_state.gd`, `scripts/ui/factory_ui.gd`
- Pruebas: `tests/unit/test_factory.gd`, `tests/unit/test_game_state.gd`

**Interfaces:**
- Produce:
  - `Factory.mode: String` (`"normal"`, `"rapido"`, `"cuidadoso"`), `Factory.quality: int`; `Factory.start(id, from, times := 1, mode := "normal", input_quality := 0) -> bool`; tiempo ×0,5 o ×2; `collect` entrega `Stack.key(output_id, clamp(input_quality + ajuste, 0, 2))`; se guarda y se carga.
  - `GameState.take_from_base(req) -> int`: consume por id base, primero la mejor calidad, de la mochila y luego del almacén; devuelve la calidad más baja usada entre los objetos de grupo distinto de `minerales` (−1 si no pudo; 0 si la receta solo lleva minerales).
  - `GameState.max_batches` y `start_factory(recipe_id, times := 1, mode := "normal")` cuentan todas las calidades.
  - La pantalla de fábrica ofrece los tres modos y muestra la calidad esperada.

- [ ] **Paso 1: Pruebas:** con 2 trigo excelente y 2 normal en el almacén, 1 tanda de pan usa los 2 excelentes y da `pan_estelar#2`; 2 tandas dan 2 de `pan_estelar` (la más baja usada es normal); modo cuidadoso con trigo normal da `pan_estelar#1` y tarda 120 min; modo rápido con trigo bueno da `pan_estelar` y tarda 30 min; la aleación en cuidadoso da `aleacion_titanio#1`; `take_from_base` es todo o nada.
- [ ] **Paso 2:** fallan. **Paso 3:** implementar. **Paso 4:** `ALL PASSED`.

### Tarea 12: Acciones en bloque y panel de «listo»

**Archivos:**
- Modificar: `scripts/core/farm.gd`, `scripts/base/base.gd`, `scripts/base/character.gd`, `scripts/space/space_hud.gd`, `scripts/controls.gd`, `scripts/ui/controls_help.gd`
- Pruebas: `tests/unit/test_farm.gd`, `tests/unit/test_actions.gd`

**Interfaces:**
- Produce:
  - `Farm.ready_count() -> int`.
  - `GameState.ready_text() -> String`: «Listo: 4 parcelas · fábrica», o `""`.
  - Acción `accion_en_bloque` (tecla F), en la base y a menos de 14 m de alguna parcela: si hay parcelas listas, las cosecha todas (las que quepan); si no, aplica la herramienta elegida a todas las parcelas donde tenga sentido (labrar las vacías, regar las plantadas sin regar, plantar en las labradas mientras queden semillas de la elegida, abonar mientras quede abono). Muestra un resumen («Cosechadas 6 parcelas», «Regadas 12»).
  - El HUD de la base y el del espacio muestran `ready_text()`.

- [ ] **Paso 1: Pruebas:** con 6 parcelas listas, F las cosecha todas y deja el resumen; con la bodega para solo 2 cosechas, cosecha 2 y avisa de que no caben más; con la regadera, F riega todas las plantadas; con semillas y 3 semillas para 6 labradas, planta 3; lejos del huerto, F no hace nada y avisa; `ready_text()` cuenta parcelas y fábrica; el menú H de la base incluye F y 4.
- [ ] **Paso 2:** fallan. **Paso 3:** implementar. **Paso 4:** `ALL PASSED`.

### Tarea 13: Comprobación final de la parte 2

**Archivos:**
- Modificar: `README.md`
- Prueba: `tests/unit/test_full_loop.gd`

- [ ] **Paso 1: Prueba de ruta completa:**
  1. Partida nueva: 2 células.
  2. Comprar semilla de trigo en Cuna Verde (salto incluido) y volver recargando en su estrella.
  3. Plantar, abonar y regar 3 días; cosechar trigo excelente.
  4. Hacer pan en modo normal: sale excelente.
  5. Llevarlo a Yunque con escasez de comida fijada: se cobra 85 × 1,4 × 1,6 × 1,5 por unidad, menos la presión.
  6. Dormir, cargar la partida y comprobar que el libro de cuentas apunta la venta en `granja` y que `known` recuerda Yunque.
- [ ] **Paso 2:** `ALL PASSED`.
- [ ] **Paso 3:** actualizar el README (qué trae la parte 2 y las teclas 4 y F) y hacer capturas de: una estación con estado y flechas, el mapa con precios conocidos, la fábrica con modos y la base con el panel de «listo». Enseñárselas al autor.
