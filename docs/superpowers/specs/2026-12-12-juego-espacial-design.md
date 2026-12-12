# Diseño: Juego espacial 3D (título provisional)

Fecha: 2026-12-12 · Motor: Godot 4.8 (GDScript) · Repositorio: Nacho131192/Juego-espacial-3d

---

## 1. Intención y porqué

Un proyecto personal para **aprender y disfrutar**, pero que **merezca la pena**: un juego de verdad, no un ejercicio.

La idea es mezclar tres sensaciones:

- **Exploración espacial** (inspiración: Elite Dangerous). Pilotar tu nave, la inmensidad y viajar a lo desconocido.
- **Un hogar que haces crecer** (inspiración: Stardew Valley). Cultivos, rutina diaria, personas con personalidad y ver tu base prosperar.
- **Aventura espacial** (inspiración: el tono de Star Wars). Alienígenas variados, mercados, contrabandistas, imperios.

Lo que engancha al autor es **construir** y **viajar para descubrir**: especies nuevas en planetas y civilizaciones con las que **comerciar, conquistar o someter**.

**El corazón del juego es el bucle de ir y volver:** sales de tu base a explorar, minar y comerciar, vuelves con lo encontrado, lo cultivas o lo fabricas, y eso te permite llegar más lejos.

Todo el contenido es **original**. Se toma el tono y el género de los juegos de referencia, nunca sus nombres, personajes, razas, naves, objetos ni estética concreta.

## 2. Objetivos, no-objetivos y anti-objetivos

**Objetivos**

- Que el bucle de ir y volver sea divertido ya en la versión más pequeña (Etapa 1).
- Que el juego sea **jugable al final de cada etapa**, nunca semanas roto a medias.
- Que el paso de piloto solitario a emperador se note en cómo juegas, no solo en los números.
- Que las decisiones morales (comerciar, conquistar, someter) tengan consecuencias reales en el mundo.
- Que añadir contenido (cultivos, especies, objetos, naves) sea rellenar fichas de datos, no programar.

**No-objetivos (no se hará)**

- Multijugador.
- Planetas completos sin cortes (aterrizaje fluido en cualquier punto).
- Vuelo realista newtoniano: el vuelo es **arcade**.
- Batallas de estrategia en tiempo real controlando flotas en directo.
- Monetización, logros de plataforma, consolas (de momento solo PC Windows).

**Anti-objetivos (cosas que harían fracasar el juego aunque "funcione")**

- Un espacio vacío donde viajar es esperar.
- Repetición tediosa: farmear lo mismo durante horas para avanzar.
- Una base que no importa o que se convierte en un menú de hoja de cálculo.
- Perder horas de progreso por morir.
- Un juego que nunca llega a ser jugable porque todo está a medias.
- Contenido que copie juegos existentes.

## 3. Restricciones

- Una sola persona aprendiendo, que construye con ayuda de Claude. El código lo escribe principalmente Claude, y el autor prueba en el editor.
- Godot 4.8, versión estándar (GDScript, no .NET). Física Jolt, renderizador Forward+.
- Sin artistas: **estilo low-poly colorido** con formas básicas y paquetes gratuitos de uso libre (CC0, por ejemplo Kenney o Quaternius). Los modelos deben poder sustituirse sin tocar código.
- PC con teclado y ratón. El mando queda para más adelante.
- Se parte del prototipo existente (vuelo libre, combate contra cazas, asteroides destructibles, HUD) y se reutiliza.
- El autor decide cuándo se sube a GitHub (no hay commits ni push automáticos).

## 4. Enfoques considerados (orden de construcción)

| Enfoque | Resumen | Por qué sí o no |
|---|---|---|
| A. Por capas, empezando por el espacio | Primero todo lo de la nave, después la base y luego el resto. | Aprovecha el prototipo, pero durante meses sería "un juego de naves más", sin lo que lo hace especial. |
| B. Por capas, empezando por la base | Primero personaje a pie, huerto y días; la nave después. | Lo acogedor aparece pronto, pero aparca el prototipo y la mitad espacial llega tarde. |
| **C. Primero el bucle de ir y volver en pequeño, luego ampliar** (**elegido**) | Etapa 1 = el juego completo en miniatura (un sistema solar, una base caminable con huerto y fábrica, una estación, minería, días y guardado). Después se amplía capa a capa. | Comprueba lo antes posible que **la mezcla** (lo único del juego) es divertida. Todo lo demás se construye encima. Contra: la Etapa 1 toca muchas piezas a la vez. |

