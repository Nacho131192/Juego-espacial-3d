# Diseño: Etapa 2, La galaxia

Fecha: 2026-12-13, revisado el 2026-12-14 · Estado: **aprobado por el autor (2026-12-14).**

Se lee junto al [diseño general](2026-12-12-juego-espacial-design.md) (secciones 7.2, 7.3, 7.4 y 8), la [guía de estilo](2026-12-14-guia-de-estilo.md) y el [informe de investigación](../../../reports/Albion%20Elite%20y%20Star%20Citizen.md).

Cada punto lleva quién lo decidió: **(autor)**, o **(Claude)** si es propuesta mía que el autor puede cambiar. Lo que el autor aceptó de una propuesta mía va como **(autor)**.

## 1. Intención

Que viajar lejos merezca la pena: sitios nuevos, mejores precios y recursos que no hay en casa, sin que el espacio se convierta en esperar. El juego sigue siendo una **granja espacial**: la galaxia debe dar más valor a lo que sale del huerto y de la fábrica, y la granja es lo que **impulsa** el viaje, porque fabrica las células de salto.

La prueba de que la etapa funciona: al cosechar por la mañana, el jugador piensa «con esto lleno las células y vendo la fruta en aquel sistema antes de que baje el precio».

## 2. Objetivos, no objetivos y antiobjetivos

**Objetivos**
- Entre 8 y 12 sistemas, cada uno reconocible por lo que compra, lo que vende, su peligro, su aspecto y algo que solo existe allí.
- Viajar entre sistemas con un coste y unas decisiones claras (células, alcance y carga).
- Comercio entre estaciones, con precios que reaccionan.
- Contenido nuevo de granja, minería y fábrica que solo se consigue viajando.
- Encargos variados.

**No objetivos (en esta etapa)**
- Aterrizar en planetas, escanear o enciclopedia (Etapa 3).
- Facciones, reputación y escuadrón (Etapa 5).
- Tener varias naves.
- Acabado visual final (hay una etapa de acabado).

**Antiobjetivos** (aunque funcione, sería un fracaso si…)
- …hay sistemas que se sienten iguales o vacíos.
- …el viaje es esperar sin decidir nada.
- …el jugador se queda atascado sin poder seguir jugando.
- …la granja deja de compensar frente a minar o comerciar, o al revés: una sola actividad lo domina todo.
- …entender la economía exige apuntar precios fuera del juego.

## 3. Restricciones

- Godot 4.8 y GDScript, ampliando el proyecto actual. Las pruebas automáticas siguen pasando (`godot --headless --path . -s res://tests/test_runner.gd`).
- **Las partidas guardadas de la Etapa 1 deben cargar.** Una partida sin sistema guardado empieza en el sistema de inicio.
- El sistema de inicio actual se conserva tal cual: base, estación Ojo de Ámbar, cinturón y zona de piratas, con su disposición actual. **(autor)**
- Se guarda solo al dormir, en la base o en la nave. **(autor, Etapa 1)**
- Todo lo nuevo sigue la guía de estilo. **(autor)**

## 4. Enfoques considerados para la galaxia

- **A. Todo generado desde una semilla.** Era la propuesta inicial. Se descarta porque con 8–12 sistemas cualquier sistema soso o repetido se nota mucho, y generarlos bien cuesta más que escribirlos.
- **B. Todo a mano.** Se descarta porque cada visita al mismo sistema sería idéntica.
- **C. Elegido (autor): identidad a mano y variación desde la semilla.** Cada sistema tiene una **ficha de datos** escrita a mano. La semilla de la partida varía la colocación de asteroides, los encuentros, los precios iniciales y los detalles de cada visita. Además, el autor podrá añadir sistemas nuevos escribiendo fichas, sin tocar código.

## 5. Reparto en tres partes

Cada parte termina con el juego jugable. **(autor)**

