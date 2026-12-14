# Diseño: Etapa 2, parte 3. Encargos

Fecha: 2026-12-14 · Estado: **borrador, pendiente de aprobación del autor.**

Se lee junto al [diseño de la Etapa 2](2026-12-13-etapa-2-galaxia-design.md) (apartado 8, que fija los diez tipos), el [diseño general](2026-12-12-juego-espacial-design.md), la [guía de estilo](2026-12-14-guia-de-estilo.md) y la [hoja de equilibrado](../../equilibrado.md).

Cada punto lleva quién lo decidió: **(autor)**, o **(Claude)** si es propuesta mía que el autor puede cambiar. Lo que el autor aceptó de una propuesta mía va como **(autor)**.

## 1. Intención

Dar a cada viaje un **motivo concreto**, además del comercio: «llevo esto a Yunque antes del día 12», «necesitan 6 panes estelares», «hay piratas acosando Caldera». Los encargos tienen que tirar del jugador hacia los diez sistemas y **dar más valor a lo que sale de la granja y la fábrica**, sin sustituir al comercio ni a la minería.

La prueba de que funciona: al mirar el tablón por la mañana, el jugador piensa «si acepto este de pan y aquel de transporte a Yunque, el viaje me sale redondo».

Con esta parte termina la Etapa 2.

## 2. Objetivos, no objetivos y antiobjetivos

**Objetivos**
- Los diez tipos de encargo del apartado 8 del diseño de la Etapa 2. **(autor)**
- Ofertas distintas en cada estación según su tipo, renovadas cada día.
- Un diario donde ver los encargos activos, su destino y su plazo.
- El módulo de pasaje, para poder llevar pasajeros. **(autor)**

**No objetivos**
- Escolta (encargo 11). **(autor, Etapa 2)**
- Reputación por facción: la carga ilegal se queda en su versión sencilla. **(autor, Etapa 2)**
- Tener varias naves, y por tanto la nave de pasaje: llegará cuando haya varias naves. **(autor)**
- Encargos encadenados o con historia: los hitos de la historia van aparte.

**Antiobjetivos** (aunque funcione, sería un fracaso si…)
- …los encargos dan tanto dinero que ya no merece la pena cultivar, minar ni comerciar, o tan poco que nadie los coge.
- …hay que apuntar fuera del juego qué se aceptó, adónde va y para cuándo.
- …un encargo deja al jugador atascado (por ejemplo, sin hueco en la bodega para nada más).
- …un mismo esfuerzo cumple varios encargos a la vez.

## 3. Restricciones

- Godot 4.8 y GDScript, ampliando el proyecto actual. Las pruebas automáticas siguen pasando (`godot --headless --path . -s res://tests/test_runner.gd`).
- **Las partidas guardadas anteriores deben cargar**, sin encargos.
- Se guarda solo al dormir. **(autor, Etapa 1)**
- Todo lo nuevo sigue la guía de estilo. Los nombres de la interfaz, en español.
- Cada entrega termina con el juego jugable. **(autor)**

## 4. Enfoques considerados

- **A. Todo en fichas de datos.** Cada tipo descrito en un archivo. Se descarta: los tipos se comportan muy distinto (contar piratas, recoger una cápsula, escanear al atracar) y habría que inventar un pequeño lenguaje para describirlo.
- **B. Todo en código.** Se descarta: ajustar pagos y plazos obligaría a tocar código cada vez.
- **C. Elegido (Claude): el comportamiento de cada tipo en código y los números en una tabla.** Pagos, plazos, cantidades y probabilidades viven en un único archivo de datos, como ya pasa con cultivos, objetos y recetas. Así el equilibrado se hace sin tocar la lógica.

## 5. Reglas generales

### 5.1 Ofertas
- Cada estación ofrece **de 3 a 5 encargos**, según su tipo (tabla 7.1). Las ofertas se renuevan al empezar cada día y salen de la semilla de la partida y del día, así que se pueden reproducir en las pruebas. **(Claude)**
- Una oferta que no aceptas desaparece al día siguiente.
- Las ofertas **no dependen de la nave que tengas**: salen solo de la semilla y el día. Puede aparecer un encargo que tu nave todavía no puede hacer; se ve, pero no se acepta hasta cumplir sus requisitos (5.2 bis). **(autor)**
- Lo pedido siempre existe en el juego y el destino siempre se puede alcanzar con alguna nave del juego. No se ofrece explorar si ya visitaste todos los sistemas. **(Claude)**
- **Los pedidos no piden lo que vende la propia estación que los ofrece.** Sí pueden pedir algo que se compra en otro sistema: ir a buscarlo es comerciar, y el pago se calcula para que compense el viaje sin dar ganancia segura por comprar y entregar en el mismo sitio. **(Claude)**

