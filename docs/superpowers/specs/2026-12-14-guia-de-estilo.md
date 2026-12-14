# Guía de estilo visual

Fecha: 2026-12-14 · Estado: **aprobada por el autor** (estilo A). Revisada el mismo día: la base sigue una imagen de referencia del autor y tiene **luz de día**.

## Referencia de la base

El autor eligió esta ilustración como aspecto de la base, y quiere el mismo ambiente en todo el juego: [`docs/referencias/base_referencia.jpg`](../../referencias/base_referencia.jpg).

- Es una isla flotante de bajo poligonaje: hierba, caminos de tierra, borde rojizo y roca por debajo.
- Edificios reconocibles por su silueta: granero, silo, molino, cúpulas geodésicas, fábrica con chimeneas, depósitos, paneles solares y pista de aterrizaje.
- Luz de día clara y suave, colores vivos, cielo estrellado con un planeta de anillos.
- Los modelos están hechos por código en `scripts/visual/base_models.gd` (una función por modelo) y la base se monta en `scripts/base/base_scenery.gd`. Para sustituir un modelo por uno hecho en Blender, basta con cambiar su función.
- La cámara del juego no cambia (tercera persona): la ilustración es una vista desde arriba que sirve de guía.

Sale de la prueba de estilo en `pruebas_estilo/`. Allí están el código de muestra (`estilo.gd`) y las capturas (`capturas/A_espacio.png`, `capturas/A_base.png`). La prueba es desechable: lo que sirva pasará a `scripts/visual/` cuando se use en el juego.

## Intención

Un aspecto **pulido y coherente, hecho con código**, que dé al espacio un tono épico (cercano a Star Wars) y a la base la calidez de una granja a plena luz del día. No se busca realismo: se busca que cada imagen se lea bien y tenga ambiente.

## Decisiones del autor

- Estilo **A: bajo poligonaje cinematográfico**.
- La luz normal del día en la base es **de día**, como en la imagen de referencia. (Antes se había elegido atardecer; el autor lo cambió al ver la referencia.)

## Reglas

### Modelos
- **Formas facetadas:** normales planas, de modo que cada cara se ve. Cilindros de 6 a 16 lados. Rocas y copas de árbol hechas con icoesferas de una subdivisión deformadas con ruido.
- **Silueta primero:** cada objeto se reconoce por su forma a distancia. El detalle se añade con piezas (paneles, toberas, antenas, tuberías), no con texturas.
- **Sin texturas de imagen.** Color plano por pieza, más metalicidad y rugosidad. Si hace falta variación, se usa color por vértice o un *shader*.
- Los modelos se generan por código o se importan de paquetes de bajo poligonaje con licencia libre (Kenney, Quaternius), recoloreados con esta paleta.

### Materiales y color
- Borde iluminado suave (*rim* 0.3), **excepto en suelos y superficies grandes**: ahí se desactivan el borde y el brillo especular, porque blanquean la imagen.
- **Acentos:** naranja (#F26B1F) para franjas y detalles de naves; azul de motor (#59B3FF) para toberas y luces técnicas.
- **Luces emisivas** (ventanas, motores, balizas, cultivos especiales) con energía de 4 a 8, para que activen el resplandor. Pocas y bien puestas.
- **Espacio:** fondo casi negro azulado, nebulosas en verde azulado y óxido, planetas con bandas y una atmósfera que brilla en el borde.
- **Base de día:** hierba verde viva, caminos de tierra clara, borde y paredes de roca rojiza, madera marrón con marcos claros, metal gris claro con franjas oscuras, cristal verdoso y luces azul turquesa.
- Cada sistema estelar define en su ficha los colores de su cielo y de su planeta principal, dentro de esta familia.

### Iluminación
- **Espacio:** un sol cálido con sombras (energía unos 2.4), una luz de contraluz fría sin disco en el cielo (unos 0.35) y una luz ambiental muy baja (unos 0.12).
- **Base:** sol alto con sombras (energía de 0,5 al amanecer a 1,25 a mediodía), luz ambiental azulada clara (de 0,42 a 0,62) y sin niebla. Nunca queda a oscuras. Ventanas con luz cálida.

### Posprocesado
- Corrección de tono AgX, exposición 1.1.
- Resplandor a partir de brillo 1.0, intensidad 0.9.
- Oclusión ambiental (SSAO).
- Contraste 1.12 y saturación 1.15.

### Cielo
- *Shader* de cielo generado por código: nebulosas, polvo oscuro y estrellas en el espacio; degradado, nubes y disco solar en la base. Sus colores vienen de la ficha del sistema.

## Interfaz (aprobada por el autor el 2026-12-14: estilo C, «placas de taller»)

Maquetas de todas las pantallas: [lienzo «Interfaces de Nave 3D»](https://claude.ai/artifact/9sCYi96WGDNbvujDs9DG1f). Salió de comparar tres direcciones (holograma de cabina, cuaderno del granjero y placas de taller) inspiradas en Elite Dangerous, Star Citizen, Stardew Valley y Albion.

- **Placas opacas** de metal oscuro (`#1A2130`, filas `#202839`, fila destacada `#263149`, fondos de chip `#232C3E`) con **cantos biselados** de 8–10 px. Nunca texto sobre fondo transparente.
- **Cabecera de cada ventana:** franja de peligro naranja (`#F26B1F`), un rótulo pequeño en mayúsculas (`#9AA6BD`) y el título grande.
- **Colores con significado:** azul de motor `#59B3FF` = se puede pulsar; naranja `#F26B1F` = seleccionado, marcado o urgente; créditos siempre en melocotón `#FFC59E`; verde `#7CE0A3` = se cumple; rojo claro `#FF9C8A` = no se puede; texto secundario `#B9C3D6`.
- **Tipografías:** Space Grotesk (títulos y cifras) e Inter (texto), ambas de licencia libre (OFL).
- **Iconos** dibujados a mano en SVG con trazo de 2,2 px, sin emojis.
- **Todo botón desactivado dice por qué** («Te faltan 12 Trigo solar»).
- **Estado siempre a la vista:** en la base y en el espacio, placas fijas con día, créditos, bodega o mochila y los encargos activos.
- **Excepción cálida:** las cartas y los diálogos de la historia van en una hoja de papel dentro del marco metálico.

## Errores que hay que evitar
Los encontró la prueba:
- Niebla densa: apaga todos los colores.
- Brillo especular o de borde en el suelo: lo vuelve blanco.
- Demasiadas rocas o estelas largas: tapan lo importante.
- Objetos grandes justo delante de la cámara.

## Para la etapa de acabado (no ahora)
- Más detalle en naves y edificios.
- Hierba y árboles que se mueven.
- Polvo y partículas en el aire.
- Ciclo completo de día y noche.

## Cuándo se aplica
- Todo lo nuevo de la Etapa 2 se hace ya con esta guía.
- Las escenas de la Etapa 1 (espacio, estación y base) se pasan a este estilo en una tarea aparte, sin mezclarla con el diseño de la galaxia.
