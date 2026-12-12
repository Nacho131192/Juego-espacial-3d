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