### 5.2 Dónde se ven y se aceptan
- **En cada estación**, en una pestaña nueva **Encargos**, junto a Vender, Comprar y Taller. **(autor)**
- **En la base**, en un **tablón de encargos** junto a la consola de reparación, con las ofertas de la estación del sistema en el que está la base (hoy, Ojo de Ámbar en Brasa). **(autor)** Desde el tablón también se aceptan. La carga del encargo va a la bodega de la nave, que está aterrizada al lado. **(Claude)**
- Los encargos se entregan en la estación de destino, desde la misma pestaña. El tablón de la base no sirve para entregar. **(Claude)**

### 5.2 bis Requisitos de nave **(autor)**
- Cualquier nave puede hacer cualquier encargo **si cumple los requisitos de su tipo**. Hoy solo tienes una nave; cuando haya varias, la regla sirve igual.
- Cada oferta muestra sus requisitos y si tu nave los cumple (en verde o en rojo). Si falta alguno, el botón de aceptar se desactiva y dice cuál: «Necesitas 2 plazas de pasajero libres».
- Requisitos por tipo **(Claude)**:

| Requisito | Tipos que lo piden | Cómo se cumple hoy |
|---|---|---|
| **Hueco en la bodega** para la carga del encargo | Carga, mercancía fresca, ilegal, recuperar carga (1 hueco para la cápsula) | Vaciar la bodega o la Bodega ampliada |
| **Plazas de pasajero libres** | Pasajeros | Módulo de pasaje (en el futuro, nave de pasaje) |
| **Alcance de salto**: el salto más largo de la ruta más corta hasta el destino, con la bodega vacía | Todos los que llevan a otro sistema (transporte, explorar, caza de piratas en otro sistema) | Motor de salto mejorado |
| **Casco mínimo** (provisional: 150) en sistemas de peligro alto (Ceniza y Umbral) | Caza de piratas, recuperar carga y explorar en esos sistemas | Casco reforzado |

- Los requisitos se comprueban **al aceptar**. Si después cambias algo (por ejemplo, desmontas el módulo con pasajeros a bordo), el juego no te deja hacerlo mientras el encargo siga activo. **(Claude)**
- Aviso: el alcance real baja con la carga (hasta un 30 % con la bodega llena), así que cumplir el requisito con la bodega vacía no garantiza el salto con la bodega llena. La oferta lo recuerda cuando vas justo. **(Claude)**

### 5.3 Límite
- Como mucho **3 encargos activos** a la vez. **(autor)**
- Con 3 activos, el botón de aceptar se desactiva y lo explica: «Ya tienes 3 encargos. Termina o abandona uno.» **(Claude)**

### 5.4 Plazo
- Cada encargo tiene un plazo en días de juego: vence **al terminar** el día indicado. **(Claude)**
- El plazo se ve siempre como «quedan N días» y como día del calendario.
- Un día antes del vencimiento sale un aviso al despertar. **(Claude)**

### 5.5 Fallo y abandono
- Si vence el plazo sin cumplirlo, el encargo falla: **se pierde el pago y se retira la carga del encargo** (la mercancía que te dio la estación, la cápsula o los pasajeros). **(autor)**
- En los pedidos que se cumplen con tu propia mercancía (suministro, temporada, mineral) no hay carga que retirar: solo se pierde el pago y lo que lleves sigue siendo tuyo. **(autor)**
- **Abandonar** un encargo desde el diario equivale a fallarlo, pero al momento. Pide confirmación. **(Claude)**
- **Si destruyen tu nave**, fallan los encargos que llevaban carga o pasajeros en ella. Los demás siguen con su plazo. **(Claude)**
- No hay más castigo: la reputación llega en la Etapa 5. **(autor)**

### 5.6 Carga del encargo
- La mercancía de un encargo de transporte se carga en la **bodega** de la nave y ocupa sitio como cualquier otra. **(Claude)**
- **No se puede vender, tirar ni sacar de la nave** (no pasa al almacén ni a la mochila). Así no se puede perder sin querer ni usar para otra cosa. **(Claude)**
- Si no cabe en la bodega, no se puede aceptar el encargo; el botón lo dice. **(Claude)**
- En la bodega se ve con su nombre y el del destino: «Cajas de repuestos (para Taller Yunque)».

### 5.7 Recompensas
- Sobre todo **créditos**. A veces, además, **semillas raras** u otros objetos. **(autor)**
- **Recetas nuevas** como recompensa: ver 6.3. **(autor la idea; Claude la forma)**
- **Cada encargo cuenta solo para sí mismo**: el mismo esfuerzo no cumple dos encargos. **(autor, Etapa 2)**
- Si tienes deuda de remolque, el pago la descuenta primero, igual que las ventas. **(Claude)**