Elegido por el autor: **C**.

## 5. Decisiones de diseño tomadas por el autor

1. **Género y tono:** mezcla de exploración espacial, hogar estilo Stardew y aventura espacial.
2. **Base:** cultivos para comerciar. Fábricas que producen objetos y a veces necesitan cultivos como ingrediente. Estación espacial propia. Contratar personal. Construir un imperio desde la nada.
3. **Caminar (opción B):** se camina con un personaje **en la base** y **en zonas de aterrizaje** de planetas, que se cargan como un nivel. En el espacio se pilota la nave. No hay planetas completos sin cortes.
4. **Conquista (mezcla de A y B):** al principio lo haces todo en persona (nave, escuadrón y misiones a pie). Con el imperio grande se desbloquea un **mapa estratégico** para enviar flotas que se resuelven por fuerza, equipo y experiencia. Las batallas importantes se pueden jugar en persona.
5. **Tiempo (opción A con ajuste):** días de unos 15–20 minutos reales con ciclo de día y noche. Se duerme en la base **o en la cama de la nave**. El personal cuida la base mientras viajas.
   **Guardado (opción A):** la partida se guarda **solo al dormir**, en la base o en la nave. Si sales del juego sin dormir, se pierde lo jugado desde la última vez que dormiste.
6. **Historia (B con arcos de C):** una historia principal ligera con final, que puede ignorarse y deja seguir jugando después, más muchos arcos pequeños (personal, civilizaciones, misterios).
7. **Orden de construcción:** enfoque C.

## 6. Propuestas de Claude aceptadas en la conversación

El autor dijo que no faltaba nada, y se tratan como aceptadas salvo que diga lo contrario:

- **Vuelo arcade** (como el prototipo), no simulación.
- **Semillas que vienen de explorar:** especies descubiertas en planetas dan semillas o muestras cultivables. Exploración y base se alimentan entre sí.
- **Cadenas de producción cortas y visibles:** cultivo → fábrica → producto (por ejemplo, un cultivo de energía se convierte en células de energía, el combustible del hipersalto).
- **Personal con personalidad** (nombre, especie, gustos, historia, relación) que además automatiza tareas.
- **Progresión en cuatro etapas narrativas:** piloto con nave vieja y huerto → estación propia → varias bases y flota → imperio.
- **Galaxia generada por código** (sistemas, planetas, flora y fauna) más **5–6 civilizaciones hechas a mano**.
- **Un solo jugador.**
- **Consecuencias morales sistémicas:** reputación por facción. El mundo reacciona (miedo, guerras, puertas que se abren o cierran), sin mensajes que juzguen.
- **Oficios:** minería con láser minero, comercio con precios por estación según oferta y demanda, piratería en los dos sentidos (tú como pirata y tú como víctima).
- **Enciclopedia galáctica:** escanear flora, fauna y civilizaciones. Descubrir da dinero (venta de datos), semillas y criaturas domesticables.
- **Primer contacto:** con una civilización nueva empiezas sin conocer su idioma ni sus costumbres. La interacción desbloquea la diplomacia.
- **Calendario con ciclos o estaciones:** cultivos de temporada, ferias y eventos (lluvias de meteoritos, migraciones de criaturas espaciales).
- **Agotamiento:** si no duermes, al acabar el día caes agotado y pierdes algo de dinero o energía.
- **Premisa:** heredas de un familiar desaparecido una base abandonada en un rincón olvidado y una nave vieja. Pistas de una civilización antigua desaparecida, con ruinas dispersas por la galaxia, que alguien más busca.
- **Naves mejorables** (motor, escudos, armas, bodega, escáner) y naves especializadas más tarde (minera, carguero, caza, exploradora).
- **Personaje:** se elige especie, aspecto y nombre. Tiene vida y energía. Sin árbol de habilidades: se progresa con naves, base y reputación.
- **Muerte:** despiertas en la base o en la última estación, pierdes la carga y pagas la reparación. Sin pérdida de progreso.
- **Tono:** colorido y con humor, con momentos oscuros si eliges la crueldad.
- **Técnica:** contenido en archivos de datos y guardado desde la Etapa 1.

