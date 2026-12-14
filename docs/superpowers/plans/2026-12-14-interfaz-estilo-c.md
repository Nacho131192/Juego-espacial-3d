# Interfaz en estilo C («placas de taller»): plan de construcción

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Todas las pantallas actuales del juego con el aspecto aprobado en el lienzo «Interfaces de Nave 3D», antes de construir los encargos.

**Architecture:** Un tema común hecho por código (`UiStyle`: colores, placas biseladas, botones, rótulos, franja de peligro, iconos y fuentes) que se aplica a toda la ventana del juego. Cada pantalla se rehace sobre ese tema sin cambiar su comportamiento ni sus textos de reglas. El plan de encargos (`2026-12-14-etapa-2-parte-3-encargos-entrega-1.md`) se ejecuta después y usa `UiStyle` en sus pantallas.

**Tech Stack:** Godot 4.8, GDScript, ejecutor de pruebas propio.

**Spec:** [guía de estilo, apartado «Interfaz»](../specs/2026-12-14-guia-de-estilo.md) y las maquetas del [lienzo](https://claude.ai/artifact/9sCYi96WGDNbvujDs9DG1f) (pantallas 01–13). Las maquetas mandan en la disposición; las cifras que salen en ellas son de ejemplo.

## Global Constraints

- Pruebas: `godot --headless --path . -s res://tests/test_runner.gd` termina en `ALL PASSED` al final de cada tarea. Las pruebas que ya existen siguen pasando; si una busca un texto que la pantalla nueva escribe distinto, se adapta la prueba sin perder lo que comprueba.
- GDScript con tipos explícitos.
- No cambia ninguna regla del juego ni ningún número: solo el aspecto y la disposición.
- Colores exactos de la guía: placa `#1A2130`, fila `#202839`, fila destacada `#263149`, chip `#232C3E`, fondo hundido `#11161F`, naranja `#F26B1F`, azul `#59B3FF`, melocotón `#FFC59E`, verde `#7CE0A3`, rojo claro `#FF9C8A`, texto `#E9ECF2`, texto secundario `#B9C3D6`, rótulo `#9AA6BD`.
- Fuentes Space Grotesk e Inter (OFL), descargadas de `raw.githubusercontent.com/google/fonts/main/ofl/…` con su `OFL.txt` al lado.
- Al acabar cada tarea, una captura de la pantalla tocada con los guiones de `pruebas_estilo/` (o uno nuevo) comparada a ojo con su maqueta.
- Cada tarea acaba con un commit en la rama de trabajo con el pie de autoría de la sesión.

## Review Focus

1. **Pantallas pequeñas (1280 × 720):** ninguna ventana se sale; `modal_panel` ya limita al 92 % × 85 % y las nuevas placas fijas no se tapan entre sí (prueba en la tarea 3).
2. **Textos largos** (nombres de estación, objetos con calidad «(excelente)», motivos de botón desactivado): hacen salto de línea, no se cortan (prueba en la tarea 4).
3. **Ventanas abiertas a la vez que una notificación:** el aviso sigue visible por encima (tarea 5).
4. **Cambiar la calidad gráfica desde el menú** no deja el tema a medias (tarea 9).
5. **Partidas guardadas antiguas** cargan y se ven con el estilo nuevo sin errores (lo cubren las pruebas existentes de guardado).

---

### Task 1: Tema común, fuentes e iconos

**Files:**
- Create: `scripts/ui/ui_style.gd`, `ui/fonts/SpaceGrotesk.ttf`, `ui/fonts/Inter.ttf`, `ui/fonts/OFL-SpaceGrotesk.txt`, `ui/fonts/OFL-Inter.txt`, `ui/icons/*.svg`
- Modify: `project.godot` (autoload `UiStyle` el primero, tras `Controls`)
- Test: `tests/unit/test_ui_style.gd`

**Interfaces:**
- Produces `class_name UiStyle extends Node` (autoload) con constantes de color (`PLATE`, `ROW`, `ROW_HI`, `CHIP`, `SUNK`, `ORANGE`, `BLUE`, `PEACH`, `GREEN`, `RED`, `TEXT`, `TEXT_2`, `LABEL`) y funciones estáticas:
  - `plate(color := PLATE, bevel := 10) -> StyleBoxFlat` (esquinas biseladas: `corner_radius_* = bevel` con `corner_detail = 1`)
  - `label(text: String, size := 16, color := TEXT, heading := false) -> Label` (heading = Space Grotesk negrita)
  - `eyebrow(text: String) -> Label` (13 px, negrita, mayúsculas, `LABEL`, separación de letras)
  - `button(text: String, kind := "primary") -> Button` (`"primary"` azul, `"secondary"` `#2E3A52`, `"accent"` naranja, `"danger"` `#6B2A22`; desactivado `#2E3748` con texto `#6F7B92`)
  - `hazard_stripe(height := 8) -> Control` (dibuja la franja a 135° en `_draw`)
  - `key_chip(text: String) -> PanelContainer`
  - `icon(name: String) -> Texture2D` (carga `res://ui/icons/<name>.svg`)
  - `bar(fraction: float, color := BLUE, height := 8) -> Control`
- Al arrancar, el autoload crea un `Theme` (fuente por defecto Inter 16, estilos de `Button`, `PanelContainer`, `TabContainer`, `LineEdit`, `OptionButton`, `ProgressBar`, `ScrollContainer`) y lo pone en `get_tree().root.theme`.
- Iconos (trazo 2,2 px, 32 × 32, color blanco para teñir con `modulate`): `azada`, `regadera`, `semilla`, `abono`, `laser`, `laser_minero`, `dormir`, `caja`, `pasajeros`, `pedido`, `explorar`, `mineral`, `estrella`, `planeta`, `estacion`, `cinturon`, `piratas`, `escudo`, `motor`, `bodega`, `listo`, `luna`, `diamante`. Los trazos salen de las maquetas del lienzo.

- [ ] **Step 1: Write the failing tests:** `test_theme_is_applied` (el `Theme` de la raíz existe y su fuente por defecto es Inter); `test_plate_is_beveled` (`plate().corner_detail == 1` y `corner_radius_top_left == 10`); `test_icons_load` (todos los nombres de la lista dan una textura no nula); `test_disabled_button_style` (el estilo `disabled` de `button("x")` tiene `bg_color == Color("#2E3748")`).
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** Descargar las dos fuentes variables y sus licencias con `curl` desde el repositorio de Google Fonts; usar `FontVariation` para el peso (Space Grotesk 700, Inter 500/600/700). Escribir los SVG a mano.
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Interfaz: tema común en estilo C, fuentes e iconos».

### Task 2: Ventanas (modal_panel) y las que lo usan

**Files:**
- Modify: `scripts/ui/modal_panel.gd`, `scripts/ui/transfer_ui.gd`, `scripts/ui/factory_ui.gd`, `scripts/ui/dialog_ui.gd`
- Test: los existentes de esas ventanas, más `tests/unit/test_ui_style.gd`

**Interfaces:**
- `modal_panel.gd` gana: placa biselada con `hazard_stripe()` arriba, `eyebrow_label: Label` encima de `title_label`, y `footer: HBoxContainer` (texto a la izquierda, chips de teclas a la derecha) con `func set_footer(text: String, keys: Array) -> void` (`keys` = pares `[tecla, texto]`). Fondo oscurecido al 62 %.

- [ ] **Step 1: Write the failing test** `test_modal_has_stripe_and_footer`: una ventana nueva tiene un hijo que es la franja y `set_footer("x", [["Esc", "cerrar"]])` crea un chip con «Esc».
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** el marco común y rehacer: **Pasar objetos** (maqueta 09: dos columnas con barra de capacidad y filas con botón «Pasar →»); **Fábrica** (maqueta 10: recetas con tiempo y botones, placa «En marcha» con barra de progreso, modos como tres botones que se seleccionan); **Carta** (maqueta 11: hoja de papel `#F4ECDC` con texto `#3B2A1C`, girada −0,6°, botón «Continuar»).
- [ ] **Step 4: Run** → `ALL PASSED`; capturas de las tres ventanas.
- [ ] **Step 5: Commit** «Interfaz: ventanas en estilo C (pasar objetos, fábrica, carta)».

### Task 3: Pantalla de la base

**Files:**
- Modify: `scenes/base/base.tscn` (nodos del `HUD`), `scripts/base/base.gd`, `scripts/ui/action_bar.gd`
- Test: `tests/unit/test_base_scene.gd`

**Interfaces:**
- `ActionBar.show_slots(labels: Array, selected: int)` acepta además `func set_icons(icons: Array[String], counts: Array[int]) -> void`; cada casilla: número arriba a la izquierda, cantidad arriba a la derecha (si > 0), icono y nombre; la elegida con borde naranja.
- `base.gd` monta: placa de estado (día y hora con barra del día, nombre, créditos en melocotón, mochila), placa «Listo» con icono verde cuando `ready_text()` no está vacío, chip de acción centrado («E» naranja + texto del objeto apuntado), aviso centrado arriba y chips de teclas abajo a la izquierda (F, TAB, H). La placa de encargos activos la añade el plan de encargos.

- [ ] **Step 1: Write the failing tests:** la barra muestra los iconos `azada`, `regadera`, `semilla`, `abono`; con una parcela lista aparece la placa «Listo: 1 parcela»; a 1280 × 720 la placa de estado y la barra no se solapan (comparar sus `get_global_rect()`).
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** según la maqueta 02.
- [ ] **Step 4: Run** → `ALL PASSED`; captura a pie en el huerto.
- [ ] **Step 5: Commit** «Interfaz: pantalla de la base».

### Task 4: Pantalla del espacio

**Files:**
- Modify: `scenes/space/space_hud.tscn`, `scripts/space/space_hud.gd`, `scripts/hud_overlay.gd`
- Test: `tests/unit/test_space_scene.gd`

- [ ] **Step 1: Write the failing tests:** la placa de estado tiene barras de casco y bodega; el texto de supercrucero sale en su propia placa con «SUPERCRUCERO»; un nombre de estación de 40 caracteres en un marcador no se corta (`autowrap` o ancho mínimo suficiente).
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** según la maqueta 03: placa de estado (sistema, día, barras de casco y bodega, créditos, células, plazas de pasaje si hay módulo), marcadores de destino con chip opaco (nombre · distancia) y rombo azul, retícula fina, placa de supercrucero, barra de acciones con iconos (`laser`, `laser_minero`, `luna`), chips N, M, J.
- [ ] **Step 4: Run** → `ALL PASSED`; captura en Velo Violeta.
- [ ] **Step 5: Commit** «Interfaz: pantalla del espacio».

### Task 5: Estación (Vender, Comprar, Taller)

**Files:**
- Modify: `scenes/station/station.tscn`, `scripts/station/station.gd`
- Test: `tests/unit/test_station.gd`

- [ ] **Step 1: Write the failing tests:** la cabecera tiene cuatro chips (créditos, bodega, células, día); el estado del mercado sale en una placa con borde naranja; el libro de cuentas es una tabla de 3 columnas (Actividad, Hoy, Ayer); la deuda, si la hay, sale en su placa.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** según las maquetas 04–06: placa con franja, rótulo del sistema y tipo de estación, nombre grande, chips; pestañas como segmentos (la activa en naranja); filas con nombre, subtítulo (calidad, frescura, exclusiva), cantidad, precio en melocotón con flecha de tendencia en verde o rojo y botones; columna derecha con libro de cuentas y deuda (Vender), rumores y bodega dibujada por huecos (Comprar), reparación y «Tu nave» (Taller); aviso abajo a la izquierda y «Desatracar · Esc».
- [ ] **Step 4: Run** → `ALL PASSED`; capturas de las tres pestañas.
- [ ] **Step 5: Commit** «Interfaz: estación».

### Task 6: Mapa galáctico y panel del sistema

**Files:**
- Modify: `scripts/ui/galaxy_map.gd`, `scripts/ui/system_panel.gd`
- Test: `tests/unit/test_galaxy_map.gd`, `tests/unit/test_system_scene.gd`

- [ ] **Step 1: Write the failing tests:** el mapa dibuja con fondo `#0B0F1A` y rejilla (se comprueba que `_draw_map` no da error y que el título incluye «Mapa galáctico»); el aviso rojo va en una placa propia; el panel del sistema pone un icono por tipo de destino (`estacion`, `planeta`, `cinturon`, `estrella`).
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** según las maquetas 07 y 08: chips de alcance y células en la cabecera; alcance como elipse discontinua azul; ruta al seleccionado en naranja; sistemas sin visitar más apagados y con «sin visitar»; etiquetas a la izquierda cuando no caben; columna derecha en placas (ficha, coste, aviso, botones). Panel del sistema: filas con icono, nombre, descripción, distancia y «Fijar destino» (el fijado en naranja), y placa de resumen.
- [ ] **Step 4: Run** → `ALL PASSED`; capturas.
- [ ] **Step 5: Commit** «Interfaz: mapa galáctico y panel del sistema».

### Task 7: Ayuda de controles

**Files:**
- Modify: `scripts/ui/controls_help.gd`
- Test: `tests/unit/test_controls_help.gd`

- [ ] **Step 1: Write the failing test:** las entradas de `space` se agrupan en «VUELO», «ARMAS Y ACCIONES», «NAVEGACIÓN» y «AYUDA»; cada tecla es un chip.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** según la maqueta 12: añadir a cada entrada de `ENTRIES` su grupo, dos columnas de placas, pestañas de contexto (solo informativas: muestran el contexto actual resaltado).
- [ ] **Step 4: Run** → `ALL PASSED`.
- [ ] **Step 5: Commit** «Interfaz: ayuda de controles».

### Task 8: Mensajes a pantalla completa y resumen de la noche

**Files:**
- Modify: `scripts/autoload/scene_manager.gd`, `scripts/autoload/game_state.gd`, `scripts/base/base.gd`
- Test: `tests/unit/test_game_state.gd`

**Interfaces:**
- `GameState.night_report: Array[String]`: se vacía al empezar `sleep()` y recoge «Partida guardada», el producto que terminó la fábrica durante la noche y los avisos que se emitan al despertar (el plan de encargos añade los suyos con la señal `contract_news`).
- `SceneManager.flash_message(text, seconds, details: Array[String] = [])`: título grande, franja naranja, subtítulo y, si hay `details`, una placa «MIENTRAS DORMÍAS» con una línea por detalle.

- [ ] **Step 1: Write the failing test:** tras `sleep()` con la fábrica terminando de noche, `night_report` contiene «Partida guardada» y el nombre del producto.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** según la maqueta 13: pantalla de dormir con icono de luna, «Buenas noches, <nombre>…», franja y «Día N»; túnel de salto con rótulo «SALTO EN CURSO», «Hacia <sistema>» y placa con barra y células gastadas.
- [ ] **Step 4: Run** → `ALL PASSED`; captura de las dos.
- [ ] **Step 5: Commit** «Interfaz: mensajes a pantalla completa y resumen de la noche».

### Task 9: Menú principal

**Files:**
- Create: `ui/fondo_menu.jpg` (captura aérea de la base en calidad alta, generada con `pruebas_estilo/captura_base_hd.gd`)
- Modify: `scenes/menu/main_menu.tscn`, `scripts/menu/main_menu.gd`
- Test: un `tests/unit/test_main_menu.gd` nuevo

- [ ] **Step 1: Write the failing tests:** el menú tiene fondo con imagen y degradado; «Continuar» incluye el sistema guardado («en Encrucijada»); la calidad es un selector de tres botones y al pulsar «Media» `MeshKit.quality() == 1`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** según la maqueta 01: columna izquierda con franja, «NAVE 3D», subtítulo, campo del piloto, botones (Nueva partida en azul, Continuar y Salir en placa), placa de calidad gráfica con sus tres botones y el texto «Alta para tarjeta dedicada; media o baja para integrada».
- [ ] **Step 4: Run** → `ALL PASSED`; captura.
- [ ] **Step 5: Commit** «Interfaz: menú principal».