### 5.8 Equilibrado
- Los pagos salen de una fórmula por tipo (distancia en saltos, cantidad y valor de lo pedido) con números en la tabla de datos. Se fijan con la hoja de equilibrado (`docs/equilibrado.md`), añadiendo una fila «encargos» con un día bien jugado. **(Claude)**
- Regla: hacer encargos no debe dar más del doble por día que la mejor de las otras actividades, ni menos de la mitad. **(Claude, la misma regla de la parte 2)**
- Todos los números de este documento son provisionales hasta pasar por la hoja.

## 6. Interfaz

### 6.1 Pestaña Encargos (estación) y tablón (base)
- Lista de ofertas. Cada fila: tipo, qué hay que hacer, destino, plazo y pago. **(Claude)**
- Al elegir una, se ven los detalles y el botón **Aceptar** (desactivado con explicación si no se puede).
- Debajo, **Para entregar aquí**: tus encargos activos que se cumplen en esta estación, con el botón **Entregar** (desactivado con explicación si aún no se cumple: «Te faltan 2 panes estelares»).
- El tablón de la base es la misma pantalla, sin la parte de entregar.

### 6.2 Diario de encargos
- Se abre con la tecla **B** («bitácora») en el espacio y en la base, y sale en la ayuda de controles (H). La J ya es el supercrucero. **(Claude)**
- Muestra los encargos activos: qué hay que hacer, destino, días que quedan, pago y avance («3 / 5 piratas»).
- Desde aquí se **abandona** un encargo (con confirmación) y se **marca el destino**: el sistema queda señalado en el mapa galáctico y, dentro del sistema, el punto (estación, cápsula o zona de piratas) sale como destino del supercrucero. **(Claude)**

### 6.3 Avisos y mapa
- Avisos en pantalla: encargo aceptado, cumplido (con el pago), fallido y «vence mañana». **(Claude)**
- El mapa galáctico marca los sistemas de destino de tus encargos activos. **(Claude)**
- **Recetas como recompensa:** hoy todas las recetas se conocen desde el principio. Propongo dos recetas nuevas que empiezan desconocidas y solo se aprenden como recompensa de encargo (por ejemplo, en pedidos de suministro), con un registro de «recetas conocidas» en la partida. Si el autor prefiere no complicarlo, se quita sin afectar a lo demás. **(Claude)**

## 7. Los diez tipos

### 7.1 Qué ofrece cada estación (Claude)

| Estación | Sistema | Tipos que más ofrece |
|---|---|---|
| Ojo de Ámbar | Brasa | Carga, suministro, caza de piratas, recuperar carga |
| Granero Cuna Verde | Cuna Verde | Temporada, mercancía fresca, carga |
| Taller Yunque | Yunque | Mineral, suministro, caza de piratas |
| Invernadero Albor | Escarcha | Explorar, suministro, mercancía fresca |
| Mercado de la Encrucijada | Encrucijada | Todos menos ilegal; más ofertas (5) |
| Puerto Vado | Encrucijada | Pasajeros, carga |
| Puesto Calima | Caldera | Mineral, caza de piratas, recuperar carga |
| Refugio Lila | Velo Violeta | Ilegal, pasajeros, explorar |
| Bastión Ceniza | Ceniza | Ilegal, recuperar carga |

### 7.2 Transporte (se entregan en otra estación)

**1. Carga** **(autor)**
- Llevar N unidades de una mercancía de encargo a otra estación antes del plazo.
- La estación te da la carga al aceptar.
- Pago según saltos y cantidad. Provisional: de 2 a 3 días de plazo por salto.

**2. Pasajeros** **(autor)**
- Llevar de 1 a 4 personas a otra estación. **Necesita el módulo de pasaje** (7.4) con plazas libres. **(autor)**
- Llegar antes paga más: +10 % por cada día de antelación sobre el plazo, hasta +30 %. **(Claude)**
- Si falla, los pasajeros bajan en la siguiente estación en la que atraques. **(Claude)**

**3. Mercancía fresca** **(autor)**
- Como la carga: **la estación te da un cultivo fresco** y es carga del encargo (no se vende y se retira si falla). **(Claude)**
- Plazos más cortos que en la carga normal: provisional, 1 o 2 días por salto. Paga más que una carga del mismo tamaño. **(Claude)**
- Llegar tarde paga menos en vez de fallar al momento: cada día de retraso, −20 % del pago. Al tercer día de retraso, falla. El pago depende solo del retraso, no de la caducidad del montón, para que se entienda sin hacer cuentas. **(Claude)**