1. **Galaxia y viaje:** fichas de sistema, mapa galáctico, salto, escena de sistema, supercrucero, panel del sistema, combustible, remolque, guardado con sistema y el cambio de riego.
2. **Economía y granja:** tipos de estación, compraventa de mercancías, precios visibles y conocidos, contenido nuevo (cultivos, minerales y recetas), calidad, acciones en bloque, panel de «listo» y mejora de motor.
3. **Encargos:** los 10 tipos.

---

## 6. Parte 1: galaxia y viaje

### 6.1 Fichas de sistema
Cada sistema es una ficha de datos (un `Resource`, como los cultivos) con: **(Claude)**
- identificador y nombre;
- posición en el mapa galáctico;
- tipo de estrella (que decide su color, su tamaño y si permite recarga gratis);
- colores del cielo y de la nebulosa, y aspecto del planeta principal (de la guía de estilo);
- planetas: número, tipos y distancias;
- cinturones y zonas: qué minerales tienen y en qué proporción;
- estaciones: nombre, tipo, qué compran caro y qué venden barato, si venden células;
- peligro: nada, bajo, medio o alto (cuántos piratas y cómo de fuertes);
- lo único del sistema: una semilla, un mineral o una pista de las ruinas;
- texto corto de ambiente para el mapa.

### 6.2 Los sistemas (primer borrador)
Diez sistemas: un **núcleo** de cinco alrededor de casa (comercio, encargos y seguridad) y una **frontera** de cinco más lejos (peligro, recursos raros y ruinas). Los nombres son inventados y el autor los puede cambiar. **(Claude)**

| # | Sistema | Zona | Estrella | Papel | Lo único | Peligro | Células |
|---|---|---|---|---|---|---|---|
| 1 | **Brasa** (inicio) | Núcleo | Enana naranja | Tu casa. Estación comercial Ojo de Ámbar. | La base del tío | Bajo (zona pirata) | Sí |
| 2 | **Cuna Verde** | Núcleo | Amarilla (recarga) | Agrícola: compra minerales y placas, vende semillas | Semilla de trigo solar | Nada | No |
| 3 | **Yunque** | Núcleo | Enana roja | Industrial y minero: compra comida, vende piezas | Titanio y cobre abundantes | Medio | Sí |
| 4 | **Escarcha** | Núcleo | Blanca (recarga) | Invernaderos y ciencia: compra células y circuitos | Semilla de baya de escarcha, hielo | Bajo | No |
| 5 | **Encrucijada** | Núcleo | Gigante amarilla (recarga) | Gran mercado: compra de todo a precio medio, más encargos | Rumores de precios de otros sistemas | Nada | Sí |
| 6 | **Caldera** | Frontera | Azul (recarga) | Volcánico: puesto minero | Semilla de raíz de magma | Medio | No |
| 7 | **Velo Violeta** | Frontera | Enana blanca dentro de una nebulosa | Puesto escondido, poca visibilidad | Semilla de flor de nebulosa, fluorita de vacío | Medio | No |
| 8 | **Ceniza** | Frontera | Enana roja | Refugio pirata: compra carga ilegal, células caras | Mercado negro | Alto | Sí (caras) |
| 9 | **Relicario** | Frontera | Gigante roja | Sin estación: ruinas antiguas | Ámbar estelar y la primera pista de las ruinas del tío | Medio | No |
| 10 | **Umbral** | Frontera | Estrella azul lejana (recarga) | El borde: nadie vive allí | Minerales raros mezclados; recompensa por llegar | Alto | No |

**Distancias (Claude):** los sistemas del núcleo están a un salto de Brasa. La frontera está a dos o tres saltos, y Umbral es el más lejano. Hay al menos una ruta en la que nunca te alejas más de un salto de una estación que vende células.

