class_name ShipData
extends Resource
## Ficha de una nave: sus huecos y su equipo de serie.
## Claves de hueco: "core_planta", "core_motores", "core_salto", "tool_0"…, "int_0"…

@export var id := ""
@export var display_name := ""
@export_multiline var description := ""
@export var price := 0
@export var hull := 100
@export var speed_mult := 1.0
@export var turn_mult := 1.0
## Tamaño de los tres huecos básicos (planta, motores y motor de salto).
@export var core_size := 1
@export var tool_sizes: Array[int] = []
@export var internal_sizes: Array[int] = []
## Clave de hueco -> id de módulo.
@export var default_modules: Dictionary = {}

@export_group("Modelo")
## Escena del modelo (.glb). Vacío: el caza dibujado por código (BaseModels.ship).
@export_file("*.glb", "*.tscn") var model_path := ""
## Escala del modelo en el espacio; en la base se multiplica por LANDED_FACTOR.
@export var model_scale := 1.0
## Caja de choque en el espacio (metros).
@export var collision_size := Vector3(4.6, 1.2, 4.2)
## Salida de las toberas (llamas) en coordenadas de la nave.
@export var nozzles: Array[Vector3] = []
## Cañones del morro (izquierdo y derecho).
@export var guns: Array[Vector3] = []
## Luz de los motores.
@export var engine_light_pos := Vector3(0, 0.1, 3.6)
## Escala del modelo posado en la pista de la base (0 = la del espacio × LANDED_FACTOR).
@export var landed_scale := 0.0
## Giro del modelo posado (grados): la pista es más ancha que larga.
@export var landed_yaw := 0.0
