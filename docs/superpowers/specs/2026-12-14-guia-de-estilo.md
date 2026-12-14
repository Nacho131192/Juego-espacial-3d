# Guía de estilo visual

Fecha: 2026-12-14 · Estado: **aprobada por el autor** (estilo A, base con luz de atardecer).

Sale de la prueba de estilo en `pruebas_estilo/`. Allí están el código de muestra (`estilo.gd`) y las capturas (`capturas/A_espacio.png`, `capturas/A_base.png`). La prueba es desechable: lo que sirva pasará a `scripts/visual/` cuando se use en el juego.

## Intención

Un aspecto **pulido y coherente, hecho con código**, que dé al espacio un tono épico (cercano a Star Wars) y a la base la calidez de una granja al atardecer. No se busca realismo: se busca que cada imagen se lea bien y tenga ambiente.

## Decisiones del autor

- Estilo **A: bajo poligonaje cinematográfico**.
- La luz normal del día en la base es de **atardecer**.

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
- **Base al atardecer:** horizonte naranja y cielo azul profundo arriba; verdes oliva saturados; tierra marrón rojiza; árboles en verde azulado y granate; piedra gris cálida.
- Cada sistema estelar define en su ficha los colores de su cielo y de su planeta principal, dentro de esta familia.

### Iluminación
- **Espacio:** un sol cálido con sombras (energía unos 2.4), una luz de contraluz fría sin disco en el cielo (unos 0.35) y una luz ambiental muy baja (unos 0.12).
- **Base:** sol bajo (unos 16° sobre el horizonte, energía 1.5) con sombras largas, luz ambiental del cielo baja (0.35), niebla ligera con perspectiva aérea (densidad unos 0.002) y luces cálidas en farolas y ventanas.

### Posprocesado
- Corrección de tono AgX, exposición 1.1.
- Resplandor a partir de brillo 1.0, intensidad 0.9.
- Oclusión ambiental (SSAO).
- Contraste 1.12 y saturación 1.15.

### Cielo
- *Shader* de cielo generado por código: nebulosas, polvo oscuro y estrellas en el espacio; degradado, nubes y disco solar en la base. Sus colores vienen de la ficha del sistema.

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
- Interfaz y menús a juego con este estilo.

## Cuándo se aplica
- Todo lo nuevo de la Etapa 2 se hace ya con esta guía.
- Las escenas de la Etapa 1 (espacio, estación y base) se pasan a este estilo en una tarea aparte, sin mezclarla con el diseño de la galaxia.