### 6.3 Mapa galáctico
- Vista desde arriba, en 2D, con cada sistema como una estrella de su color. **(Claude)**
- Se abre con una tecla desde la nave. Muestra el alcance actual como un círculo y el coste en células de cada salto. **(Claude)**
- **Antes de visitar** un sistema, el mapa muestra solo lo básico: cuántos planetas tiene y de qué tipos, si hay cinturones, qué minerales **pueden** encontrarse y si hay estaciones y de quién. **(autor)**
- **Después de visitarlo**, muestra todo lo que viste, incluidos los últimos precios que conociste (parte 2).
- **Aviso rojo** antes de saltar si, una vez allí, no te quedarán células para llegar a una estación que las venda ni puedes recargar gratis en ese sistema. **(autor)**

### 6.4 Combustible: células, alcance y recarga
- **Las células de energía** son el combustible del salto. Se fabrican en la base con cultivos y mineral, y también se pueden vender. Cada jugador decide cuántas guarda y cuántas vende. **(autor)**
- **Las células ocupan sitio en la bodega**, igual que la carga. **(Claude)**
- **Coste del salto:** crece con la distancia, en células enteras. **(autor)**
- **Alcance:** lo fija el motor y se amplía con una mejora (parte 2). **(autor)**
- **El alcance baja con la carga:** con la bodega llena llegas hasta un 30 % menos lejos que vacía. **(autor la idea; Claude el 30 %)**
- **Recarga gratis y lenta** junto a las estrellas de tipo amarilla, blanca y azul: quedándote cerca de la estrella, el colector de la nave rellena del orden de una célula cada 2 horas de juego (unos 90 segundos reales). Las enanas rojas y naranjas no permiten recargar. El colector viene de serie, para que nunca haya bloqueo. **(autor la idea; Claude el ritmo y los tipos de estrella)**

### 6.5 Quedarse sin células
- **Remolque:** te lleva a la estación más cercana que venda células. Cuesta **150 créditos más 60 por cada salto** del trayecto. Si no te llega, **quedas a deber**. **(autor)** La deuda se descuenta sola de tus siguientes ventas. **(Claude)**
- **Aplazado** hasta que haya varias naves: abandonar la nave y recuperarla con otra tuya, el viaje de vuelta como pasajero (propuesto a 40 créditos por salto) y la lanzadera alquilada (propuesta a 100 más 50 por salto). **(autor)**

### 6.6 Escena de sistema
- Cada sistema es su propia escena, montada a partir de su ficha y de la semilla. **(autor)**
- Al llegar apareces cerca de la estrella y del planeta más cercano. Los demás planetas se ven a lo lejos, lejos de verdad. Cada sistema tiene sus propios cinturones, anillos y zonas rocosas. **(autor)**
- Sistemas de unas decenas de kilómetros recorridos con supercrucero, así que no hace falta «origen flotante». **(Claude)**
- El sistema de inicio mantiene su disposición actual. Queda a criterio del constructor si se convierte en una ficha más o se conserva su escena, siempre que el jugador no note ningún cambio. **(Claude)**
- **Los piratas se reponen una vez al día**, no cada vez que despegas. Así se corrige un fallo de la Etapa 1, en la que sus recompensas se podían repetir. **(Claude)**

### 6.7 Supercrucero y panel del sistema
- **Panel del sistema** (con una tecla): las estaciones con lo que compran y venden, los cinturones con sus minerales y si hay piratas. Los destinos se marcan en pantalla con su distancia. **(autor)**
- **Supercrucero:** lleva rápido hacia un destino marcado y se corta solo al acercarse a algo. Cada tramo dura **segundos o pocas decenas de segundos**. **(autor)**
- Durante el supercrucero se muestra el **tiempo estimado de llegada**. **(autor)**
- **Sobrecarga:** una tecla que duplica la velocidad del supercrucero, pero vacía tu escudo mientras está activa, así que llegas sin escudo. **(autor la idea; Claude el coste)**

