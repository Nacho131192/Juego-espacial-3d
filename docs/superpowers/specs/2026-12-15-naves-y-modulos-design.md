# Naves, módulos y hangar: diseño

Fecha: 2026-12-15 · Estado: **borrador para aprobar**

Inspiración: Elite Dangerous (notas en [`research_notes/Elite modulos e interfaces/elite_modulos_e_interfaces.md`](../../../research_notes/Elite%20modulos%20e%20interfaces/elite_modulos_e_interfaces.md)). Se toman las ideas de huecos, tamaños, calidades, energía y equipamiento; no sus nombres, naves ni estética.

Marcas: **(autor)** = lo decidió el autor; **(Claude)** = propuesta de Claude que el autor puede cambiar.

## 1. Intención

Hoy la nave es una sola y fija: cuatro mejoras de compra única cambian un número para siempre (bodega, casco, láser minero y motor de salto). El autor quiere que **equipar la nave sea una decisión**, como en Elite: la nave tiene **huecos**, en los huecos se montan **módulos** y lo que cabe depende de **la nave que tengas**. El caza de ahora es pequeño y admite poco; para hacer cosas grandes hay que **comprar naves más grandes**, y todas se guardan en **tu base**, donde eliges con cuál sales. **(autor)**

Se decide antes de los encargos porque el módulo de pasaje de los encargos es el primer módulo que se monta y se desmonta.

## 2. Objetivos, no objetivos y antiobjetivos

**Objetivos**
- Naves con huecos de tamaño y tipo propios; módulos comunes a todas las naves. **(autor)**
- Equipar la nave en el **Taller** de las estaciones comparando en cifras «ahora → con esta pieza». **(autor, Claude)**
- Un presupuesto de **energía** sencillo que limite qué se puede montar. **(Claude, aprobado en la propuesta)**
- Un **escudo** como módulo y un **reparto de potencia** en vuelo con dos opciones (motores o escudo). **(Claude, aprobado en la propuesta)**
- Un **panel de nave** en vuelo para ver módulos, energía y carga. **(Claude, aprobado en la propuesta)**
- **Varias naves a la vez**, guardadas en la base; eliges cuál usas y las demás no aparecen en el juego. **(autor)**
- **Astillero** en algunas estaciones para comprar naves, con tres naves nuevas además del caza. **(autor, Claude)**
- Las partidas guardadas conservan lo comprado: las cuatro mejoras pasan a ser módulos montados. **(Claude)**

**No objetivos (por ahora)**
- Calor, averías de módulos y prioridades de energía. **(Claude, aprobado)**
- Ingeniería o mejora de módulos con materiales: la queja más repetida de Elite. **(Claude)**
- Contratar pilotos y capitanes y mandar naves a encargos. **(autor: más adelante)**
- Naves grandes (caza pesado, carguero grande): más adelante, con el mismo sistema.
- Recolector de combustible y escáner: no hay todavía una mecánica a la que sirvan.

**Antiobjetivos (sería un fracaso aunque funcione)**
- Que equipar obligue a salir del juego a calcular, como pasa en Elite: la pantalla tiene que comparar en números. **(Claude)**
- Que una partida guardada pierda lo que el jugador compró.
- Que el caza inicial quede inútil: debe seguir sirviendo para empezar, minar un poco y comerciar poco.
- Gestión agobiante en vuelo: solo una tecla de potencia y un panel que se mira cuando se quiere.

## 3. Restricciones

- Godot 4.8, GDScript con tipos explícitos, pruebas propias que terminan en `ALL PASSED`.
- Todo el contenido en fichas de datos (`.tres`): añadir un módulo o una nave es rellenar una ficha y, para una nave, hacer su modelo.
- Modelos de las naves nuevas **hechos por código** con `MeshKit`, como la base y el caza (guía de estilo, estilo A). **(Claude)**
- Pantallas nuevas en **estilo C** con `UiStyle`, y su maqueta en el lienzo «Interfaces de Nave 3D» **antes** de construirlas, para que el autor las vea. **(Claude)**
- Toda tecla nueva va a la ayuda (H) y al README.
- Las cifras de este documento son **provisionales**: se ajustan en una tarea de equilibrado y viven en las fichas.

