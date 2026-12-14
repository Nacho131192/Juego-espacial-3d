class_name BaseModels
extends RefCounted
## Modelos de la base: paleta de colores y acceso a los modelos de alto detalle
## (scripts/visual/models/). Cada modelo se construye una vez por sesión y calidad;
## después se reutilizan sus mallas (ModelKit.cached).

const GRASS := Color(0.4, 0.56, 0.27)
const GRASS_DARK := Color(0.31, 0.46, 0.23)
const DIRT := Color(0.74, 0.58, 0.4)
const DIRT_DARK := Color(0.56, 0.4, 0.27)
const CLIFF := Color(0.55, 0.3, 0.29)
const CLIFF_DARK := Color(0.4, 0.24, 0.27)
const ROCK := Color(0.55, 0.52, 0.5)
const SOIL := Color(0.3, 0.2, 0.14)
const WOOD := Color(0.5, 0.31, 0.2)
const WOOD_LIGHT := Color(0.78, 0.66, 0.5)
const ROOF := Color(0.4, 0.33, 0.31)
const METAL := Color(0.76, 0.78, 0.82)
const METAL_DARK := Color(0.4, 0.43, 0.48)
const METAL_BAND := Color(0.28, 0.3, 0.34)
const GLASS := Color(0.62, 0.88, 0.9, 0.32)
const SOLAR := Color(0.13, 0.22, 0.42)
const GLOW := Color(0.4, 0.92, 1.0)
const WARM := Color(1.0, 0.82, 0.5)
const HULL := Color(0.86, 0.88, 0.91)
const ACCENT := Color(0.78, 0.26, 0.2)
const PAD := Color(0.27, 0.28, 0.31)
const PAINT := Color(0.96, 0.76, 0.2)
const LEAF := Color(0.3, 0.6, 0.22)
const LEAF_LIGHT := Color(0.5, 0.75, 0.3)
const TYRE := Color(0.14, 0.14, 0.16)


## Granero de madera con tejado de tejas, portón, ventanas y paneles solares.
static func barn() -> Node3D:
	return ModelKit.cached("barn", func() -> Node3D: return FarmModels.barn())


## Silo metálico con cúpula y franjas luminosas.
static func silo() -> Node3D:
	return ModelKit.cached("silo", func() -> Node3D: return FarmModels.silo())


## Molino de viento sobre torre de celosía (el rotor es el hijo "Aspas").
static func windmill() -> Node3D:
	return ModelKit.cached("windmill", func() -> Node3D: return FarmModels.windmill())


## Porche: tejadillo de madera sobre cuatro postes.
static func porch(width := 4.5, depth := 4.0) -> Node3D:
	return ModelKit.cached("porch|%s" % [[width, depth]], func() -> Node3D: return FarmModels.porch(width, depth))


## Vaca de manchas.
static func cow(seed_value := 0) -> Node3D:
	return ModelKit.cached("cow|%s" % [[seed_value]], func() -> Node3D: return FarmModels.cow(seed_value))


## Cajas de carga apiladas.
static func crates(seed_value := 0) -> Node3D:
	return ModelKit.cached("crates|%s" % [[seed_value]], func() -> Node3D: return FarmModels.crates(seed_value))


## Aspersor.
static func sprinkler() -> Node3D:
	return ModelKit.cached("sprinkler", func() -> Node3D: return FarmModels.sprinkler())


## Bancal: marco, tierra y filas de un cultivo.
static func crop_bed(kind: String, cols := 5, rows := 4, seed_value := 0, metal_frame := false) -> Node3D:
	return ModelKit.cached("crop_bed|%s" % [[kind, cols, rows, seed_value, metal_frame]], func() -> Node3D: return FarmModels.crop_bed(kind, cols, rows, seed_value, metal_frame))


## Marco de madera de una parcela del huerto.
static func plot_frame() -> Node3D:
	return ModelKit.cached("plot_frame", func() -> Node3D: return FarmModels.plot_frame())


## Escombros que cubren una parcela bloqueada.
static func rubble() -> Node3D:
	return ModelKit.cached("rubble", func() -> Node3D: return FarmModels.rubble())


## Cama.
static func bed() -> Node3D:
	return ModelKit.cached("bed", func() -> Node3D: return FarmModels.bed())


## Complejo de fábrica con chimeneas, anexos y tuberías.
static func factory() -> Node3D:
	return ModelKit.cached("factory", func() -> Node3D: return IndustryModels.factory())


## Humo de chimenea.
static func smoke(height := 5.0) -> Node3D:
	return ModelKit.cached("smoke|%s" % [[height]], func() -> Node3D: return IndustryModels.smoke(height))


## Depósito cilíndrico.
static func tank(height := 4.0) -> Node3D:
	return ModelKit.cached("tank|%s" % [[height]], func() -> Node3D: return IndustryModels.tank(height))


