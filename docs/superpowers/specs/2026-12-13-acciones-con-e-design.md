# Diseño: acciones con la E y barra de selección

Fecha: 2026-12-13 · Aprobado por el autor (opción A).

## Intención

Jugar con menos teclas que recordar: **la E hace las cosas** y una barra abajo en el centro dice qué acción está elegida.

## Reglas

- **E** es la tecla de acción en la nave y a pie. F, R y B dejan de usarse.
- La inclinación de la nave y el giro de la cámara pasan de Q/E a **Z / C**.
- **Espacio** salta a pie (en la nave sigue disparando). **Shift** sigue siendo correr / turbo.
- La barra se maneja con **1 / 2 / 3** y con la **rueda del ratón**.
  - A pie: Azada, Regadera, Semillas (con tipo y cantidad). Pulsar 3 otra vez cambia de semilla.
  - En la nave: Láser combate, Láser minero, Dormir.
- **A pie, E:** usa el objeto cercano (nave, cama, almacén, fábrica, consola). En una parcela usa la herramienta elegida; si el cultivo está listo, cosecha. El clic izquierdo sigue haciendo lo mismo sobre parcelas.
- **En la nave, E:** si hay base o estación al alcance, aterriza o atraca. Si no, y está elegido "Dormir", duerme (con la regla de enemigos cerca). Si no, no hace nada.
- Después de dormir en la nave, la barra vuelve al último láser (para no dormir dos veces sin querer).
- Con "Dormir" elegido, Espacio y clic disparan el último láser elegido.
- La carta y los mensajes se cierran también con E.
- TAB, H / F1 y Esc no cambian.

## Enfoques considerados

- **A (elegido):** E solo para acciones; inclinación y cámara a Z/C. Sin ambigüedad.
- **B:** E según el contexto. Conserva teclas, pero se podría atracar sin querer al maniobrar.

## Cambios tras probarlo (aprobados)

- Nave: **W / S** acelerar y frenar, **A / D** inclinar, **↑ / ↓** morro, **← / →** girar.
- A pie: la cámara se mueve **manteniendo el botón derecho y arrastrando** (y con Z / C).
- Cada cambio de controles se refleja también en la ayuda de la H y en el README.