---

## 7. El juego completo: sistemas

### 7.1 Vuelo y combate espacial

- Vuelo arcade de 6 grados de libertad. Controles actuales: W/S para el morro, A/D o flechas laterales para girar, ↑/↓ para acelerar y frenar, Q/E para el alabeo, Shift para el turbo y Espacio o clic para disparar.
- Armas intercambiables: láser de combate y láser minero (más adelante misiles y torretas).
- Escudo, que se recarga, y casco, que necesita reparación.
- Combate contra piratas, cazas de facciones y criaturas espaciales.
- Más adelante, escuadrón de alas aliadas con órdenes simples (atacar mi objetivo, defenderme, volver).

### 7.2 Viaje

- **Dentro de un sistema:** vuelo normal más un "supercrucero" para cruzar distancias largas, que se interrumpe cerca de objetos.
- **Entre sistemas:** hipersalto desde el mapa galáctico. Consume **células de energía**, un producto de tu fábrica.
- **Aterrizaje y atraque:** al acercarte a tu base, a una estación o a una zona de aterrizaje aparece "Pulsa F para atracar o aterrizar". Una secuencia corta de descenso y fundido lleva a la escena a pie.

### 7.3 Minería

- El láser minero rompe asteroides en fragmentos. Un recolector magnético los atrae a la bodega, que tiene capacidad limitada.
- Minerales comunes en zonas tranquilas y raros en zonas peligrosas (piratas, radiación, campos densos).
- Refinado en la base (fábrica) para convertirlos en materiales.

### 7.4 Comercio y economía

- Cada estación tiene productos que produce (precio bajo) y que necesita (precio alto). Los precios varían a diario y reaccionan a lo que vendes (si inundas un mercado, baja).
- Moneda: **créditos**.
- Contrabando: mercancías ilegales en ciertas facciones, con escaneos al atracar.
- Contratos: entregas, transportes y encargos de las estaciones.

### 7.5 Base, cultivos y fábricas

- **A pie**, con cámara en tercera persona.
- **Huerto:** parcelas en cuadrícula. Se planta, se riega a diario (sin riego no crece) y se cosecha. Hay cultivos de una cosecha y cultivos que rebrotan. Los de temporada solo crecen en su ciclo.
- **Fábricas:** máquinas con recetas (entrada → salida, con tiempo en horas de juego). Algunas recetas mezclan cultivos y minerales.
- **Almacén** compartido de la base y **cama** para dormir y guardar.
- **Construcción:** colocar módulos (huerto, fábrica, almacén, alojamientos, defensas, plataforma de atraque) en la base. Más adelante, estación espacial modular en órbita.

### 7.6 Tiempo y calendario

- Día de unos 15–20 minutos reales (ajustable). Ciclo visual de día y noche en la base.
- Dormir (en la cama de la base o en la de la nave) avanza al día siguiente, aplica el crecimiento y la producción, y **guarda la partida**. Es el único momento en que se guarda.
- El reloj corre siempre: a pie, en el espacio y en el menú de la estación.
- Si llegas al final del día sin dormir: agotamiento y penalización ligera.
- Calendario de ciclos con cultivos de temporada, ferias y eventos.

### 7.7 Personal

- Se contrata en estaciones y asentamientos. Cada persona tiene nombre, especie, personalidad, gustos, historia y nivel de relación contigo.
- Puestos: granjero, operario de fábrica, mecánico, guardia, piloto de escolta y capitán de flota (imperio).
- Cobra un sueldo diario. Con buena relación rinde más y desbloquea su arco personal. Con mala relación rinde menos o se va.
- Cuida la base mientras viajas.