## 4. Enfoques considerados

| Enfoque | Qué es | Pros y contras |
|---|---|---|
| **A. Un diseño, dos partes (elegido por el autor)** | Este documento cubre módulos y naves; se construye en dos planes: parte 1 (módulos y equipamiento en el caza) y parte 2 (astillero, hangar y naves nuevas). | Los huecos se piensan para varias naves desde el principio y cada parte se puede probar sola. |
| B. Dos diseños separados | Primero módulos; las naves se diseñan después. | Empieza antes, pero con riesgo de rehacer los huecos al llegar a las naves. |
| C. Todo en un bloque | Un solo plan con todo. | Entrega enorme, difícil de probar por partes. |

Orden de trabajo: **parte 1 → encargos (entrega 1) → parte 2**. Los encargos van tras la parte 1 porque el módulo de pasaje depende de ella. **(autor)**

## 5. Huecos y módulos

### 5.1 Tipos de hueco **(Claude)**
- **Herramientas** (armas y láseres): tamaño 1 a 3. Pueden quedar vacías.
  - La barra de acciones en vuelo tiene **una casilla por tipo de herramienta montada** (láser de combate, láser minero) más «Dormir», que siempre está. Si no hay ningún láser de un tipo, su casilla no sale. **(Claude)**
  - Al disparar con una casilla elegida, **disparan a la vez todos los láseres de ese tipo**. La potencia de minería es la **suma** de los láseres mineros montados: la minera, con dos, mina más rápido. **(Claude)**
- **Básicos**: uno de cada en todas las naves, con el tamaño que fije la nave: **planta de energía**, **motores** y **motor de salto**. No se pueden dejar vacíos; solo se cambian por otro del mismo tipo.
- **Internos**: tamaño 1 a 3. Bodega, escudo, blindaje, módulo de pasaje.

Un módulo interno o de herramienta **cabe si su tamaño es igual o menor que el del hueco**. **(autor)**
Los **básicos** solo admiten módulos **de su mismo tamaño**: así un módulo pequeño nunca gana a uno grande gastando menos, y las naves con básicos grandes tienen de verdad más energía y alcance. **(Claude)**

### 5.2 Calidades **(Claude)**
Los básicos y el escudo tienen calidad **C, B o A** (de peor a mejor). La A rinde más, cuesta más y, en el escudo, gasta más energía. El resto (bodega, blindaje, pasaje, láseres) no tiene calidad.

### 5.3 Energía **(Claude)**
- La **planta de energía** da un total; cada módulo **gasta** una parte (bodega y blindaje no gastan).
- No se puede **montar** un módulo si el gasto total pasaría del total de la planta. La pantalla lo dice: «Falta energía: 12,5 de 12».
- Cambiar la planta por una peor solo se puede si el gasto actual cabe en ella.
- Sin prioridades ni apagados en vuelo.

### 5.4 Lista de módulos de la parte 1 (cifras provisionales) **(Claude)**

