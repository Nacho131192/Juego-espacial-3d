# Diseño: Etapa 2, La galaxia (borrador)

Fecha: 2026-12-13 · Estado: **borrador en conversación.** Falta que el autor apruebe el reparto en partes y el enfoque de construcción (ver "Pendiente").

Se lee junto al [diseño general](2026-12-12-juego-espacial-design.md), secciones 7.2, 7.3, 7.4 y 8.

## Intención

Que viajar lejos merezca la pena: sitios nuevos, mejores precios y recursos que no hay en casa, sin que el espacio se convierta en esperar. El juego sigue siendo una **granja espacial**: la galaxia debe dar más valor a lo que sale del huerto y de la fábrica.

## Decisiones del autor

### Células de energía y viaje
- Las células de energía sirven para saltar y también se pueden vender. Cada jugador decide cuántas guarda y cuántas vende.
- **Saltos (opción B):** se puede saltar a cualquier sistema dentro de un alcance. El coste en células crece con la distancia. El alcance máximo depende del motor y se amplía con una mejora de nave.
- La galaxia tiene **entre 20 y 30 sistemas**, generada de nuevo en cada partida nueva.
- La base sigue estando en el sistema de inicio.

### Quedarse sin células lejos de casa
- **Remolque:** te lleva a la estación más cercana que venda células de energía. El precio, en créditos, depende de la distancia hasta esa estación.
- **Abandonar la nave:** se queda allí con su carga y puedes volver a recuperarla. Para volver: otra nave tuya, una nave alquilada que se vuelve sola cuando llegas a la tuya, o un viaje de pasajero. Los detalles y precios se deciden más adelante.

### Cada sistema
- Cada sistema es su propia escena. El guardado recuerda si estás en la base o en el espacio, y en qué sistema.
- **Al llegar:** apareces cerca de la estrella y del planeta más cercano a ella. Los demás planetas se ven a lo lejos, lejos de verdad. Cada sistema tiene sus cinturones de asteroides, anillos y zonas rocosas, distintos de un sistema a otro.
- **Panel del sistema** (propuesta aceptada): se abre con una tecla y muestra las estaciones con lo que compran y venden, los cinturones con sus minerales y si hay piratas. Los destinos se marcan en pantalla con su distancia.
- **Supercrucero** (propuesta aceptada): lleva rápido hacia un destino marcado y se corta solo al acercarse a algo.

### Mapa galáctico
Antes de saltar, cada sistema muestra **poca información, la básica**:
- cuántos planetas tiene y de qué tipos,
- si tiene cinturones de asteroides,
- qué minerales y recursos **pueden** encontrarse (posibles, no garantizados),
- si hay estaciones o bases y de quién.

El detalle se descubre al llegar.

### Economía
- Cada estación tiene un tipo (minera, agrícola, industrial, comercial…). Lo que produce lo vende barato y lo que necesita lo compra caro.
- Se pueden **comprar mercancías** en una estación y venderlas en otra: aparece el oficio de comerciante junto al de minero y granjero.
- Los precios reaccionan a lo que compras y vendes, y tardan **2 o 3 días** en recuperarse poco a poco.
- **Solo algunas** estaciones venden células de energía.
- **Peso de la granja:** los productos mejor valorados son los cultivos y lo que se fabrica con ellos. La mayoría de las recetas llevan ingredientes del huerto. Por eso entran **cultivos y recetas nuevos** ya en esta etapa.
- **Minerales:** más variedad. Algunos solo aparecen en 2 o 3 sistemas, y hay que viajar allí a por ellos.

### Encargos (contratos)
Entran del 1 al 10. La escolta queda para una etapa posterior.

*Transporte*
1. **Carga:** llevar N unidades a otra estación antes de un plazo.
2. **Pasajeros:** llevar a alguien a otro sistema; llegar antes paga más.
3. **Mercancía fresca:** cultivos o comida con plazo corto; llegar tarde paga menos.
4. **Armas o carga ilegal:** paga mucho. Versión sencilla: al atracar puede haber escaneo; si te pillan, multa y te quitan la carga. Lo completo (reputación por facción) sigue en la Etapa 5.

*Encargos*

5. **Pedido de suministro:** traer N de un producto fabricado en un plazo.
6. **Pedido grande de temporada:** mucho de un cultivo, varios días de plazo, buen pago.
7. **Traer mineral:** N unidades de un mineral concreto, a veces raro.
8. **Caza de piratas:** acabar con X piratas que acosan una zona.
9. **Recuperar carga perdida:** recoger una cápsula flotante en un punto del sistema.
10. **Explorar:** visitar un sistema nunca visto y volver con los datos.

*Recompensas* (propuesta): sobre todo créditos, y a veces semillas raras o recetas nuevas.

*Fuera de esta etapa:* 11. Escolta (necesita naves aliadas).

## Pendiente de decidir

1. **Reparto en partes**, cada una jugable al acabar (propuesta):
   1. Galaxia y viaje: mapa, hipersalto, escena por sistema, supercrucero, panel, guardado con sistema, remolque y abandonar la nave.
   2. Economía y granja: tipos de estación, mercancías, precios, minerales, cultivos y recetas nuevos, mejora de motor.
   3. Encargos: los 10 tipos.
2. **Enfoque de construcción de la galaxia:**
   - **A (recomendado):** todo generado a partir de una semilla y guardado en la partida; una sola escena de sistema que se monta con esos datos. El sistema de inicio es fijo (base, estación Ojo de Ámbar, cinturón y zona de piratas actuales).
   - B: sistemas hechos a mano uno a uno. Más cuidados, pero va contra la galaxia generada del diseño.
   - C: todo generado, también el inicio. Se pierde el sistema actual y la carta del tío deja de encajar.
3. Detalles del abandono de nave, nave alquilada y viaje de pasajero, y precios del remolque.
4. Qué cultivos, recetas y minerales nuevos concretos, y cuántos.

## Decisiones técnicas (Claude)

- Sistemas de unas decenas de kilómetros, recorridos con supercrucero. No hace falta "origen flotante".