**4. Armas o carga ilegal** **(autor)**
- Paga mucho. Lo ofrecen el Refugio Lila y el Bastión Ceniza. **(Claude)**
- **El destino puede ser cualquier estación**: en las legales se entrega a un **contacto**. **(autor)**
- Al atracar en una estación **legal** (comercial, agrícola, industrial, científica o minera) llevando carga ilegal, **también en la de destino**, hay una probabilidad de escaneo (provisional: 30 %). Si te pillan: **multa** (provisional: la mitad del pago) y te **requisan** la carga, así que el encargo falla. **(autor la regla; Claude los números)**
- En estaciones independientes y piratas no hay escaneo.
- Solo se escanea la **carga de los encargos**. Las Reliquias de contrabando que se compran en Ceniza no cuentan, de momento. **(autor)**
- El encargo avisa al aceptarlo: «Si atracas en una estación legal, pueden escanearte».

### 7.3 Pedidos y acciones (se entregan en la estación que los ofrece)

**5. Pedido de suministro** **(autor)**
- Traer N unidades de un **producto de fábrica** (pan estelar, circuitos, aleación…) antes del plazo.
- Se entrega con tu propia mercancía. La calidad no cuenta, pero una calidad mejor paga más (+25 % y +50 %, como en el mercado). **(Claude)**

**6. Pedido grande de temporada** **(autor)**
- Mucho de un **cultivo** (provisional: de 15 a 30 unidades), con varios días de plazo (de 5 a 8) y buen pago.
- Se puede entregar en varias veces; el encargo lleva la cuenta. **(Claude)**

**7. Traer mineral** **(autor)**
- N unidades de un mineral concreto, a veces raro (ámbar estelar, fluorita de vacío).
- Se entrega con tu propia mercancía, también en varias veces. **(Claude)**

**8. Caza de piratas** **(autor)**
- Acabar con X piratas en un sistema concreto antes del plazo. X nunca supera los piratas que hay en ese sistema. **(Claude)**
- Solo cuentan los piratas derribados **después de aceptar** el encargo y **en ese sistema**.
- Si tienes dos encargos de caza en el mismo sistema, cada pirata cuenta solo para uno: primero para el más antiguo. **(Claude, regla de 5.7)**
- Al llegar a X, se cobra en la estación que lo ofreció.

**9. Recuperar carga perdida** **(autor)**
- Una **cápsula** flota en un punto de un sistema. Sale marcada como destino del supercrucero.
- Se recoge acercándose a ella, como los fragmentos de mineral. Pasa a la bodega como carga del encargo y se entrega en la estación que lo ofreció.
- La cápsula es un **modelo nuevo** de alto detalle, en el estilo de la base. **(Claude)**
- Si te destruyen con la cápsula a bordo, falla (5.5).

**10. Explorar** **(autor)**
- Visitar un sistema que **nunca has visitado** y volver con los datos a la estación que lo ofreció.
- Cuenta al llegar al sistema por un salto. Solo se ofrece si quedan sistemas sin visitar. **(Claude)**
- Paga más cuanto más lejos esté el sistema.

### 7.4 Módulo de pasaje **(autor)**
- Mejora de nave que se compra en el **Taller** de las estaciones comerciales y de Encrucijada. **(Claude)**
- Da **4 plazas** de pasajero y resta **6 huecos de bodega** mientras está instalado (con la bodega de serie, 20 pasa a 14; con la ampliada, 40 pasa a 34). Esos huecos no cuentan como carga para el alcance de salto. **(Claude)**
- Se puede **desmontar** en el Taller para recuperar la bodega (sin devolver el dinero), y volver a montar gratis. No se puede desmontar con pasajeros a bordo. **(Claude)**
- Provisional: 900 créditos.
- Los pasajeros no ocupan bodega ni pesan para el alcance. **(Claude)**
- Cuando haya varias naves, la **nave de pasaje** tendrá plazas de serie. Los encargos piden «plazas libres», así que encajará sin cambios. **(autor)**

## 8. Reparto en dos entregas

Cada entrega termina con el juego jugable. **(Claude)**

1. **Núcleo y tipos de entregar.** Registro de encargos, generador de ofertas, requisitos de nave, guardado, pestaña Encargos, tablón de la base, diario (B), avisos, marcas en el mapa, **módulo de pasaje** y los tipos **carga, pasajeros, suministro, temporada, mineral y explorar**. **(autor: el módulo ya en esta entrega)**
2. **Tipos con mecánica propia.** Mercancía fresca, carga ilegal con escaneo, caza de piratas, recuperar carga con su cápsula y, si el autor lo aprueba, las recetas como recompensa.

## 9. Lo que queda a criterio del constructor

- Cómo se guardan internamente los encargos y cómo se generan, siempre que se cumplan las reglas.
- Los nombres de las mercancías de encargo («Cajas de repuestos», «Contenedor sellado»…) y de los pasajeros.
- La disposición de la pestaña, el tablón y el diario, dentro de la guía de estilo.
- Todos los números marcados como provisionales, tras pasar por la hoja de equilibrado.

## 10. Puntos abiertos

- Si se añaden las dos recetas que solo se aprenden por encargo (6.3).
- Los números finales de pagos y plazos.