| Módulo | Hueco | Tamaños | Efecto | Gasto | Precio orientativo |
|---|---|---|---|---|---|
| Planta de energía | básico | 1–3 | Total de energía: C 8/12/16 · B 10/15/20 · A 12/18/24 (por tamaño 1/2/3) | — | 300–6.000 |
| Motores | básico | 1–3 | Velocidad y giro de la nave × C 1,00 · B 1,08 · A 1,15 | 2 por tamaño | 300–6.000 |
| Motor de salto | básico | 1–3 | Alcance base: tamaño 1: C 8 · B 9 · A 10 · tamaño 2: C 10 · B 12 · A 14 · tamaño 3: C 12 · B 14 · A 16 años luz | 2 por tamaño | 400–8.000 |
| Bodega | interno | 1–3 | 5 / 10 / 20 huecos de carga | 0 | 300 / 700 / 1.500 |
| Escudo | interno | 1–3 | Puntos de escudo 30 / 60 / 100 × (C 1,0 · B 1,2 · A 1,4) | tamaño × (C 1 · B 1,5 · A 2) | 600–6.000 |
| Blindaje | interno | 1–3 | +50 / +100 / +150 de casco máximo | 0 | 1.800 / 3.600 / 5.400 |
| Módulo de pasaje | interno | 2 | 4 plazas de pasajero | 1 | 900 |
| Láser de combate | herramienta | 1 | El de ahora | 1 | 500 |
| Láser minero | herramienta | 1 | El de ahora (potencia 1) | 1 | 400 |
| Láser minero Mk2 | herramienta | 1 | Potencia de minería 2 (el doble de rápido) | 1,5 | 1.200 |

- El **motor de salto A de tamaño 2** sigue pidiendo los materiales de la mejora actual (2 aleaciones de titanio, 2 circuitos y 1 ámbar estelar) y solo se vende en estaciones industriales, como ahora. **(Claude)**
- La **carga sigue restando alcance** como hoy (`LOAD_PENALTY`, según lo llena que vaya la bodega). Los módulos no pesan. Es lo que hace Elite con la bodega vacía y ya lo tenemos. **(Claude)**
- El **casco** es de la nave (cada nave tiene su casco base) más el blindaje.

### 5.5 Escudo y reparto de potencia **(Claude, aprobado en la propuesta)**
- El escudo **absorbe el daño antes que el casco**. Si baja a 0 se apaga y vuelve a cargarse tras **6 s sin recibir daño**, a un ritmo de **10 % por segundo** de su máximo.
- **Reparto de potencia** con una tecla (propuesta: **V**), tres posiciones que se recorren en ciclo:
  - **Equilibrado** (por defecto).
  - **Motores**: +10 % de velocidad y turbo; el escudo se recarga a la mitad de ritmo.
  - **Escudo**: el escudo se recarga al doble de ritmo y aguanta un 20 % más de daño; −10 % de velocidad.
- En la placa de estado del espacio: barra de **escudo** encima de la del casco y un indicador de la posición de potencia.
- Sin módulo de escudo, la nave funciona como hoy (todo el daño al casco).

### 5.6 Qué pasa con lo que hay hoy (migración) **(Claude)**
- El caza de serie sale con: planta 2C, motores 2C, motor de salto 2C, **bodega de tamaño 3** (20 huecos, como hoy), láser de combate y láser minero. Le quedan libres un hueco de tamaño 3 y otro de tamaño 2: con el caza se puede llevar pasaje (módulo de tamaño 2) o escudo sin renunciar a la bodega de serie. **(Claude)**
- Al cargar una partida antigua, cada mejora comprada se cambia por su módulo montado:
  - Bodega ampliada → **segunda bodega de tamaño 3** (20 + 20 = 40, como hoy).
  - Casco reforzado → **blindaje de tamaño 1** (100 + 50 = 150, como hoy), en el hueco de tamaño 2.
  - Láser minero Mk2 → sustituye al láser minero.
  - Motor de salto mejorado → **motor de salto 2A** (14 años luz, como hoy).
- Las cuatro mejoras desaparecen como fichas; el Taller deja de venderlas como mejoras y vende los módulos.

## 6. Naves

### 6.1 La ficha de nave **(Claude)**
Cada nave es una ficha con: nombre, descripción, precio, casco base, velocidad y giro (multiplicadores sobre los de hoy), tamaño de cada hueco básico, lista de huecos de herramienta y lista de huecos internos (con su tamaño), equipo de serie y su modelo 3D (una función en `scripts/visual/models/`).

