# Juego espacial 3D

Juego de naves en 3D con vuelo libre en el espacio, hecho con **Godot 4.8**.
Pilota tu nave entre asteroides y sobrevive a oleadas de cazas enemigos.

## Cómo jugar

1. Descarga [Godot 4.8](https://godotengine.org/download) (versión normal, no .NET).
2. Abre Godot, pulsa **Importar** y elige el archivo `project.godot` de esta carpeta.
3. Pulsa **F5** para jugar.

## Controles

| Tecla | Acción |
|---|---|
| W / S | Subir / bajar el morro |
| A / D o ← / → | Girar a izquierda / derecha |
| ↑ / ↓ | Acelerar / frenar |
| Q / E | Alabeo |
| Espacio o clic | Disparar |
| Shift | Turbo |
| Clic | Controlar con el ratón (Esc lo suelta) |
| Enter | Reiniciar tras Game Over |

## Estructura

- `scenes/`: escenas (principal, nave, enemigo, asteroide)
- `scripts/`: código GDScript