### 6.8 Salto entre sistemas
- Se elige el destino en el mapa y se salta. **(autor)**
- La transición es un **túnel de salto corto, de 10 a 20 segundos**, sin habilidad de pilotaje por ahora. Sirve también para ocultar la carga de la escena nueva. **(autor)**

### 6.9 Guardado
- El guardado recuerda si estás en la base o en el espacio, y en qué sistema y en qué punto. **(autor)**
- También guarda: los sistemas visitados, los precios conocidos con su día (parte 2), la deuda y la carga de células. **(Claude)**

### 6.10 Riego y cosecha
- **El cultivo crece aunque no lo riegues, pero da menos cosecha.** Así viajar lejos no arruina la granja. **(autor)**
- Cada cultivo tiene una cantidad base de cosecha (por ejemplo 3). Si lo regaste todos los días, das la cantidad completa. Si no lo regaste ningún día, la mitad, con un mínimo de 1. Entre medias, la parte proporcional a los días regados. **(Claude)**
- Los precios por unidad de los cultivos de la Etapa 1 se reajustan para que el valor por parcela siga siendo parecido. **(Claude)**
- **En el futuro:** aspersores fabricables (no en esta etapa). **(autor)**

---

## 7. Parte 2: economía y granja

### 7.1 Estaciones y precios
- Cada estación tiene un tipo (minera, agrícola, industrial, comercial…). Lo que produce lo vende barato y lo que necesita lo compra caro. **(autor)**
- Se pueden **comprar mercancías** en una estación y venderlas en otra: aparece el oficio de comerciante. **(autor)**
- Los precios reaccionan a lo que compras y vendes, y se recuperan poco a poco en **2 o 3 días**. **(autor)**
- **Solo algunas** estaciones venden células (ver la tabla). **(autor)**
- **Solo conoces los precios de las estaciones que has visitado**, con el día en que los viste. Encrucijada vende rumores con precios de otros sistemas. **(autor la idea; Claude los rumores)**
- En la estación se ven flechas de tendencia de los precios y un libro de cuentas con lo ganado por día y por actividad. **(Claude, del informe)**

### 7.2 Peso de la granja
- Los productos mejor valorados son los cultivos y lo que se fabrica con ellos. La mayoría de las recetas llevan algo del huerto. **(autor)**
- Para que la granja no lo domine todo, da el **mayor valor por unidad**, pero con **volumen limitado** (parcelas y demanda que se satura). La minería, el comercio y los encargos tienen que seguir compensando. Se comprueba con una hoja de cálculo de ingresos por día de juego antes de fijar precios. **(Claude, del informe)**

### 7.3 Contenido nuevo
**Cultivos** (autor los nombres; Claude los números, provisionales)

| Cultivo | Días | Rebrota | Dónde se consigue la semilla |
|---|---|---|---|
| Trigo solar | 3 | No | Cuna Verde |
| Baya de escarcha | 4 | Sí, cada 2 días | Escarcha |
| Raíz de magma | 6 | No | Caldera |
| Flor de nebulosa | 7 | No | Velo Violeta |

**Minerales:** se suman cinco a los dos actuales (hierro y cristal). **(autor)**
- Cobre: Yunque y Brasa.
- Hielo: Escarcha.
- Titanio: Yunque.
- Ámbar estelar: Relicario. Es raro y lo pide la mejora de motor.
- Fluorita de vacío: Velo Violeta y Umbral.

**Recetas nuevas** (autor los nombres; Claude los ingredientes, provisionales)
- Pan estelar: 2 trigo solar → 1.
- Mermelada de escarcha: 3 bayas de escarcha + 1 hielo → 1.
- Aleación de titanio: 2 titanio + 1 hierro → 1.
- Circuitos: 2 cobre + 1 cristal → 1.
- Estofado de magma: 1 raíz de magma + 1 calabaza de vacío → 1.
- Perfume de nebulosa: 2 flores de nebulosa + 1 fluorita de vacío → 1. Es un producto de lujo.

