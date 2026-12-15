# Juego espacial 3D

Juego de naves en 3D hecho con **Godot 4.8**: exploras el espacio con tu nave
y vuelves a tu base a cultivar, fabricar y prosperar.

**Etapa 1, el bucle central:** heredas una base medio en ruinas. Minas hierro y
cristal en el espacio, cultivas en tu huerto, fabricas productos, los vendes en la
estación, mejoras tu nave y reparas la base. Los días duran 15 minutos y la partida
se guarda al dormir.

**Etapa 2, parte 1, galaxia y viaje:** diez sistemas estelares, cada uno con su
carácter. Saltas entre ellos desde el mapa galáctico gastando células de energía
(ocupan bodega, y con la bodega llena llegas menos lejos). Junto a las estrellas
amarillas, blancas y azules recargas células gratis, despacio. Dentro de cada sistema
viajas en supercrucero. Si te quedas sin células, puedes pedir un remolque (y quedar
a deber). Los cultivos crecen aunque no los riegues, pero dan menos cosecha.

**Etapa 2, parte 2, economía y granja:** cada estación tiene su mercado. Paga caro lo
que necesita y vende barato lo que produce, los precios reaccionan a lo que compras y
vendes, y a veces entra en escasez o excedente. Cada sistema vende una mercancía
exclusiva que vale más cuanto más lejos la lleves. Hay cultivos, minerales y recetas
nuevos que solo se consiguen viajando, y una mejora de motor para llegar más lejos.
En la granja, el abono sube la calidad de la cosecha, la calidad pasa a lo que fabricas
y al precio, algunos cultivos frescos pierden valor con los días y a veces recuperas
semillas al cosechar. La fábrica trabaja en modo normal, rápido o cuidadoso.
Las cifras de la economía están en [docs/equilibrado.md](docs/equilibrado.md).

**Naves, parte 1: módulos:** tu nave tiene huecos (herramientas, básicos e internos) con
módulos que compras, montas, desmontas, guardas y vendes en el Taller de las estaciones:
planta de energía, motores, motor de salto, escudo, bodega, blindaje, pasaje y láseres.
Todo gasta energía de la planta. El escudo para el daño y se recarga solo, y la tecla V
reparte la potencia entre motores y escudo. El panel de nave (I) muestra tu equipo en
vuelo. En la base esperan dos naves: el caza y la **Mula**, de carga y minería; al
despegar eliges con cuál sales, y cada una guarda su carga y su equipo.

## Cómo jugar

1. Descarga [Godot 4.8](https://godotengine.org/download) (versión normal, no .NET).
2. Abre Godot, pulsa **Importar** y elige el archivo `project.godot` de esta carpeta.
3. Pulsa **F5**.

## Controles

Pulsa **H** (o F1) en cualquier momento para ver en pantalla las teclas del sitio donde estás.

La **E** es la tecla de acción. Abajo en el centro hay una barra: eliges qué hacer con
**1 / 2 / 3** o con la rueda del ratón.

**En la nave** · barra: las herramientas montadas (en el caza, `1 Láser combate` · `2 Láser minero`) y `Dormir`

| Tecla | Acción |
|---|---|
| W / S | Acelerar / frenar |
| A / D | Inclinar la nave a izquierda / derecha |
| ↑ / ↓ | Subir / bajar el morro |
| ← / → | Girar |
| Shift | Turbo |
| V | Reparto de potencia: equilibrado / motores (más rápido) / escudo (recarga antes) |
| Espacio o clic | Disparar con el láser elegido |
| E | Aterrizar en la base / atracar en la estación. Con "Dormir" elegido, dormir (sin enemigos cerca) |
| Clic | Controlar con el ratón (Esc lo suelta) |
| N | Panel del sistema: destinos, estaciones y peligro; elige destino |
| I | Panel de nave: módulos, energía, escudo y carga |
| J | Supercrucero hacia el destino elegido (otra vez lo corta) |
| Shift en supercrucero | Sobrecarga: el doble de rápido, pero luego 10 s sin turbo ni disparo |
| M | Mapa galáctico: saltar a otro sistema o pedir remolque |

**A pie, en la base** · barra: `1 Azada` · `2 Regadera` · `3 Semillas` · `4 Abono`

| Tecla | Acción |
|---|---|
| WASD | Moverse (Shift para correr) |
| Espacio | Saltar |
| E | En la nave: elegir nave (caza o Mula) y despegar (E otra vez despega). Dormir, almacén, fábrica, consola; usar la herramienta o cosechar |
| 1 / 2 / 3 / 4 o rueda | Elegir en la barra (3 otra vez cambia de semilla) |
| F | En el huerto: cosechar todo lo listo o, si no hay nada listo, usar la herramienta en todas las parcelas |
| Clic izquierdo | También usa la herramienta sobre la parcela |
| TAB | Pasar objetos entre la mochila y la bodega de la nave |
| Botón derecho + arrastrar | Mover la cámara (también Z / C) |

## Plan de desarrollo

- **[Documento de diseño completo](docs/superpowers/specs/2026-12-12-juego-espacial-design.md):** la visión del juego, todos sus sistemas y la hoja de ruta.
- **[Plan de la Etapa 1](docs/superpowers/plans/2026-12-12-etapa-1-bucle-central.md):** las tareas con las que se construyó el bucle central.

| Etapa | Contenido | Estado |
|---|---|---|
| 1 | El bucle central: base, huerto, fábrica, minería, estación, días y guardado | ✅ Hecha |
| 2 | La galaxia: mapa galáctico, hipersalto, varias estaciones y economía | En marcha: galaxia, economía y naves (parte 1, módulos) hechas |
| 3 | Planetas y descubrimiento: aterrizar a pie, especies, enciclopedia | Pendiente |
| 4 | El hogar crece: construcción, personal, calendario y eventos | Pendiente |
| 5 | Civilizaciones: primer contacto, diplomacia y reputación | Pendiente |
| 6 | Piratería: ser pirata, recompensas y defensas | Pendiente |
| 7 | Imperio: mapa estratégico, flotas y conquista | Pendiente |
| 8 | Pulido y final: historia, música, menús y arte | Pendiente |

## Tests

```
godot --headless --path . -s res://tests/test_runner.gd
```

## Estructura

- `scenes/`: escenas (menú, espacio, base, estación, interfaces)
- `scripts/core/`: lógica del juego (inventario, reloj, huerto, fábrica, mercado)
- `scripts/autoload/`: estado de la partida, guardado y cambio de escenas
- `data/`: fichas de contenido (objetos, cultivos, recetas, mejoras)
- `ui/`: fuentes (Space Grotesk e Inter, licencia OFL), iconos y fondo del menú de la interfaz en estilo C
- `tests/`: tests automáticos
- `docs/`: documento de diseño y planes