## Generador o compresor.
static func machine() -> Node3D:
	return ModelKit.cached("machine", func() -> Node3D: return IndustryModels.machine())


## Centro de reparto.
static func hub() -> Node3D:
	return ModelKit.cached("hub", func() -> Node3D: return IndustryModels.hub())


## Campo de paneles solares.
static func solar_array(rows := 2, cols := 4) -> Node3D:
	return ModelKit.cached("solar_array|%s" % [[rows, cols]], func() -> Node3D: return IndustryModels.solar_array(rows, cols))


## Almacén: contenedor metálico.
static func storage_box() -> Node3D:
	return ModelKit.cached("storage_box", func() -> Node3D: return IndustryModels.storage_box())


## Invernadero geodésico.
static func dome(radius := 4.5, seed_value := 1) -> Node3D:
	return ModelKit.cached("dome|%s" % [[radius, seed_value]], func() -> Node3D: return IndustryModels.dome(radius, seed_value))


## Consola de reparación.
static func console() -> Node3D:
	return ModelKit.cached("console", func() -> Node3D: return IndustryModels.console())


## Tu nave. El morro mira a -Z.
static func ship(landed := true) -> Node3D:
	return ModelKit.cached("ship|%s" % [[landed]], func() -> Node3D: return VehicleModels.ship(landed))


## Todoterreno de seis ruedas.
static func rover() -> Node3D:
	return ModelKit.cached("rover", func() -> Node3D: return VehicleModels.rover())


## Carretilla de carga.
static func cargo_cart() -> Node3D:
	return ModelKit.cached("cargo_cart", func() -> Node3D: return VehicleModels.cargo_cart())


## Robot ayudante.
static func helper_bot() -> Node3D:
	return ModelKit.cached("helper_bot", func() -> Node3D: return VehicleModels.helper_bot())


## Dron de cuatro rotores.
static func drone() -> Node3D:
	return ModelKit.cached("drone", func() -> Node3D: return VehicleModels.drone())


## Pista de aterrizaje.
static func landing_pad(width := 17.0, depth := 10.0) -> Node3D:
	return ModelKit.cached("landing_pad|%s" % [[width, depth]], func() -> Node3D: return VehicleModels.landing_pad(width, depth))


## Cráter.
static func crater(radius := 3.0, seed_value := 0) -> Node3D:
	return ModelKit.cached("crater|%s" % [[radius, seed_value]], func() -> Node3D: return NatureModels.crater(radius, seed_value))


## Abeto.
static func tree(seed_value := 0) -> Node3D:
	return ModelKit.cached("tree|%s" % [[seed_value]], func() -> Node3D: return NatureModels.tree(seed_value))


## Grupo de rocas.
static func rock(size := 0.6, seed_value := 0) -> Node3D:
	return ModelKit.cached("rock|%s" % [[size, seed_value]], func() -> Node3D: return NatureModels.rock(size, seed_value))


## Roca que flota junto a la isla.
static func floating_rock(radius := 2.0, seed_value := 0) -> Node3D:
	return ModelKit.cached("floating_rock|%s" % [[radius, seed_value]], func() -> Node3D: return NatureModels.floating_rock(radius, seed_value))


## Tu personaje.
static func character() -> Node3D:
	return ModelKit.cached("character", func() -> Node3D: return CharacterModels.character())


## Planta de un cultivo: "col", "zanahoria", "maiz", "calabaza", "arbusto", "flor", "helecho",
## "brote" o "frasco". "tint" cambia el color del fruto o la flor. Hay seis variantes por cultivo.
static func crop(kind: String, seed_value := 0, tint := Color(0, 0, 0, 0)) -> Node3D:
	var variant := posmod(seed_value, 6)
	return ModelKit.cached("crop|%s|%d|%s" % [kind, variant, tint.to_html()], func() -> Node3D: return FarmModels.crop(kind, variant, tint))


## Valla entre dos puntos.
static func fence(a: Vector3, b: Vector3) -> Node3D:
	return FarmModels.fence(a, b)


## Cinta transportadora entre puntos, con cajas encima.
static func conveyor(points: Array) -> Node3D:
	return IndustryModels.conveyor(points)


## Isla flotante: hierba arriba, caminos de tierra, borde rojizo y roca por debajo.
## "paths" son tramos [Vector2 a, Vector2 b, ancho]; "dirt_spots" y "no_grass" son círculos [Vector2 centro, radio].
static func island(radius_x := 34.0, radius_z := 23.0, paths: Array = [], dirt_spots: Array = [], seed_value := 5, no_grass: Array = []) -> Node3D:
	return ModelKit.cached("island|%s" % hash([radius_x, radius_z, paths, dirt_spots, seed_value, no_grass]),
		func() -> Node3D: return NatureModels.island(radius_x, radius_z, paths, dirt_spots, seed_value, no_grass))