**Mejora de motor:** amplía el alcance de salto. Se compra en estaciones industriales y pide aleación de titanio, circuitos y ámbar estelar, además de créditos. **(Claude)**

### 7.4 Calidad
- La cosecha tiene **calidad**, que pasa al producto fabricado y al precio de venta. **(autor)**
- Como el riego ya decide la cantidad (6.10), la calidad la sube el **abono**, que se echa en la parcela al plantar. **(Claude)**
- **Restos de cosecha:** cada cosecha da también 1 de restos. Abono = 3 restos + 1 hielo → 2 abono. El hielo viene de Escarcha, así que el abono pide viajar. **(Claude)**
- Tres niveles, normal, buena y excelente, con +0 %, +25 % y +50 % de precio. **(Claude)**

### 7.5 Comodidad en la granja
- **Acciones en bloque:** cosechar todo, replantar todo y regar todo lo que tengas a mano. **(autor)**
- **Panel de «listo»:** qué parcelas y máquinas están terminadas. **(autor)**

### 7.6 Añadidos tras comparar con otros juegos
Los aprobó el autor el 2026-12-14 («vamos con tu recomendación»). Los números son de Claude y provisionales.

**Estados de estación** (idea de Elite)
- Cada día, cada estación sin estado tiene un 10 % de probabilidad de entrar en uno, que dura de 3 a 5 días:
  - **Escasez de <grupo>:** paga un 60 % más por ese grupo.
  - **Excedente de <grupo>:** vende ese grupo un 40 % más barato.
- Grupos de mercancía: comida, minerales, piezas, lujo y energía. Cada objeto tiene su grupo en la ficha.
- Te enteras al llegar a la estación o por los rumores de Encrucijada. El mapa los muestra en los sistemas visitados, con el día en que lo supiste.
- Salen de la semilla de la partida y del día, así que se pueden reproducir en las pruebas.

**Frescos y elaborados** (idea de Star Citizen y Lightyear Frontier)
- Algunos cultivos son **frescos**: tras unos días desde la cosecha pierden un 10 % de su precio por día, con un mínimo del 40 %. Brote estelar 3 días, helecho de plasma 2, baya de escarcha 2 y flor de nebulosa 1. La calabaza, el trigo y la raíz de magma no caducan.
- Los productos de fábrica no caducan.
- Para no complicar el inventario, cada montón de un fresco guarda una «edad media»: al juntar unidades de días distintos, se promedia. Pasa igual en la bodega, en la mochila y en el almacén.
- La estación muestra el precio ya rebajado y un aviso («pasado: −30 %»).

**Mercancía exclusiva por sistema** (idea de los bienes raros de Elite)
- Cada sistema con estación vende una mercancía que solo se compra allí. Vale más cuanto más lejos la vendas: +10 % por año luz desde su origen, hasta un +100 %. Cada estación tiene 10 unidades al día.
- Propuesta de nombres (el autor puede cambiarlos): queso de algas (Cuna Verde), herramientas forjadas (Yunque), licor de hielo (Escarcha), especias de la Liga (Encrucijada), sal volcánica (Caldera), seda de nebulosa (Velo Violeta), reliquias de contrabando (Ceniza) y conserva del tío (Brasa).

**Semillas recuperadas** (idea de Albion)
- Al cosechar, hay un 10 % de probabilidad de recuperar 1 semilla, y un 40 % si la parcela tenía abono.

**Modos de fábrica** (idea del refinado de Star Citizen)
- **Normal:** como ahora.
- **Rápido:** la mitad de tiempo, pero la calidad baja un nivel.
- **Cuidadoso:** el doble de tiempo, y la calidad sube un nivel (como mucho, excelente).

**Arranque**
- La partida nueva empieza con **2 células** en la bodega, para poder hacer el primer viaje pronto.

