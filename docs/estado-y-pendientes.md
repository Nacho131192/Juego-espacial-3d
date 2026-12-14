# Estado y pendientes (2026-12-14)

Recoge decisiones y tareas que se hablaron en la sesión del 2026-12-14 y no estaban escritas en otro documento. Lo ya escrito en los diseños y planes de `docs/superpowers/` no se repite aquí.

## Qué toca ahora, en este orden

1. **Plan de interfaz en estilo C:** `docs/superpowers/plans/2026-12-14-interfaz-estilo-c.md` (9 tareas). El autor lo quiere entero, todas las pantallas a la vez.
2. **Plan de encargos, entrega 1:** `docs/superpowers/plans/2026-12-14-etapa-2-parte-3-encargos-entrega-1.md` (9 tareas). Va después del de interfaz.
3. Encargos, entrega 2 (fresca, ilegal, caza de piratas y cápsula): sin plan todavía; el diseño ya está aprobado.

**Decisión pendiente del autor:** cómo se construyen los planes. Claude recomienda **con subagentes** (un agente por tarea y un revisor después de cada una), porque son 18 tareas que dependen del tema común. La alternativa es hacerlo todo en una sesión con un único revisor al final.

**Punto abierto del diseño de encargos:** si se añaden las dos recetas que solo se aprenden como recompensa (apartado 6.3). Está fuera de la entrega 1.

## Maquetas de interfaz

- Lienzo con todas las pantallas: [Interfaces de Nave 3D](https://claude.ai/artifact/9sCYi96WGDNbvujDs9DG1f) (en la cuenta de Claude del autor, no en GitHub).
- El autor eligió el **estilo C** («placas de taller») y aprobó las 15 pantallas tal como están, con los añadidos que propuso Claude:
  - resumen «Mientras dormías» al despertar;
  - encargos activos siempre visibles en la base y en el espacio;
  - en el mapa, la ruta cuando un sistema no se alcanza en un salto («ve por Yunque»).
- Las cifras de las maquetas son de ejemplo.

## Equipos del autor

- **Portátil:** gráfica integrada. Calidad por defecto: media.
- **PC grande:** NVIDIA GTX 1080 Ti. Calidad por defecto: alta.
- El autor pidió entre **5 y 8 millones de triángulos** en la base en calidad alta.
- Remote Control: la carpeta `JUEGO-ESPACIAL-3D` del equipo «Nacho» sale en la lista, pero no la ofrece a las sesiones en la nube. Hasta arreglarlo (aplicación de escritorio: Ajustes, Claude Code, Control remoto), los `git pull` se hacen a mano.

## Alto detalle: estado y cosas pendientes

**Cifras medidas** (base completa):

| Calidad | Triángulos | Primera carga de la base |
|---|---|---|
| Alta | 6,99 millones | 9–15 s |
| Media | 2,85 millones | unos 5 s |
| Baja | 0,73 millones | unos 2 s |

La nave del espacio tiene 152 000 triángulos en alta y 96 000 en media. Estas cifras se midieron en la nube, sin tarjeta gráfica.

**Pendiente:**
- **Medir el rendimiento real** en los dos equipos y ajustar la calidad por defecto si va a tirones.
- **Colisiones sin ajustar:** algunos modelos sobresalen de su caja antigua y se pueden atravesar. Son la escalera y la soplante del silo, la escalera y la válvula de los depósitos, las rampas del centro de reparto, los bidones, la losa y el transformador de la fábrica, la plataforma del molino y el timón de la carretilla.
- **Primera carga lenta:** se podría guardar en disco las mallas ya calculadas.
- **Detalles menores:** el borde del visor del casco se ve escalonado, el collar de la vaca queda holgado y la carretilla roza la punta del ala de la nave.

## Arte del espacio todavía en estilo antiguo

El autor eligió hacer primero los encargos y después esto:

- **Estaciones:** las nueve son el mismo cilindro con anillo. Propuesta: un modelo por tipo (agrícola, mercante, militar o pirata, taller, minera, científica), con varias alternativas para elegir antes de construir.
- **Naves piratas:** modelo antiguo. Conviene un diseño distinto al de la nave del jugador.
- **Planetas:** los rocosos se ven igual que los gaseosos y todos los sistemas tienen la misma composición.
- **Brasa:** cielo negro sin nebulosa y planeta liso; usa una escena propia más antigua.
- **Asteroides:** estilo antiguo.
- **Cámara del espacio:** está a 10 m detrás y la nave se ve pequeña. Se puede acercar si el autor lo pide.
- **Etiquetas de destino:** se pisan encima del planeta y se cortan en el borde. La tarea 4 del plan de interfaz lo trata en parte.

## Herramientas que quedaron en el repositorio

- `pruebas_estilo/ver_modelo.gd`: foto y recuento de triángulos de un modelo suelto (ver el uso en su cabecera).
- `pruebas_estilo/captura_base_hd.gd`: capturas de la base completa en una calidad dada, con triángulos por pieza.
- `pruebas_estilo/captura_nave_espacio.gd`: capturas de la nave en el espacio desde varios ángulos.
- En una sesión en la nube, Godot 4.8 para Linux no viene instalado. Se descargó de `github.com/godotengine/godot/releases` y se ejecutó con `xvfb-run` y Vulkan por software (`VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json`).
