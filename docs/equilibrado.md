# Hoja de equilibrado

Cuánto da cada actividad en **un día de juego bien jugado**. La calcula `scripts/tools/balance.gd` y la vigila `tests/unit/test_balance.gd`: si un cambio de precios rompe el equilibrio, las pruebas fallan.

## Reglas que se comprueban

- Ninguna actividad (granja, minería segura, minería peligrosa, comercio) da más del **doble** que otra.
- Ningún cultivo da menos de la **mitad** que el mejor.
- Toda mercancía exclusiva tiene al menos un destino a un salto que da **beneficio después de pagar las células**.
- Toda receta de fábrica vale **más** que sus ingredientes.

## Cifras actuales

| Actividad | Créditos por día |
|---|---|
| Granja: Baya de escarcha | 756 |
| Granja: Brote estelar | 414 |
| Granja: Calabaza de vacío | 495 |
| Granja: Flor de nebulosa | 617 |
| Granja: Helecho de plasma | 540 |
| Granja: Raíz de magma | 540 |
| Granja: Trigo solar | 474 |
| Minería en el cinturón de Brasa | 756 |
| Minería en la zona peligrosa de Brasa | 1368 |
| Comercio: Conserva del tío → Escarcha | 382 |
| Comercio: Especias de la Liga → Cuna Verde | 927 |
| Comercio: Herramientas forjadas → Encrucijada | 1098 |
| Comercio: Licor de hielo → Brasa | 652 |
| Comercio: Queso de algas → Encrucijada | 862 |
| Comercio: Reliquias de contrabando → Encrucijada | 1178 |
| Comercio: Sal volcánica → Cuna Verde | 575 |
| Comercio: Seda de nebulosa → Yunque | 914 |

## Módulos

Precios de [`data/modules`](../data/modules) frente a lo que da **un día normal de juego** (967 créditos: la media de las dos actividades centrales de la tabla de arriba). «Días» es cuánto tarda en pagarse.

| Módulo | Tamaños | Calidad C · B · A | Gasta | Da | Días (tamaño 2) |
|---|---|---|---|---|---|
| Planta de energía | 1 · 2 · 3 | ×1 · ×1,8 · ×3 | — | 8–24 de energía | 0,8 · 1,5 · 2,5 |
| Motores | 1 · 2 · 3 | ×1 · ×1,8 · ×3 | 2 por tamaño | velocidad ×1,00 · ×1,08 · ×1,15 | 0,8 · 1,5 · 2,5 |
| Motor de salto | 1 · 2 · 3 | ×1 · ×1,8 · ×2,4 | 2 por tamaño | 8–16 al de alcance base | 1,1 · 1,9 · 2,6 |
| Escudo | 1 · 2 · 3 | ×1 · ×1,5 · ×2 | tamaño × 1 · 1,5 · 2 | 30 / 60 / 100 × 1 · 1,2 · 1,4 | 1,6 · 2,3 · 3,1 |
| Bodega | 1 · 2 · 3 | sin calidad | — | 5 / 10 / 20 huecos | 0,7 |
| Blindaje | 1 · 2 · 3 | sin calidad | — | +50 / +100 / +150 de casco | 3,7 |
| Módulo de pasaje | 2 | sin calidad | 1 | 4 plazas | 0,9 |
| Láser de combate · minero · minero Mk2 | 1 | — | 1 · 1 · 1,5 | minería 1 · 1 · 2 | 0,5 · 0,4 · 1,2 |

Reglas que vigila `tests/unit/test_balance.gd`:

- Todo módulo de tamaño 1 o 2 (y los básicos de tamaño 2) cabe en algún hueco del caza.
- El caza de serie puede llevar el módulo de pasaje sin quedarse sin energía y sin perder bodega.
- En cada tipo y tamaño, el precio sube con la calidad: C < B < A.
- La Mula lleva al menos el doble de bodega que el caza, tiene más casco y es más lenta.

Suposiciones: la calidad A y los módulos de tamaño 3 con calidad solo se venden en estaciones industriales; el resto, en todas. Vender un módulo guardado devuelve el 80 %.

### Naves

| Nave | Básicos | Herramientas | Internos | Casco | Velocidad / giro | Bodega de serie | Precio |
|---|---|---|---|---|---|---|---|
| Caza | 2 | 1, 1 | 3, 3, 2 | 100 | 1,0 / 1,0 | 20 | 4.000 (la heredas) |
| Mula | 2 | 2, 1 | 3, 3, 3, 2 | 150 | 0,8 / 0,75 | 40 | 7.000 (de momento la tienes desde el principio) |

## Suposiciones

- **Granja:** las 18 parcelas con el mismo cultivo, regadas todos los días (3 unidades por cosecha), vendido a precio base y descontando la semilla. Los cultivos que rebrotan no vuelven a pagar semilla.
- **Minería:** 3 viajes al día con la bodega de 20. En un asteroide con mineral raro, el 30 % de los fragmentos son del raro.
- **Comercio:** un viaje al día. Se compran las 10 unidades que la estación tiene de su exclusiva, se venden en el mejor destino a un salto y se pagan las células de ida y vuelta a su precio base.
- No cuentan la calidad, los estados de estación ni las estaciones que pagan más por lo que necesitan: todo eso mejora el resultado.

## Cambios que salieron de esta hoja

Los números del plan eran provisionales. Al hacer las cuentas hubo que cambiar varios:

| Qué | Antes | Ahora | Por qué |
|---|---|---|---|
| Célula de energía | 260 cr | 150 cr | Un viaje de ida y vuelta quemaba más de 1000 cr de combustible: no compensaba viajar. |
| Precio de las exclusivas | 70–200 cr | 220–380 cr | Con el precio anterior, el beneficio no pagaba ni las células. |
| Existencias de las exclusivas | sin límite | 10 al día por estación | Como son caras, sin límite serían el negocio dominante. Su precio ya no sube al comprar. |
| Subida de las exclusivas por distancia | +8 % por año luz | +10 % por año luz | Para que un salto ya dé beneficio. |
| Presión al comprar | ×1,03 por unidad | ×1,01 por unidad | Con ×1,03, comprar 20 unidades las encarecía un 34 %. |
| Brote estelar | 15 cr | 22 cr | Daba menos de la mitad que el mejor cultivo. |
| Calabaza de vacío | 37 cr | 50 cr | Igual. |
| Trigo solar | 30 cr | 38 cr | Igual. |
| Pan estelar | 85 cr | 110 cr | Para que siga valiendo más que el trigo que lleva. |
| Cristal | 60 cr | 48 cr | La zona peligrosa daba más del doble que el cinturón seguro. |
