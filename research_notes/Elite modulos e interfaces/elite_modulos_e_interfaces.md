# Elite Dangerous: naves, módulos e interfaces (investigación de diseño)

Nota de investigación, diciembre de 2026. Pensada para un juego pequeño de un jugador (base agrícola + comercio y minería espaciales en Godot). Se centra en mecánicas y experiencia de uso, no en la historia del juego. No repite lo ya dicho en `research_notes/Albion Elite y Star Citizen/elite_navegacion_naves.md` (sección 5).

## Cómo leer esta nota

- Las fuentes de la wiki de Fandom, los foros de Frontier (casi todos), Reddit y la guía oficial en PDF dieron error (HTTP 402/403) o eran demasiado grandes. Por eso casi todo lo cualitativo viene de extractos de búsqueda, hilos de Steam, guías de comunidad y la guía de Gamepressure (2014-2016).
- Los **números de módulos** (masa, consumo, integridad, capacidad, coste) vienen de los datos del planificador comunitario Coriolis, que mantienen los jugadores a partir de los archivos del juego: <https://github.com/EDCD/coriolis-data/tree/master/modules>. Es una fuente de buena calidad, pero no es oficial y no trae las unidades. Si algo se marca "(Coriolis)" sale de ahí. No siempre dice qué versión del juego refleja.
- Marcas: **[NO VERIFICADO]** = una sola fuente anecdótica o ninguna fuente alcanzada. **[CONFLICTO]** = fuentes que se contradicen. **[Inferencia]** = deducción mía.
- No encontré hilos de Reddit accesibles; las opiniones de comunidad vienen de foros de Frontier (vistos solo por extractos), Steam y Metacritic.

---

## 1. Tipos de ranura y qué va en cada una

### Resumen
Cada nave tiene cuatro familias de ranuras. Cada ranura tiene un **tamaño (class, 1 a 8)** y un módulo solo cabe si su tamaño es igual o menor al de la ranura. La **calidad (rating, A a E)** es la letra del módulo: A rinde más y consume más, E rinde menos y consume menos y suele ser mucho más barato.

| Familia | Tamaños | Qué lleva | Se puede replegar |
|---|---|---|---|
| Puntos de armas (hardpoints) | 1 a 4 (pequeño, mediano, grande, enorme) y los grandes tipo torpedo | Armas, escáneres de gran tamaño, módulos mineros | Sí, se repliegan y despliegan |
| Utilidad (utility mounts) | Siempre pequeño | Chaff, disipadores de calor, defensa puntual, escáneres, potenciadores de escudo | No, siempre están fuera |
| Internos esenciales (core internals) | Fijos por nave | Propulsores, motor de salto (FSD), planta de energía, distribuidor de energía, soporte vital, sensores, tanque de combustible principal | No se pueden quitar |
| Internos opcionales (optional internals) | 1 a 8 | Todo lo demás: bodega, escudos, pasajeros, recolector de combustible, etc. | n/a |