### 7.8 Exploración, planetas y enciclopedia

- Galaxia generada con una semilla: sistemas con estrellas, planetas, lunas, cinturones y anomalías.
- Desde órbita, el escáner muestra las zonas de aterrizaje interesantes.
- **Zonas de aterrizaje:** escenas a pie generadas según el tipo de planeta (bioma, gravedad, peligro), con flora y fauna generadas por reglas (combinando partes, colores y comportamientos).
- **Escáner de mano:** registra especies en la **enciclopedia galáctica** con un porcentaje de descubrimiento.
- Recompensas: venta de datos, semillas o muestras para la base, criaturas domesticables o criables y ruinas de la civilización antigua (historia).

### 7.9 Civilizaciones, diplomacia y reputación

- **5–6 civilizaciones hechas a mano**, cada una con cultura, aspecto, productos, qué valoran, qué temen y su tecnología.
- **Primer contacto:** al principio no hay idioma común, y el entendimiento sube con interacciones (comercio, regalos, misiones, estudio).
- **Reputación** por facción (cada civilización, piratas, gremio mercante).
- Opciones con cada civilización: comerciar, aliarse, hacer misiones, extorsionar, atacar, conquistar.
- **Tras conquistar:** anexionar (territorio y población propios, con riesgo de rebelión), vasallaje (te paga tributo y conserva autonomía) o someter (máximo beneficio, reputación desplomada con el resto, rebeliones y coaliciones en tu contra).

### 7.10 Piratería

- **Tú como pirata:** interceptar cargueros, inutilizarlos, abordar y robar la carga. Tiene recompensa por tu cabeza, estaciones que te cierran las puertas y cazarrecompensas que te persiguen.
- **Tú como víctima:** piratas que atacan tus rutas y tu base. Escoltas, defensas y patrullas.
- Facción pirata con bases propias. Puedes ganar reputación con ella.

### 7.11 Imperio

- Se desbloquea al tener varias bases o territorio.
- **Mapa estratégico** de la galaxia: sistemas controlados, influencia y rutas.
- **Flotas:** se construyen en astilleros, se asignan capitanes de tu personal y se envían a sistemas. Las batallas se resuelven por fuerza, equipo, experiencia y algo de azar. Las importantes se pueden jugar en persona.
- Economía imperial: impuestos, tributos, mantenimiento y estabilidad.

### 7.12 Historia y arcos

- **Historia principal** de 8–10 hitos con final. Va de la base heredada a la civilización antigua y la amenaza que también la busca. Se puede ignorar y el juego continúa tras el final.
- **Arcos pequeños:** cada miembro del personal, cada civilización y misterios ligados a planetas concretos.

### 7.13 Personaje, muerte y progresión

- Creación de personaje al empezar (especie, aspecto, nombre).
- Vida y energía, que se gasta trabajando a pie y se recupera durmiendo o comiendo.
- La progresión viene de las naves, la base, el personal, la reputación y el territorio.
- Muerte: despiertas en la base o en la última estación, pierdes la carga y pagas la reparación.

---

## 8. Hoja de ruta por etapas

Cada etapa termina con el juego **jugable**. La historia principal avanza en paralelo: cada etapa añade los hitos que su contenido permite.

| Etapa | Nombre | Qué añade |
|---|---|---|
| **1** | **El bucle central** | Ver sección 9 (detalle completo). |
| 2 | La galaxia | Mapa galáctico generado, hipersalto con células de energía, varias estaciones con economía de oferta y demanda, contratos, más minerales, supercrucero y mejoras de nave. |
| 3 | Planetas y descubrimiento | Zonas de aterrizaje a pie, flora y fauna generadas, escáner, enciclopedia, semillas de especies descubiertas y ruinas (hitos de historia). |
| 4 | El hogar crece | Construcción modular de la base, más fábricas y recetas, contratación de personal con personalidad y automatización, calendario de ciclos y eventos, estación espacial propia. |
| 5 | Civilizaciones | 5–6 civilizaciones a mano, primer contacto, diplomacia, reputación por facción, contrabando y escuadrón aliado. |
| 6 | Piratería | Ser pirata (abordaje, recompensas, cazarrecompensas), piratas contra tus rutas y tu base, defensas y facción pirata. |
| 7 | Imperio | Mapa estratégico, astilleros, flotas con capitanes, conquista con sus tres desenlaces y economía imperial. |
| 8 | Pulido y final | Cierre de la historia principal, música y sonido, menús y opciones, sustitución del arte provisional, equilibrado y soporte de mando. |