**Ajustes al construirlo (2026-12-14)**
- Los precios finales salieron de la hoja de equilibrado y están explicados en [`docs/equilibrado.md`](../../equilibrado.md). Lo más importante: la célula baja de 260 a 150 créditos, porque viajar no compensaba.
- Cada estación vende una lista corta y propia. Lo que «produce» decide el precio, no el surtido.
- La calidad solo existe en comida, artículos de lujo y piezas. Las células, el abono, los restos y los minerales son siempre normales.
- Recomprar en una estación nunca sale más barato por haberle vendido antes.

**Hoja de equilibrado**
- Antes de fijar precios se hace una tabla de ingresos por día de juego de cada actividad (granja, minería, comercio, mercancía exclusiva) con un día bien jugado. Ninguna debe dar más del doble que otra.

---

## 8. Parte 3: encargos

Entran los tipos del 1 al 10. La escolta queda para una etapa posterior. **(autor)**

*Transporte*
1. **Carga:** llevar N unidades a otra estación antes de un plazo.
2. **Pasajeros:** llevar a alguien a otro sistema; llegar antes paga más.
3. **Mercancía fresca:** cultivos o comida que pierden valor con el tiempo; llegar tarde paga menos. Es la carga perecedera. **(autor)**
4. **Armas o carga ilegal:** paga mucho. Versión sencilla: al atracar puede haber un escaneo; si te pillan, multa y te quitan la carga. Lo completo (reputación por facción) sigue en la Etapa 5.

*Encargos*

5. **Pedido de suministro:** traer N de un producto fabricado en un plazo.
6. **Pedido grande de temporada:** mucho de un cultivo, varios días de plazo, buen pago.
7. **Traer mineral:** N unidades de un mineral concreto, a veces raro.
8. **Caza de piratas:** acabar con X piratas que acosan una zona.
9. **Recuperar carga perdida:** recoger una cápsula flotante en un punto del sistema.
10. **Explorar:** visitar un sistema nunca visto y volver con los datos.

- **Recompensas:** sobre todo créditos, y a veces semillas raras o recetas nuevas. **(autor)**
- **Cada encargo cuenta solo para sí mismo:** no se puede cumplir varios con el mismo esfuerzo (por ejemplo, los mismos piratas para dos encargos). Así no aparece un método que lo domine todo. **(Claude, del informe)**

---

## 9. Aplazado a etapas posteriores

- Abandonar la nave, viaje de pasajero y lanzadera alquilada: cuando haya varias naves. **(autor)**
- Escaneo de sistemas y registro de «descubierto por ti»: Etapa 3. **(autor)**
- Impulso arriesgado junto a estrellas inestables. **(autor)**
- Aspersores fabricables. **(autor)**
- Habilidad de pilotaje en el túnel de salto. **(autor)**
- Minería delicada de minerales raros (franja de potencia del láser) y cadenas de abastecimiento entre estaciones. **(autor)**
- Venta desde la base a precio reducido: descartada, porque quita razones para viajar. **(autor)**
- Escolta (encargo 11). **(autor)**
- Paso de las escenas de la Etapa 1 al estilo nuevo: tarea aparte. **(autor)**

## 10. Lo que queda a criterio del constructor

- Cómo se guardan internamente las fichas y la semilla, y cómo se monta la escena de sistema.
- Las teclas del mapa, del panel y de la sobrecarga, sin chocar con las actuales (`scripts/controls.gd`). Todas deben salir en el menú de controles (H).
- Todos los números marcados como provisionales: precios, tiempos, cantidades, alcance y distancias, siempre que se cumplan las reglas de las secciones 6 y 7.
- El aspecto del mapa galáctico y de los paneles, dentro de la guía de estilo.

## 11. Puntos abiertos

- Los nombres y el reparto de los diez sistemas son un borrador: el autor puede cambiarlos.
- La cantidad base de cosecha y los precios exactos se fijan con la hoja de cálculo de la parte 2.
- Que la calidad venga del abono es propuesta mía: el autor puede preferir otra fuente.
