class_name ModuleData
extends Resource
## Módulo de nave: se monta en un hueco del tipo y tamaño adecuados.
## Ver docs/superpowers/specs/2026-12-15-naves-y-modulos-design.md (apartado 5).

@export var id := ""
@export var display_name := ""
@export_multiline var description := ""
## "planta", "motores", "salto", "bodega", "escudo", "blindaje", "pasaje",
## "laser_combate" o "laser_minero".
@export var kind := ""
## "core" (básico), "tool" (herramienta) o "internal" (interno).
@export var slot_type := ""
@export var size := 1
## "" (sin calidad), "C", "B" o "A".
@export var rating := ""
@export var price := 0
## Energía que gasta montado.
@export var energy := 0.0
## Efecto: total de energía (planta), multiplicador (motores), años luz (salto),
## huecos (bodega), puntos (escudo), casco extra (blindaje), plazas (pasaje)
## o potencia de minería (láser minero).
@export var value := 0.0
## Objetos que hay que entregar además del precio (objeto -> cantidad).
@export var requires: Dictionary = {}
## Tipos de estación que lo venden (vacío = según el tamaño, ver GameState.modules_for_sale).
@export var sold_at_kinds: Array[String] = []