## 9. Etapa 1 en detalle: el bucle central

**Objetivo:** comprobar que "salgo a minar, vuelvo, cultivo, fabrico, vendo y mejoro" es divertido.

**Criterio de terminado:** una persona puede empezar una partida nueva, jugar tres días seguidos completando el bucle entero al menos una vez, dormir, salir del juego y continuar la partida exactamente donde la dejó.

### 9.1 Contenido

- **Un sistema solar** con una estrella, el planetoide de tu base, una estación comercial, un cinturón de asteroides y una zona peligrosa con piratas (los cazas del prototipo pasan a ser piratas) y minerales raros.
- **La base** (escena a pie, pequeña):
  - Plataforma de aterrizaje.
  - Habitáculo con cama.
  - Huerto de unas 12–20 parcelas.
  - Una fábrica.
  - Un almacén.
- **3 cultivos** de ejemplo (nombres provisionales):
  - Brote estelar: 2 días, una cosecha.
  - Calabaza de vacío: 4 días, una cosecha, más valiosa.
  - Helecho de plasma: 5 días, rebrota.
- **2 minerales:** hierro (común) y cristal (raro, en la zona peligrosa).
- **1 fábrica** con 2–3 recetas. Por ejemplo:
  - Hierro → placas de metal.
  - Helecho de plasma + cristal → célula de energía (producto caro).
  - Calabaza de vacío → conserva espacial.
- **La estación comercial:** menú de compraventa (sin caminar dentro de la estación en esta etapa). Vende semillas y 2–3 mejoras de nave (bodega mayor, láser minero mejorado, escudo). Precios fijos con pequeña variación diaria.
- **Hito 1 de la historia:** introducción. Llegas a la base heredada y encuentras un mensaje del familiar. La base está **parcialmente** deteriorada: la plataforma, la cama, la fábrica y 6 parcelas funcionan desde el principio. Repararla con unas 10 placas de metal (hierro minado → fábrica) desbloquea el resto del huerto y un almacén mayor. Empiezas con algunas semillas y unos pocos créditos, así que nunca hay bloqueo.

### 9.2 Sistemas que hay que construir

- **Cambio de escenas** con fundido: espacio ↔ base (aterrizar y despegar) y espacio ↔ menú de estación (atracar y desatracar).
- **Personaje a pie** en tercera persona: andar, correr, interactuar (tecla E) con parcelas, máquinas, almacén, cama y nave.
- **Herramientas a pie:** azada, regadera y semillas. Se seleccionan con números o rueda del ratón.
- **Huerto:** estados por parcela (vacía, labrada, plantada, regada) con crecimiento diario.
- **Fábrica:** se carga la entrada, se procesa durante X horas de juego y se recoge la salida.
- **Inventarios:** mochila del personaje, bodega de la nave y almacén de la base. Se transfieren objetos entre ellos (pantalla de inventario doble).
- **Minería en la nave:** cambio entre láser de combate y láser minero, fragmentos de mineral recogibles y capacidad de bodega.
- **Tiempo:** reloj del día con HUD, ciclo de luz en la base, dormir, agotamiento y paso de día (crecimiento, fábricas, precios).
- **Economía básica:** créditos y precios por objeto en la estación.
- **Vida, escudo y muerte de la nave** con las reglas de la sección 7.13.
- **Dormir en la nave:** acción disponible en el espacio cuando no hay enemigos cerca. Igual que la cama de la base: pasa el día y guarda.
- **Guardado y carga:** se guarda solo al dormir (base o nave). Menú principal con "Nueva partida" (pide solo un nombre) y "Continuar". Una sola ranura de guardado.
- **Datos de contenido:** objetos, cultivos, recetas y mejoras definidos como fichas de datos.

