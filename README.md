# Juego espacial 3D

Juego de naves en 3D hecho con **Godot 4.8**: exploras el espacio con tu nave
y vuelves a tu base a cultivar, fabricar y prosperar.

**Etapa 1, el bucle central:** heredas una base medio en ruinas. Minas hierro y
cristal en el espacio, cultivas en tu huerto, fabricas productos, los vendes en la
estación, mejoras tu nave y reparas la base. Los días duran 15 minutos y la partida
se guarda al dormir.

## Cómo jugar

1. Descarga [Godot 4.8](https://godotengine.org/download) (versión normal, no .NET).
2. Abre Godot, pulsa **Importar** y elige el archivo `project.godot` de esta carpeta.
3. Pulsa **F5**.

## Controles

Pulsa **H** (o F1) en cualquier momento para ver en pantalla las teclas del sitio donde estás.

**En la nave**

| Tecla | Acción |
|---|---|
| W / S | Subir / bajar el morro |
| A / D o ← / → | Girar |
| ↑ / ↓ | Acelerar / frenar |
| Q / E | Alabeo |
| Espacio o clic | Disparar |
| R | Cambiar entre láser de combate y láser minero |
| Shift | Turbo |
| F | Aterrizar en la base / atracar en la estación |
| B | Dormir en la nave (sin enemigos cerca) |
| Clic | Controlar con el ratón (Esc lo suelta) |

**A pie, en la base**

| Tecla | Acción |
|---|---|
| WASD | Moverse (Shift para correr) |
| F | Usar (cama, nave, almacén, fábrica, consola, cosechar) |
| 1 / 2 / 3 | Azada / regadera / semillas (pulsa 3 otra vez para cambiar de semilla) |
| Clic izquierdo | Usar la herramienta sobre la parcela |
| TAB | Pasar objetos entre la mochila y la bodega de la nave |
| Q / E o clic derecho + ratón | Girar la cámara |

## Plan de desarrollo

- **[Documento de diseño completo](docs/superpowers/specs/2026-12-12-juego-espacial-design.md):** la visión del juego, todos sus sistemas y la hoja de ruta.
- **[Plan de la Etapa 1](docs/superpowers/plans/2026-12-12-etapa-1-bucle-central.md):** las tareas con las que se construyó el bucle central.

| Etapa | Contenido | Estado |
|---|---|---|
| 1 | El bucle central: base, huerto, fábrica, minería, estación, días y guardado | ✅ Hecha |
| 2 | La galaxia: mapa galáctico, hipersalto, varias estaciones y economía | Pendiente |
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
- `tests/`: tests automáticos
- `docs/`: documento de diseño y planes