Fuentes: guía de equipamiento ([Medium](https://rodneyorpheus.medium.com/how-to-outfit-your-ship-in-elite-dangerous-6ac863f991b7), [guía de Steam](https://steamcommunity.com/sharedfiles/filedetails/?id=740383249)); el hecho de que las utilidades no se repliegan viene de un resumen de búsqueda de hilos de Frontier (ver sección 2).

### 1.1 Módulos esenciales (core), con datos de Coriolis

Todos los datos de esta subsección son de Coriolis. La masa está en toneladas; el consumo en megavatios (MW); la integridad es un número sin unidad.

**Planta de energía (power plant).** Genera la electricidad que se reparte entre los demás módulos. Es la fuente del presupuesto de energía de la sección 2.

| Tamaño | Calidad | Energía (MW) | Masa (t) | Integridad | Eficiencia térmica* |
|---|---|---|---|---|---|
| 2 | E | 6,4 | 2,5 | 46 | 1,00 |
| 2 | A | 9,6 | 1,3 | 56 | 0,40 |
| 4 | E | 10,4 | 10 | 72 | 1,00 |
| 4 | A | 15,6 | 5 | 88 | 0,40 |
| 6 | E | 16,8 | 40 | 102 | 1,00 |
| 6 | A | 25,2 | 20 | 124 | 0,40 |
| 8 | E | 24 | 160 | 135 | 1,00 |
| 8 | A | 36 | 80 | 165 | 0,40 |

*El campo se llama `eff` en los datos; que sea "calor producido por MW" es una interpretación mía, la fuente no lo define. [NO VERIFICADO]

Lectura: dentro del mismo tamaño, la A da **50% más energía** que la E y pesa **la mitad**. Las plantas A son más caras por un factor enorme (de 1.977 a 160.137 créditos en tamaño 2; de 1,4 M a 116,7 M en tamaño 8). En esta familia, mejor calidad = mejor en todo salvo precio; la letra no implica una decisión de "rendimiento contra consumo".

**Propulsores (thrusters).** Mueven la nave. Su rendimiento depende de la masa total de la nave.

| Tamaño | Calidad | Masa óptima (t) | Consumo (MW) | Integridad | Multiplicador de velocidad (masa mín. / óptima / máx.) |
|---|---|---|---|---|---|
| 4 | E | 280 | 3,28 | 72 | 0,83 / 1 / 1,03 |
| 4 | A | 420 | 4,92 | 88 | 0,96 / 1 / 1,16 |
| 6 | E | 960 | 5,04 | 102 | 0,83 / 1 / 1,03 |
| 6 | A | 1440 | 7,56 | 124 | 0,96 / 1 / 1,16 |
| 8 | A | 3360 | 10,8 | 165 | 0,96 / 1 / 1,16 |

Lectura: la calidad cambia la **masa de nave que soporta** (la A tolera 50% más que la E), el consumo (la A gasta 50% más) y la integridad. Con la masa mínima la nave ya es algo más lenta, con la máxima algo más rápida. Fuera de ese rango la velocidad cae.

**Motor de salto (frame shift drive, FSD).** Sirve para el salto entre sistemas y la supercrucero (ver nota anterior). Datos para el tipo estándar:

| Tamaño | Calidad | Masa óptima (t) | Combustible máx. por salto (t) | Multiplicador de combustible | Constante de potencia | Consumo (MW) | Integridad |
|---|---|---|---|---|---|---|---|
| 3 | E | 80 | 1,2 | 0,011 | 2,15 | 0,24 | 58 |
| 3 | A | 150 | 1,8 | 0,012 | 2,15 | 0,45 | 80 |
| 5 | E | 560 | 3,3 | 0,011 | 2,45 | 0,32 | 86 |
| 5 | A | 1050 | 5 | 0,012 | 2,45 | 0,6 | 120 |
| 7 | A | 2700 | 12,8 | 0,012 | 2,75 | 0,9 | 164 |

(Existen variantes con letras distintas en la misma tabla, por ejemplo "FJ", con masa óptima algo mayor; las usé solo para ver la tendencia.)

Lectura: la calidad A tiene casi el doble de **masa óptima** que la E y un tope de combustible por salto mayor. Cada salto quema `combustible = multiplicador × (distancia × masa_nave / masa_óptima) ^ constante`. Esa forma de la fórmula está documentada por la comunidad en ([ED_LRR, fsd_fuel](https://gitdab.com/Earthnuker/ED_LRR/blame/commit/972e2c2900fa6c42680ad7e23a76c45902d22633/docs_mdbook/src/intro/fsd_fuel.md), vía resumen de búsqueda), con el coeficiente `0,001·l` donde l = 12 equivale al 0,012 de Coriolis. [Inferencia: yo hice la equivalencia; no la comprobé en el juego.] Ejemplo derivado por mí, no comprobado: un FSD 5A (óptima 1050 t, tope 5 t, 0,012, 2,45) alcanza unos 41 años luz con 300 t de masa total y la mitad, unos 20, con 600 t. Un jugador reporta 47,8 años luz con un 5A muy mejorado y ~44,4 al llevar 32 t de combustible y algo de carga ([foros de Frontier](https://forums.frontier.co.uk/goto/post?id=6350224), vía búsqueda).

**Soporte vital (life support).** Mantiene el aire. Es el módulo que casi nunca se cambia.

| Tamaño | Calidad | Masa (t) | Consumo (MW) | Integridad | Tiempo de oxígeno de emergencia (s) |
|---|---|---|---|---|---|
| 1 | E | 1,3 | 0,32 | 32 | 300 |
| 1 | A | 1,3 | 0,48 | 48 | 1500 |
| 4 | E | 10 | 0,5 | 64 | 300 |
| 4 | A | 10 | 0,74 | 96 | 1500 |
| 8 | A | 160 | 1,2 | 180 | 1500 |

Lectura: la única diferencia real entre A y E es el **tiempo de reserva si falla** (25 minutos contra 5), el consumo (+50%) y la integridad. El tiempo es mi lectura del campo `time`, que viene sin unidad; coincide con la cifra "unos 25 minutos" que da un jugador en un hilo de prioridades ([Steam](https://steamcommunity.com/app/359320/discussions/0/3827541651924981627)). La masa no depende de la letra, solo del tamaño.

**Distribuidor de energía (power distributor).** Reparte la energía en tres "bancos" (ver sección 3).

| Tamaño | Calidad | Banco ENG (capacidad / recarga) | Banco SYS | Banco WEP | Masa (t) | Consumo (MW) |
|---|---|---|---|---|---|---|
| 1 | E | 8 / 0,4 | 8 / 0,4 | 10 / 1,2 | 1,3 | 0,32 |
| 1 | A | 12 / 0,6 | 12 / 0,6 | 14 / 1,8 | 1,3 | 0,48 |
| 4 | E | 15 / 1,3 | 15 / 1,3 | 22 / 2,3 | 10 | 0,45 |
| 4 | A | 23 / 1,9 | 23 / 1,9 | 32 / 3,5 | 10 | 0,67 |
| 8 | E | 32 / 3,2 | 32 / 3,2 | 48 / 4,8 | 160 | 0,64 |
| 8 | A | 48 / 4,8 | 48 / 4,8 | 72 / 7,2 | 160 | 0,96 |

Lectura: capacidad y recarga crecen con el tamaño y la letra. El banco de armas (WEP) siempre es más grande que los otros dos.

**Sensores (sensors).** Alcance y ángulo del radar.

| Tamaño | Calidad | Alcance | Ángulo | Consumo (MW) | Masa (t) |
|---|---|---|---|---|---|
| 1 | E | 4 | 30 | 0,16 | 1,3 |
| 1 | A | 6 | 30 | 0,6 | 1,3 |
| 4 | E | 4,48 | 30 | 0,27 | 10 |
| 4 | A | 6,72 | 30 | 1,02 | 10 |
| 8 | A | 7,68 | 30 | 2,07 | 160 |

Lectura: el sensor A tiene **50% más alcance** que el E pero gasta unas **4 veces más energía**. Es el caso más claro de "calidad que cuesta". Un jugador recomienda sensores y soporte vital B o D por eficiencia ([Steam](https://steamcommunity.com/app/359320/discussions/0/3827541651924981627)).

**Tanque de combustible principal (fuel tank).** Es un módulo esencial para el gasto de salto y supercrucero; los tanques extra son opcionales (ver 1.2). Capacidad = 2^tamaño toneladas (2, 4, 8, ... 256) según los datos de Coriolis, y una nave nueva trae su tamaño predefinido. Cuesta masa cuando está lleno (ver sección 6).

### 1.2 Módulos internos opcionales principales (Coriolis)

| Módulo | Qué hace | Datos que encontré |
|---|---|---|
| Bodega (cargo rack) | Transporta mercancía | Capacidad = 2^tamaño toneladas (2, 4, 8, 16, 32, 64, 128, 256 para tamaños 1 a 8). **Masa 0** y calidad única E. Precio de 1.000 cr (tamaño 1) a 3,8 M cr (tamaño 8). |
| Generador de escudo (shield generator) | Escudo que se regenera | Calidad A: multiplicador de fuerza 0,7 / 1,2 / 1,7 según la masa de la nave (mínima / óptima / máxima). E: 0,3 / 0,8 / 1,3. Masa y consumo suben con el tamaño: p. ej. tamaño 4 A = 10 t y 3,08 MW; tamaño 4 E = 10 t y 1,32 MW. Masa óptima de nave: p. ej. 285 t en tamaño 4. |
| Recolector de combustible (fuel scoop) | Rellena combustible junto a estrellas | Tasa (sin unidad): tamaño 1 E = 18, tamaño 4 A = 342, tamaño 8 A = 1680. Consumo de 0,14 a 1,12 MW. Calidad A mucho más rápida que E (≈2,3 veces en tamaño 1). |
| Refinería (refinery) | Convierte mineral en metal vendible | Tamaño 1 a 4 (en mis datos). "Bins" (cubos): de 1 a 10 según tamaño y calidad (tamaño 4 A = 10). Consumo de 0,14 a 0,57 MW. |
| Controlador de limpet de prospección | Lanza sondas que analizan rocas | Número máximo de limpets activos: 1 (tamaño 1), 2 (tamaño 3), 4 (tamaño 5), 8 (tamaño 7); alcance 3 a 11,9. Calidad más alta = más alcance. Hay variantes (recolección, reparación, reconocimiento, transferencia de combustible, etc.). |
| Cabinas de pasajeros (passenger cabins) | Transporte de pasajeros por clases | Clase económica: tamaño 2 = 2 pasajeros, 3 = 4, 4 = 8, 5 = 16, 6 = 32, masa = tamaño en toneladas. Existen también clase business, primera y lujo (no leí sus datos; cada una admite menos pasajeros por tamaño y paga más). [NO VERIFICADO] |
| Refuerzo de casco (hull reinforcement) | Más puntos de casco | Calidades E y D; tamaño 1 = 80/110 de refuerzo, tamaño 5 = 360/390; masa de 1 a 32 t. |
| Refuerzo de módulos (module reinforcement) | Protege módulos | Existe, no leí sus números. |
| Tanque de combustible extra | Más autonomía de salto | 2^tamaño toneladas, calidad C, de 1.000 cr a 5,4 M cr. |
| Hangar de vehículos planetarios | Lleva el vehículo de superficie (SRV) | Un hangar de tamaño 2 = 1 vehículo (masa 12 t con calidad H, 6 t con G); tamaño 4 = 2 vehículos; tamaño 6 = 4 vehículos. |
| Ordenador de atraque (docking computer) | Aterriza y despega solo | Tamaño 1, consumo 0,39 a 0,45 MW, 4.500 a 13.507 cr (dos versiones). |
| Asistente de supercrucero (supercruise assist) | Frena y baja automáticamente al destino | No encontré números. Ver la nota anterior. |
| Escáner de superficie detallado (detailed surface scanner, DSS) | Mapea cuerpos con sondas | Tamaño 1, 250.000 cr, radio de sonda 0,2. Mecánica de exploración en la nota anterior. |
| Unidad de reparación automática (AFMU, auto field maintenance unit) | Repara módulos en vuelo | Se agota con "munición" de reparación: tamaño 1 E = 1000, tamaño 8 A = 11000. Consumo de 0,54 a 4,2 MW (alto). Ver sección 5. |

Fuente de todas las filas: datos de Coriolis (<https://github.com/EDCD/coriolis-data/tree/master/modules/internal>). Las descripciones de qué hace cada módulo vienen de la guía de comunidad y de las lecturas de nombre; las cifras de pasajeros y capacidad por clase de cabina no las verifiqué en el juego.

Observación importante para diseño: la **bodega pesa 0**, así que la bodega vacía no penaliza el salto; solo importa la mercancía cargada. Eso es lo que hace que cargar carga reduzca el alcance en vez de la bodega en sí.

### 1.3 Utilidades (utility mounts), Coriolis

- **Potenciador de escudo (shield booster):** sube la fuerza del escudo un porcentaje que depende de la letra: E = 4%, D = 8%, C = 12%, B = 16%, A = 20%. Masa de 0,5 a 3,5 t, consumo de 0,2 a 1,2 MW, integridad baja (25 a 48). Se pueden apilar varios. Fuente: <https://raw.githubusercontent.com/EDCD/coriolis-data/master/modules/hardpoints/shield_booster.json>.
- **Lanzador de disipadores de calor (heat sink launcher):** 3 cargas, recarga de 10 s, masa 1,3 t, consumo 0,2 MW, 3.500 cr. El campo que parece indicar la absorción de calor (`drain`) vale 100, sin unidad. Más en la sección 4.
- **Chaff, defensa puntual (point defence), escáneres (de carga, de órdenes de arresto, de estela del salto), contramedidas electrónicas:** existen en los datos, no leí sus cifras.
- Cada utilidad se sitúa en una ranura pequeña y ocupa un espacio igual aunque sea ligera. Las utilidades siempre están desplegadas; no se repliegan.

### 1.4 Puntos de armas: tamaños y montaje

- **Tamaño** (1 pequeño, 2 mediano, 3 grande, 4 enorme) determina el daño base, el consumo del distribuidor, la masa y el precio.
- **Montaje:** *fijo* (fixed: apuntas con la nave, más daño por disparo y más barato), *cardán* (gimbal: sigue un poco al objetivo), *torreta* (turret: apunta sola dentro de un ángulo, menos daño y mucho más caro).
- Ejemplo con el láser de pulso (Coriolis, <https://raw.githubusercontent.com/EDCD/coriolis-data/master/modules/hardpoints/pulse_laser.json>):

| Tamaño | Montaje | Daño | Consumo del distribuidor | Carga térmica | Masa (t) | Precio (cr) |
|---|---|---|---|---|---|---|
| 1 | Fijo | 2,05 | 0,30 | 0,33 | 2 | 2.200 |
| 1 | Torreta | 1,19 | 0,19 | 0,19 | 2 | 26.000 |
| 2 | Fijo | 3,50 | 0,50 | 0,56 | 4 | 17.600 |
| 2 | Torreta | 2,05 | 0,33 | 0,33 | 4 | 132.800 |
| 3 | Fijo | 5,98 | 0,86 | 0,96 | 8 | 70.400 |
| 3 | Cardán | 4,58 | 0,92 | 0,92 | 8 | 140.600 |
| 4 | Fijo | 10,24 | 1,48 | 1,64 | 16 | 177.600 |

Lectura: el montaje fijo da unos 70% más de daño que la torreta con casi la misma masa; la torreta cuesta ~12 veces más en tamaño 1. Aumentar el tamaño multiplica el daño pero también el consumo de energía del distribuidor y el calor casi en proporción. Las armas están agrupadas por tipo (láser, cañón, multicañón, cañón de riel, plasma, misiles, torpedos, minas, láseres mineros, etc.); la lista de archivos está en <https://github.com/EDCD/coriolis-data/tree/master/modules/hardpoints>.

Las armas solo se activan con los puntos de armas **desplegados** (tecla por defecto "U" según un resumen de búsqueda de foros). Con ellos desplegados no se puede cargar el FSD ([foros de Frontier, vía búsqueda](https://forums.frontier.co.uk/threads/fire-groups.638659)).

---

## 2. Gestión de energía

### Resumen
La planta de energía produce un total fijo (MW). Cada módulo consume una parte de esa energía. Cada módulo tiene además una **prioridad de 1 a 5** que decide cuáles se apagan primero cuando el consumo supera la producción. Hay una barra en el panel derecho que muestra el total.

### Datos con fuente

- **Orden de apagado:** cuando el consumo supera la capacidad, se desconectan primero los de prioridad 5, luego 4, 3, 2 y 1 ([Steam, hilo de prioridades](https://steamcommunity.com/app/359320/discussions/0/3827541651924981627)). Un diseñador de Frontier confirmó que 1 es la más protegida y que, si todos están en 1 (el valor por defecto), se apagan todos a la vez ([resumen de búsqueda de foros de Frontier](https://forums.frontier.co.uk/threads/module-priorities.627256/page-5)).
- **Asignación típica de un jugador** (mismo hilo de Steam):
  - Prioridad 1: propulsores, FSD, distribuidor, soporte vital, sensores.
  - Prioridad 2: escudos, utilidades, escotilla de carga.
  - Prioridad 3: armas, herramientas mineras, controladores de limpets, hangar de cazas.
  - Prioridad 4: hangar de vehículos y refuerzos.
  - Prioridad 5: recolector de combustible y AFMU (los de mayor consumo que se pueden apagar en combate).
- **Alerta sobre los sensores:** si se apagan, no puedes navegar. Los propulsores se dejan en 1 porque "una nave que no se mueve en combate es presa fácil".
- **Armas replegadas contra desplegadas:** los puntos de armas solo consumen cuando están desplegados. Por eso el panel de módulos tiene una **línea de total con las armas desplegadas** que puede pasar de 100%. Un jugador dice que la línea inferior no debe superar ~106% y que ~103% es más seguro "con los puntos de armas desplegados" ([elitepve, 2016](https://www.elitepve.com/viewtopic.php?p=55637), foro antiguo). **[NO VERIFICADO]** como regla actual: otro jugador dice que nunca vio apagarse módulos al desplegar armas y las fuentes no se ponen de acuerdo ([resumen de búsqueda de Steam/foros](https://steamcommunity.com/app/359320/discussions/0/3827541651924981627)). Lo que sí es consistente: los módulos de bajo prioridad (recolector, AFMU, ordenador de atraque) se ponen en 5 para que se apaguen solos al sacar las armas.
- **Regla del 40%:** una herramienta de planificación (Coriolis) pinta una línea al 40% de la salida de la planta; si todo lo de prioridad 1 cabe ahí, la nave sigue funcionando aunque la planta esté dañada ([Steam](https://steamcommunity.com/app/359320/discussions/0/3827541651924981627) y [foros](https://forums.frontier.co.uk/threads/module-priorities.627256/page-5), vía búsqueda).
- **Planta dañada:** la salida baja con el daño. A 0% de integridad queda en cerca de 40% (un jugador dice 50%) ([elitepve](https://www.elitepve.com/viewtopic.php?p=55637)). Antes del cambio, una planta a 0% destruía la nave (mismo foro). **[CONFLICTO]** 40% contra 50%, y antigüedad del dato (2016).
- **Qué ve el jugador:** en la pestaña *Módulos* del panel derecho, cada módulo muestra su prioridad, un indicador y su porcentaje de salud, y abajo hay una barra con la energía generada y usada; si ya casi llega a 100% hay que subir de planta ([Gamepressure](https://www.gamepressure.com/elitedangerous/right-system-panel/z57392)).

### Inferencia para el juego
Un sistema de **prioridades 1 a 3** con una barra de consumo bastaría y es muy legible: "si te quedas sin energía se apaga lo menos importante". Es una de las mecánicas más fáciles de entender de Elite.

---

## 3. Distribuidor de energía: los "pips"

### Cómo funciona
El distribuidor tiene tres bancos de capacitor: **SYS** (sistemas: escudos y utilidades), **ENG** (motores: velocidad máxima y recarga del impulso) y **WEP** (armas). El jugador reparte **4 pips** (o más según el módulo, ver nota) entre los tres. Fuentes: [hilo de Frontier](https://forums.frontier.co.uk/threads/power-distributor-explained-key-to-advanced-pve-combat.561443) (solo extracto de búsqueda); [hilo de Steam](https://steamcommunity.com/app/359320/discussions/0/1488861734106923274) (extracto).

- Más pips en ENG: más velocidad máxima y recarga más rápida del impulso (boost).
- Más pips en SYS: el escudo resiste más y se recarga más rápido (un jugador dice que sube la *resistencia*).
- Más pips en WEP: las armas gastan menos capacitor y se calientan menos.
- Cuando el banco WEP se vacía, las armas dejan de funcionar hasta que se recarga ([foros de Frontier, vía búsqueda](https://forums.frontier.co.uk/goto/post?id=1272958)).
- El valor de capacidad y recarga viene de la tabla de la sección 1.1.
- Ajustes de ingeniería, como "System Focused", suben SYS a costa de ENG y WEP ([Fandom](https://elite-dangerous.fandom.com/wiki/System_Focused_Power_Distributor), solo por extracto).

Detalles que **no verifiqué** y que recuerdo: la distribución se hace con teclas (flechas) y un botón de reinicio (RST) equilibra los tres ([Roguey](https://roguey.co.uk/elite-dangerous/help/ui) confirma lo del RST). El número exacto de pips (se dice 4 en total en una nave estándar y 8 "medios pips") **[NO VERIFICADO]**.

### Lo que ve el jugador
En la HUD, abajo a la derecha, hay un indicador de potencia con tres columnas SYS / ENG / WEP y casillas encendidas ([Roguey](https://roguey.co.uk/elite-dangerous/help/ui)). Los bancos del distribuidor se ven como barras. Se ve el estado de "capacitor vacío" cuando WEP o ENG se agota.

### Lo que enseña a diseñar
Es una "decisión cada pocos segundos" en combate: ¿defiendo, huyo o disparo? Es probablemente la mecánica más celebrada del juego. En un juego pequeño y pacífico (minería, comercio) se puede dejar en dos bancos (motores y escudos) o reducirse a "impulso" y "escudo".

---

## 4. Calor

### Lo que sabemos
- El calor se mide en porcentaje. En la HUD hay un indicador de 0 a 150%; sobre 100% hay daño a los módulos ([Roguey](https://roguey.co.uk/elite-dangerous/help/ui)).
- La disipación de calor tiene un tope cerca del 66% del nivel de calor, según un hilo de investigación de jugadores ([Steam](https://steamcommunity.com/app/359320/discussions/0/1699415798774067595)). Es un dato anecdótico.
- El calor sube al disparar, cargar el FSD, dejar armas desplegadas y acercarse a una estrella al recoger combustible. Cada módulo suma calor por segundo y el impulso (boost) también ([Steam](https://steamcommunity.com/app/359320/discussions/0/1699415798774067595)).
- **El calor interno daña primero los módulos y luego el casco** ([foros de Frontier, vía búsqueda](https://forums.frontier.co.uk/goto/post?id=4463392)).
- **Recoger combustible:** las estrellas calientan la nave; la mayoría de naves llegan a ~300 K ("grados") antes de recibir daño según un jugador **[NO VERIFICADO]**. Apagar módulos innecesarios deja más disipación para el recolector ([Steam](https://steamcommunity.com/app/359320/discussions/0/1699415798774067595)). Ver la mecánica de recolección en la nota anterior (sección 2).
- **Marcha silenciosa (silent running):** la nave cierra las salidas de calor para reducir su "firma térmica" y es invisible a los sensores hostiles a unos 500 m, pero pierde los escudos y se calienta rápido; no se puede mantener ([foros de Frontier y Steam, vía búsqueda](https://forums.frontier.co.uk/goto/post?id=6869550)). Un indicador de firma térmica muestra qué tan visible eres ([Gamepressure](https://www.gamepressure.com/elitedangerous/main-interface-elements/z8738f)).
- **Disipadores de calor (heat sinks):** son una utilidad con 3 cargas. Se lanzan para bajar el calor de golpe o romper el bloqueo de un escáner enemigo durante la marcha silenciosa ([wiki Fandom, vía búsqueda](https://elite-dangerous.fandom.com/wiki/Heatsink_Launcher)).
- Se dice que a ~150% la nave estalla; la cifra concreta y qué porcentaje hace daño **no los pude confirmar** (un foro habla de "límite del 46%" para daño anormal, **[NO VERIFICADO]**).

### Para el juego
Un solo medidor de calor con 3 consecuencias claras (más fallos de módulos, escudos apagados, daño) y una forma de aliviarlo (disipador, parar, apagar módulos) es un buen modelo. Mezclarlo con la recolección de combustible en estrellas (ver nota anterior) crea una tensión "voy rápido o seguro" sin añadir menús.

---

## 5. Salud de los módulos y averías

### Datos con fuente
- Cada módulo tiene **integridad** (la cifra de las tablas) y un **porcentaje de salud** que se ve en la pestaña Módulos ([Gamepressure](https://www.gamepressure.com/elitedangerous/right-system-panel/z57392)).
- Cuando un módulo recibe mucho daño empieza a **funcionar mal al azar** y al 0% se desactiva ([wiki Fandom, vía búsqueda](https://elite-dangerous.fandom.com/wiki/Outfitting)).
- El daño a módulos solo ocurre si el disparo penetra el casco (unos 40% con el casco entero, hasta 80% con el casco casi destruido, según el arma) y el rayo toca un módulo interno; el módulo se lleva ~80% o más del daño y el casco el resto ([ed-math](http://math.edomh.nl/pages/ship-damage)).
- **Avería (malfunction):** aparece un aviso "MODULE MALFUNCTION", la nave se detiene, el impulso falla, los pips caen a cero; en el panel se tacha el icono del módulo afectado ([elitepve, 2016](https://www.elitepve.com/viewtopic.php?p=55637), foro anecdótico). Efectos por módulo (recuerdo de un jugador, **[NO VERIFICADO]**): distribuidor = pips al azar; propulsores = se apagan; escotilla = suelta la carga; FSD = el salto falla; armas = disparan solas.
- **Planta de energía:** no se avería, pierde capacidad (ver sección 2) ([elitepve](https://www.elitepve.com/viewtopic.php?p=55637)).
- **Reparación en estación:** el casco, la planta y la cabina solo se arreglan en una estación con el servicio de reparación y rearme; un jugador además afirma que la AFMU no puede arreglar casco, planta, la propia AFMU ni la cabina ([foros de Frontier, vía búsqueda](https://forums.frontier.co.uk/threads/afms-question-s.611584/latest)). En el menú de la estación se puede reparar módulo por módulo o todo a la vez ([Gamepressure](https://www.gamepressure.com/elitedangerous/main-window/z87395)).
- **AFMU:** se selecciona un módulo dañado en la pestaña Módulos y se elige "Reparar". El módulo queda sin servicio mientras se repara y la AFMU gasta "munición" (ver tabla 1.2). Un jugador dice que no repara por debajo de 5% ni por encima de 80% de salud **[NO VERIFICADO]**.
- **Brecha en la cabina (canopy breach) y oxígeno de emergencia:** el soporte vital da 300 s (E) a 1500 s (A) de aire (datos de Coriolis, sección 1.1). Qué ocurre exactamente al romperse la cabina **no lo pude verificar**.

### Para el juego
Una avería con aviso claro, módulo tachado y reparación automática lenta es suficiente. La "pérdida de capacidad en lugar de apagado" de la planta es un buen modelo de degradación suave.

---

## 6. Masa y sus efectos

- **Alcance de salto:** la masa total (casco + módulos + carga + combustible) entra en la fórmula del FSD (ver 1.1). Cada tonelada de carga reduce el alcance. Referencia: [Fandom Hyperspace](https://elite-dangerous.fandom.com/wiki/Hyperspace) y [ED_LRR](https://gitdab.com/Earthnuker/ED_LRR/blame/commit/972e2c2900fa6c42680ad7e23a76c45902d22633/docs_mdbook/src/intro/fsd_fuel.md) (ambas vía extractos).
- **Cálculo de ejemplo** (derivado, no comprobado en el juego): ver 1.1.
- **Ingeniería de alcance:** la mejora "Increased Range" sube la masa óptima; el efecto "Mass Manager" la sube otro 4%; "Deep Charge" sube el combustible máximo por salto un 10% ([hilo de Frontier, vía búsqueda](https://forums.frontier.co.uk/goto/post?id=6349956)).
- **Combustible:** su masa cuenta. El planificador del juego ignora el peso de los tanques auxiliares **[NO VERIFICADO]**, según un resumen de búsqueda.
- **Manejo:** los propulsores tienen una masa mínima, óptima y máxima (sección 1.1). La velocidad máxima cae (hasta un 17% o más) al salirse del rango. La aceleración y la rotación también dependen de la masa. No leí los números de rotación.
- **Escudo:** el multiplicador del generador (0,7 / 1,2 / 1,7 para el A) también depende de la masa de la nave frente a su masa óptima (sección 1.2).
- **Masa de módulos:** subir un nivel de calidad suele *bajar* o dejar igual la masa en núcleos (ver planta de energía), pero subir el tamaño la duplica en cada paso. La bodega no pesa nada (1.2). Los refuerzos de casco pesan lo mismo que su tamaño (1.2).
- **Bloqueo por masa (mass lock):** si hay un objeto más pesado cerca, no se puede cargar el FSD; hay un indicador en la HUD ([Gamepressure](https://www.gamepressure.com/elitedangerous/main-interface-elements/z8738f)).

---

## 7. Equipamiento y hangar en las estaciones

### Menú de la estación (Starport Services)
Al atracar aparece un menú con tres entradas: *Servicios del puerto estelar*, *Entrar al hangar* y *Despegar* ([Gamepressure](https://www.gamepressure.com/elitedangerous/main-window/z87395), guía antigua). Los servicios que lista la guía:
- **Munición (Munitions)**, **Reparaciones**, **Tablón de misiones (Bulletin Board)**, **Contactos** (multas, recompensas, mercado negro), **Mercado (Market)**, **Hangar** (Equipamiento y Astillero), **Cartografía** (vende mapas y compra datos de exploración).
- La wiki añade el repostaje y una sala de tripulación ([wiki Fandom](https://elite-dangerous.fandom.com/wiki/Station), vía búsqueda). No todas las estaciones tienen todos los servicios; depende de economía, tipo y facción, y pueden estar deshabilitados por eventos ([misma búsqueda](https://elite-dangerous.fandom.com/wiki/Station)).
- Esa guía es de 2014-2016; la distribución actual **no la pude confirmar**.

### Pantalla de equipamiento (Outfitting)
- Muestra un esquema de la nave y listas de ranuras: puntos de armas, utilidades, internos esenciales y opcionales, con cada módulo instalado.
- Para comprar se pulsa una ranura y se abre "comprar y almacenar módulos" ([Steam](https://steamcommunity.com/app/359320/discussions/0/4700162167909926092), vía búsqueda). Vender o guardar es posible en cualquier momento; **guardar es gratis**.
- **Módulos guardados (Stored Modules):** se listan al final de la pantalla de equipamiento; al elegir uno se ve en qué estación está. Se puede **transferir** a la estación actual con una tarifa y un tiempo que dependen de la distancia ([foros de Frontier, vía búsqueda](https://forums.frontier.co.uk/threads/how-to-transfer-modules-from-one-station-to-another-station.315540)). Capacidad de almacenamiento: 120 con *Beyond*, 200 y luego **600 módulos** con la actualización 12 de Odyssey ([Steam, vía búsqueda](https://steamcommunity.com/app/359320/discussions/0/4700162167909926092)).
- Al comprar un módulo se descuenta el valor del que sustituye (Gamepressure, "los precios bajan según la pieza que ya tengas en la ranura").
- **Estadísticas al comparar:** en la versión de Horizons se mostraba el cambio **en porcentaje** entre el módulo actual y el nuevo; en la de Odyssey solo una flecha arriba/abajo, y la comparación aparece al transferir módulos guardados pero **no en la tienda** ([foros de Frontier, vía búsqueda](https://forums.frontier.co.uk/threads/please-give-us-back-the-detailed-numbers-when-replacing-a-module.588302/) y [hilo de comentarios](https://forums.frontier.co.uk/threads/focused-feedback-thread-outfitting-ui-in-odyssey.580307/page-9)). Frontier añadió una pestaña de modificaciones y porcentajes en el navegador de trajes y armas de a pie en la actualización 3, no (que yo sepa) en módulos de nave **[NO VERIFICADO]**.
- Muchos jugadores usan **herramientas externas** (EDSY, Coriolis) para diseñar la nave antes de comprar ([foros, vía búsqueda](https://forums.frontier.co.uk/threads/my-feedback-on-the-outfitting-ui.582204)).
- El **coste de recompra (rebuy)** se muestra en la pantalla de equipamiento y el panel derecho y suele ser ~5% del valor total ([wiki, vía búsqueda](https://elite-dangerous.fandom.com/wiki/Loan); [Steam](https://steamcommunity.com/app/359320/discussions/0/485623406955626685/)). **[CONFLICTO]** con la cifra de "10% del casco + 5% de los módulos" que cita otro hilo ([Steam](https://steamcommunity.com/app/359320/discussions/0/1639801448917278263)).

### Astillero (Shipyard)
- Se pueden comprar naves, vender la actual (el valor de venta baja el precio de la nueva) y **guardar** las naves en la estación ([Gamepressure](https://www.gamepressure.com/elitedangerous/main-window/z87395)).
- **Transferir una nave** a otra estación cuesta dinero y tiempo según la distancia. Una prueba de 2017 midió 196.165 cr y 16 minutos para 70 años luz ([elitepve](https://elitepve.com/viewtopic.php?p=88434)); un mensaje posterior habla de una espera de 3 días **[CONFLICTO / datos antiguos]**.
- Una queja de jugadores es que la pantalla de transferencia ya no muestra qué módulos lleva cada nave ([foros de Frontier, vía búsqueda](https://forums.frontier.co.uk/threads/my-feedback-on-the-outfitting-ui.582204)).

---

## 8. Interfaces dentro de la cabina

Elite no usa menús planos: **los paneles son hologramas 3D en la cabina**, y al mirar uno se amplía ([Gamepressure](https://www.gamepressure.com/elitedangerous/main-interface-elements/z8738f)). Fuentes principales: [Gamepressure panel derecho](https://www.gamepressure.com/elitedangerous/right-system-panel/z57392), [Roguey](https://roguey.co.uk/elite-dangerous/help/ui) y [Prima Games](https://primagames.com/?p=31456) (solo extractos de búsqueda de este último).

### 8.1 Cuatro paneles
| Panel | Contenido |
|---|---|
| **Izquierdo (target / navigation)** | Pestañas: *Navegación* (destinos), *Transacciones* (misiones y su tiempo restante), *Contactos* (lista de objetos detectados) y *Subsistemas / carga* del objetivo (este último requiere el escáner de manifiesto) ([wiki, vía búsqueda](https://elite-dangerous.fandom.com/wiki/HUD/Left); [Gamepressure](https://gamepressure.com/elitedangerous/left-target-panel/z47391)). En 2014 se llamaba "target panel"; las pestañas pueden haberse renombrado **[NO VERIFICADO]**. |
| **Comunicaciones (comms)** | Mensajes de jugadores y NPC, mensajes privados y formar grupos ([Roguey](https://roguey.co.uk/elite-dangerous/help/ui)). |
| **Rol (role)** | Panel que cambia con el vehículo: SRV, caza, multitripulación. Solo lo conozco por recuerdo; **[NO VERIFICADO]**. |
| **Derecho (system)** | Pestañas *Estado*, *Módulos*, *Grupos de fuego*, *Inventario/Carga*, *Funciones* ([Prima Games, vía búsqueda](https://primagames.com/?p=31456); [Gamepressure](https://www.gamepressure.com/elitedangerous/right-system-panel/z57392)). |

**Pestañas del panel derecho (Gamepressure):**
- **Módulos:** lista de subsistemas con etiqueta SYS/ENG/WEP, **número de prioridad**, % de salud y la barra de energía generada contra usada; desde aquí se enciende o apaga un módulo y se cambian prioridades.
- **Grupos de fuego (Fire Groups):** asigna cada arma o utilidad al gatillo principal (1) o secundario (2). Por defecto hay dos grupos y se pueden añadir más. Cada grupo se cambia con una tecla de "siguiente grupo" ([foros de Frontier, vía búsqueda](https://forums.frontier.co.uk/threads/fire-groups.638659)). Práctica habitual: láseres en un gatillo, armas cinéticas en el otro. Las utilidades dentro de un grupo se activan todas a la vez; por eso suelen tener tecla propia.
- **Funciones:** interruptores de funciones y ajustes (modo de torreta, método de selección de objetivo...). Casi todo tiene atajo de teclado.
- **Estado:** rango, reputación, finanzas (banco, seguro, coste de reposición), estadísticas y permisos.
- **Carga / inventario:** lista de la carga, se pueden soltar elementos; el contenido de la refinería también sale aquí.

### 8.2 HUD (Gamepressure y Roguey)
- **Radar (abajo al centro):** el jugador está en el centro; marca de campo de visión; símbolos para NPC, jugadores, contenedores; indicador de meta (estación o planeta seleccionados). A su izquierda, el **medidor de calor (0 a 150%)**; a su derecha, el velocímetro.
- **Objetivo (abajo a la izquierda):** el blanco fijado, su recompensa si es buscado, una maqueta que muestra su orientación, **círculos azules del escudo** y el porcentaje de casco. Con el escáner correcto se pueden fijar **subsistemas** del objetivo (FSD, planta...).
- **Estado de la nave (abajo a la derecha):** escudos como **tres líneas azules**, cada una un tercio; se vuelven rojas al debilitarse; sin escudo se ve el casco. Debajo, el **reparto SYS / ENG / WEP**, la firma térmica, y los **indicadores** de bloqueo por masa, tren de aterrizaje, escotilla de carga.
- **Combustible:** dos depósitos, el de arriba (principal) y el de abajo (reserva de salto), con un medidor de consumo en toneladas por hora (Roguey y Gamepressure; **[NO VERIFICADO]** si sigue así hoy).
- **Información (arriba a la derecha):** alarmas de proximidad.
- **Enfriamiento del FSD:** un indicador muestra la espera hasta poder saltar otra vez.

### 8.3 Cuestiones de uso
- Hay **mucha** información y casi todo se hace con teclas o joystick. Un jugador recién llegado tarda en aprender el panel derecho; la comunidad recomienda guías de usuario (por ejemplo Prima Games, "Starter's Guide").
- Los menús de estación de Odyssey recibieron críticas (sección 7).

---

## 9. Cómo se convierte todo esto en juego

### 9.1 Compromisos habituales que el jugador decide
- **Carga contra alcance:** menos tonelaje, más saltos largos (secciones 1.1 y 6).
- **Escudo contra bodega:** el generador, sus potenciadores y los refuerzos ocupan ranuras opcionales y masa; la bodega no pesa, pero ocupa la ranura (secciones 1.2 y 1.3).
- **Calidad contra energía:** sensores y soporte vital A gastan 50% más (o 4 veces en sensores) que E: se suele elegir B, C o D por ahorro (Steam, ver 1.1).
- **Armas desplegadas contra recolector/AFMU:** por eso las prioridades (sección 2).
- **Torreta contra fijo:** facilidad contra daño (sección 1.4).
- **Combustible extra contra masa extra.** **Tanque de combustible auxiliar contra bodega.**
- **Naves de alcance contra naves de combate:** las "builds" de exploración se centran en salto y recolector; las de combate en planta, distribuidor y escudo ([Steam](https://steamcommunity.com/app/359320/discussions/0/611702631221517102)).

### 9.2 Lo que gusta y lo que cansa (opiniones, con fuente y calidad)
**Gusta**
- Construir y ajustar la nave es el núcleo para muchos: existe una cultura de planificar la nave en EDSY o Coriolis antes de comprar ([foros de Frontier](https://forums.frontier.co.uk/threads/my-feedback-on-the-outfitting-ui.582204), vía búsqueda).
- La gestión de energía y los pips da decisiones inmediatas (secciones 2 y 3).
- Ver las consecuencias en pantalla: módulo tachado, aviso de avería, círculos del escudo.

**Cansa**
- **Ingeniería (engineering):** muchas quejas de "grind" de materiales y de que esté "prácticamente obligada" para el combate ([Frontier, "Engineering Grind vs. Limited Gaming Time"](https://forums.frontier.co.uk/threads/engineering-grind-vs-limited-gaming-time.433914/); [Steam](https://steamcommunity.com/app/359320/discussions/0/1694922345925816734)). Otros dicen que se lleva bien con los comerciantes de materiales. Se cambió para quitar el azar: cada grado tiene un número fijo de intentos (vía búsqueda). Detalle en la nota anterior (sección 5).
- **Pantalla de equipamiento de Odyssey:** pérdida de la comparación en porcentaje, menús que vuelven a otra sección tras instalar, imposibilidad de instalar desde la lista de instalados ([foros de Frontier](https://forums.frontier.co.uk/threads/focused-feedback-thread-outfitting-ui-in-odyssey.580307/page-9) y [otro](https://forums.frontier.co.uk/goto/post?id=9184290), solo por extractos). Algunos jugadores vuelven a la versión Horizons para equipar.
- **Transferir naves y módulos:** esperas largas y tarifas (sección 7).
- **Gestión de módulos guardados** poco organizada: piden listas de configuraciones guardadas ([foros de Frontier](https://forums.frontier.co.uk/threads/saved-loadouts-more-organisation-with-module-storage.478154/latest), vía búsqueda).

### 9.3 Ideas para el juego pequeño (todo [Inferencia])
1. **Ranuras con tamaño y letra** (3 a 4 tamaños, calidades C/B/A) con un presupuesto de energía y masa visible: es el mínimo para crear compromisos legibles.
2. **Masa que importa de verdad solo en un lugar** (alcance de salto o aceleración); Elite lo hace con el FSD y los propulsores. La bodega sin masa propia es un buen truco para que la carga sea la variable.
3. **Prioridades 1 a 3 y una barra de energía** en una sola pestaña de módulos. Evitar un sistema de pips completo salvo que haya combate.
4. **Una sola métrica de calor** con efectos claros y un recurso para aliviarla.
5. **Pantalla de equipamiento con comparación en porcentaje del módulo actual contra el nuevo**: es lo que la comunidad echa de menos de Horizons. Mostrar el cambio de masa, energía, precio y rendimiento a la vez. Un botón de "guardar configuración" evita la queja del almacén.
6. **Reparar con un recurso limitado** en vuelo (AFMU) y completo en la estación: da un ritmo natural a los viajes.
7. **Evitar el grind de materiales** para mejorar módulos: usar un solo recurso o el dinero.

---

## Lagunas y cosas que no pude verificar

- Número exacto de pips y su efecto numérico en recarga de escudo, impulso y armas.
- Umbrales de calor (porcentaje de daño, explosión) y reglas de la marcha silenciosa en números.
- Efecto exacto de una brecha de cabina y del fallo de soporte vital.
- Comportamiento actual del despliegue de armas sobre la energía (si apaga módulos o solo marca el total).
- Panel de rol (SRV, caza, multitripulación) y la lista actual de pestañas del panel izquierdo.
- Estado actual de la comparación en porcentaje en el equipamiento de Odyssey y reglas actuales de recompra y transferencia de naves.
- Datos de calidad y tamaño de módulos de pasajeros de otras clases, defensa puntual, chaff y escáneres.
- Opiniones de Reddit: no accesibles; solo foros y Steam.