### 6.2 Las cuatro naves (cifras provisionales) **(autor la idea, Claude las cifras)**

| Nave | Para qué | Básicos | Herramientas | Internos | Casco | Velocidad / giro | Precio |
|---|---|---|---|---|---|---|---|
| **Caza** (la de ahora) | Empezar; un poco de todo | tamaño 2 | 1, 1 | 3, 3, 2 | 100 | 1,0 / 1,0 | — (la heredas) |
| **Carguero** | Comercio y encargos de carga | tamaño 3 | 1 | 3, 3, 3, 2, 2 | 180 | 0,75 / 0,7 | 9.000 |
| **Minera** | Minar en serio | tamaño 2 | 2, 1 | 3, 3, 2, 1 | 220 | 0,85 / 0,85 | 7.500 |
| **Exploradora** | Saltos largos y pasajeros | tamaño 3 | 1 | 3, 2, 2, 1 | 90 | 1,1 / 1,1 | 8.500 |

- Las herramientas de tamaño 2 admiten láseres de tamaño 2 en el futuro; en la parte 2 basta con que quepan los de tamaño 1. **(Claude)**
- Cada nave nueva sale con un equipo de serie sencillo (calidad C y algo de bodega) que se puede cambiar.
- Aspecto: siluetas muy distintas entre sí y de la del caza (guía de estilo: «silueta primero»). El carguero, ancho y con módulos de carga a la vista; la minera, robusta y con brazos o pinzas delante; la exploradora, alargada y con antenas. Antes de construir cada modelo se le enseñan al autor dos o tres propuestas. **(Claude)**

### 6.3 Astillero **(Claude)**
- Pestaña **Astillero** en las estaciones **industriales** y en el **Mercado de la Encrucijada** (ninguna otra por ahora).
- Lista de naves con su ficha, sus huecos dibujados y la comparación con tu nave actual.
- **Comprar**: pagas la nave y **sales de la estación con la nueva**. La que llevabas **se envía sola a tu base**, con sus módulos y su carga, sin coste.
- **Vender** una nave guardada: desde el hangar de la base, por el **80 %** de su precio más el 80 % de sus módulos (la carga pasa antes al almacén o se pierde con aviso). No se puede vender la nave que estás usando ni quedarte sin naves.

### 6.4 Hangar de la base **(autor la idea, Claude el detalle)**
- Todas tus naves se guardan en la base. **Solo una está en uso**; las demás no aparecen en ningún sitio del juego. **(autor)**
- En la pista de la base hay un **terminal de hangar** (tecla E): lista de tus naves con su equipo y su carga; **elegir otra** cambia la nave posada en la pista. **(autor: elegir cuál usas)**
- Solo se cambia de nave **en la base**. **(Claude)**
- Cada nave conserva **su carga y sus células** al guardarse. **(Claude)**
- El hangar también deja **cambiar módulos** con los que tienes guardados (no comprar): tu base es tu taller. **(Claude)**

### 6.5 Muerte de la nave **(Claude)**
Igual que hoy: pierdes la carga, pagas la reparación (300 créditos) y apareces en la base **con la misma nave y sus módulos**. Sin coste de recompra.

## 7. Módulos guardados **(Claude)**
- Al desmontar un módulo va a **tus módulos guardados**, sin límite y gratis. Se pueden montar desde cualquier **Taller** y desde el **hangar** de la base.
- Vender un módulo devuelve el **80 %** de su precio (en Taller o hangar).

## 8. Interfaz