### 9.3 Reutilización del prototipo

Se conservan la nave del jugador (vuelo, cámara, disparo), los cazas enemigos (que pasan a ser piratas), los asteroides (que pasan a ser minables y sueltan fragmentos), las balas, las explosiones y el HUD con sus marcadores. Desaparecen las oleadas infinitas: los piratas patrullan la zona peligrosa.

---

## 10. Decisiones técnicas (tomadas por Claude)

- **Godot 4.8 + GDScript**, ampliando el proyecto actual.
- **Contenido como Resources de Godot** (`.tres`), con clases de datos (objeto, cultivo, receta, mejora…) editables desde el Inspector. Añadir un cultivo es crear una ficha nueva.
- **Estado global en autoloads:** estado de partida (créditos, inventarios, día, banderas de historia), gestor de tiempo, gestor de escenas y gestor de guardado.
- **Guardado** en `user://` desde la Etapa 1. Cada sistema sabe serializarse.
- **Arte provisional** con formas básicas y paquetes CC0. Los modelos van en escenas propias para poder sustituirlos.
- Física Jolt con interpolación física activada (ya configurado).

## 11. Lo que queda a criterio del constructor

- Formato exacto del archivo de guardado y organización de carpetas.
- Nombres definitivos de los cultivos, minerales y productos de la Etapa 1, y sus números (precios, tiempos, capacidades), mientras el bucle sea equilibrado: un día bien jugado debe dar para algo útil.
- Diseño visual del HUD y de los menús.
- Control exacto del personaje a pie y de la cámara en tercera persona.
- Cómo se generan internamente la galaxia, la flora y la fauna en etapas posteriores. Se diseñará en detalle al llegar a cada etapa.
- Las etapas 2–8 tendrán cada una su propio diseño detallado antes de construirse. Este documento fija su alcance, no su detalle.

## 12. Decisiones cerradas tras la revisión

Las tomó **el autor**:

- **Guardado solo al dormir** (opción A), en la base o en la nave. Ambas camas existen ya en la Etapa 1.

Las tomó **Claude**, y el autor puede cambiarlas:

- **Arranque sin bloqueos:** la base empieza dañada a medias (ver 9.1). La reparación es la primera misión y amplía la base, pero no bloquea nada básico.
- **El reloj corre siempre,** también en el espacio y en el menú de la estación.
- **Agotamiento lejos de casa:** si el día acaba sin dormir, caes dormido donde estés (en la nave si estás en el espacio) y despiertas al día siguiente allí mismo. Pierdes un 5 % de tus créditos (con un máximo), y eso cuenta como dormir, así que también guarda.
- **Muerte en la Etapa 1:** despiertas en tu base (la estación es solo un menú en esta etapa), pierdes la carga de la bodega y pagas la reparación del casco. Si no te llega, pagas lo que tengas y nunca quedas en negativo. La muerte no guarda: el estado continúa en la sesión y se guarda al siguiente sueño.
- **Energía del personaje:** fuera de la Etapa 1. El límite lo pone la duración del día. La energía llega en la Etapa 4. La conserva espacial de la Etapa 1 solo sirve para vender.
- **Creación de personaje:** en la Etapa 1 solo se elige el nombre, con un avatar fijo provisional. La creación completa (especie y aspecto) llega en la Etapa 4.
- **Saturación del mercado desde la Etapa 1:** cada unidad que vendes de un producto baja un poco su precio ese día, y se recupera al día siguiente. Así un solo producto caro no domina el bucle.
- **Escala del sistema solar en la Etapa 1:** una sola escena continua de escala arcade compacta, en la que entre base, cinturón, zona peligrosa y estación hay entre 1 y 2 minutos de vuelo. En la Etapa 2 cada sistema será su propia escena con supercrucero, y entonces se decidirá si hace falta un "origen flotante" para distancias grandes.