Todas las pantallas en estilo C y con maqueta previa en el lienzo «Interfaces de Nave 3D» (https://claude.ai/artifact/9sCYi96WGDNbvujDs9DG1f). **El autor aprueba las maquetas antes de construir las pantallas**, y aprueba una de las propuestas de modelo de cada nave antes de hacer el modelo definitivo: el plan se ordena alrededor de esas paradas. **(Claude)**

### 8.1 Equipamiento (pestaña Taller de la estación y hangar de la base)
- Izquierda: la nave **dibujada como lista de huecos** agrupados (Herramientas, Básicos, Internos), cada uno con su tamaño, el módulo montado o «vacío».
- Al elegir un hueco: a la derecha, los módulos que caben (a la venta en esta estación y los guardados), cada uno con precio y la **comparación en cifras** de lo que cambia: «Bodega 20 → 30», «Energía 9 / 12 → 10,5 / 12», «Alcance 9,8 → 11,2 al», «Escudo — → 72». Verde si mejora, rojo claro si empeora.
- Botones: **Comprar y montar**, **Montar** (si está guardado), **Desmontar** (va a guardados), **Vender**. Todo botón desactivado dice por qué («Falta energía: 12,5 de 12», «No cabe: hueco de tamaño 1», «No puedes desmontar el módulo de pasaje con pasajeros a bordo», «La bodega llevaría más carga de la que cabe»).
- Barra de **energía** siempre visible (gasto / total).
- Se mantienen las placas actuales de **Reparar casco** y **Tu nave** (con escudo y energía añadidos).

### 8.2 Astillero (estación) y Hangar (base)
- Tarjetas de nave con nombre, para qué sirve, casco, velocidad, alcance, huecos dibujados por tamaño y precio. En el hangar, además, su carga y «En uso» o «Usar esta».

### 8.3 Panel de nave en vuelo
- Tecla propuesta: **I**. No pausa el juego, como el panel del sistema (N).
- Lista de módulos montados con su gasto, barra de energía, escudo, casco, alcance actual con la carga y la carga de la bodega.

### 8.4 HUD del espacio
- Barra de **escudo** (azul claro) encima de la de casco cuando hay escudo.
- Indicador de reparto de potencia («Motores · Equilibrado · Escudo», el activo en naranja) y su chip de tecla.
- La barra de acciones se forma con las herramientas montadas más «Dormir».

## 9. Cambios en el diseño de encargos **(Claude)**
- El **módulo de pasaje** pasa a ser un módulo interno de tamaño 2 que ocupa un hueco (ya **no resta 6 huecos de bodega**). Sigue sin poder desmontarse con pasajeros a bordo.
- El requisito «ser una nave de pasaje» lo cumple cualquier nave con módulo de pasaje; la exploradora es la más cómoda para ello.
- El plan de encargos (entrega 1) se reescribe en su tarea 2 para usar este sistema en vez de `MODULE_SPACE`.

## 10. Reparto en dos partes

1. **Parte 1: módulos y equipamiento (con el caza).** Fichas de módulos y la del caza; nave equipada en `GameState` (huecos, montar, desmontar, energía, guardados) y su guardado con migración; efectos (bodega, casco, alcance, velocidad, minería); escudo y reparto de potencia; pantalla de equipamiento en el Taller; panel de nave (I); HUD; ayuda y README; equilibrado.
2. **Parte 2: naves, astillero y hangar.** Varias naves en la partida; fichas y modelos del carguero, la minera y la exploradora; astillero; terminal y pantalla de hangar en la base; cambiar la nave posada; vender naves; equilibrado.

## 11. Lo que queda a criterio del constructor
- Estructura interna del código (dónde vive la nave equipada, nombres de clases), siempre con fichas `.tres`.
- Qué módulos vende cada tipo de estación (todas venden tamaños 1 y 2 en calidad C y B; las industriales, todo).
- Teclas definitivas si V o I chocan con algo.
- Detalles de animación y sonido.

## 12. Puntos abiertos
- Cifras: todas provisionales hasta el equilibrado.
- Si más adelante se añaden calor, averías o prioridades de energía.
- Naves grandes y tripulación (pilotos y capitanes): etapas posteriores. **(autor)**
