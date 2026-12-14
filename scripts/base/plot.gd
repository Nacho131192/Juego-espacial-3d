extends "res://scripts/base/interactable.gd"
## Una parcela del huerto. Su aspecto refleja GameState.farm.plots[index].

const CROP_COLORS := {
	"brote": Color(0.4, 1.0, 0.6),
	"calabaza": Color(0.6, 0.3, 1.0),
	"helecho": Color(1.0, 0.3, 0.8),
	"trigo": Color(1.0, 0.8, 0.25),
	"baya": Color(0.5, 0.85, 1.0),
	"raiz": Color(1.0, 0.4, 0.1),
	"flor": Color(0.75, 0.4, 1.0),
}

## Forma de la planta de cada cultivo (ver BaseModels.crop).
const CROP_SHAPES := {
	"brote": "brote", "calabaza": "calabaza", "helecho": "helecho", "trigo": "maiz",
	"baya": "arbusto", "raiz": "zanahoria", "flor": "flor",
}

## Semilla recuperada al cosechar: cada parcela tira su propia suerte.
static var _rng := RandomNumberGenerator.new()

@export var index := 0

@onready var old_soil: MeshInstance3D = $Soil
@onready var plant: MeshInstance3D = $Plant
@onready var rubble: Node3D = $Rubble

## Las nueve plantas de la parcela (se montan según el cultivo) y la señal de «lista».
var plants: Node3D
var ready_marker: MeshInstance3D

var _soil_mat: StandardMaterial3D
## Tierra con surcos: una sola malla que comparten todas las parcelas.
static var _soil_mesh: Mesh
static var _soil_quality := -1
var _shown_crop := ""


func _ready() -> void:
	add_to_group("plots")
	# Lo antiguo de la escena (caja de tierra, bola y cascotes) ya no se usa.
	old_soil.visible = false
	plant.visible = false
	for c in rubble.get_children():
		c.visible = false
	rubble.add_child(BaseModels.rubble())
	add_child(BaseModels.plot_frame())
	var soil := MeshInstance3D.new()
	soil.mesh = _get_soil_mesh()
	_soil_mat = StandardMaterial3D.new()
	_soil_mat.vertex_color_use_as_albedo = true
	_soil_mat.roughness = 1.0
	_soil_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	soil.material_override = _soil_mat
	add_child(soil)
	plants = Node3D.new()
	plants.name = "Plantas"
	plants.position = Vector3(0, 0.25, 0)
	add_child(plants)
	# Rombo luminoso que flota sobre la parcela cuando se puede cosechar.
	ready_marker = LowPoly.add(self, LowPoly.cyl(0.0, 0.16, 0.3, 4), LowPoly.mat(BaseModels.PAINT, 0, 0.4, 2.5), Vector3(0, 1.9, 0), Vector3(180, 0, 0))
	ready_marker.visible = false
	GameState.day_started.connect(func(_d): refresh())
	refresh()


## Tierra de la parcela: losa con surcos y terrones (en gris claro; el color lo pone el material).
static func _get_soil_mesh() -> Mesh:
	if _soil_mesh != null and _soil_quality == MeshKit.quality():
		return _soil_mesh
	_soil_quality = MeshKit.quality()
	var m := MeshKit.new()
	m.rbox(MeshKit.at(Vector3(0, 0.12, 0)), Vector3(2.08, 0.2, 2.08), 0.03, Color(0.9, 0.9, 0.9), 1)
	for i in 9:
		var x := -0.92 + i * 0.23
		# Caballón a lo largo de Z, con terrones encima.
		m.rbox(MeshKit.at(Vector3(x, 0.22, 0)), Vector3(0.17, 0.09, 2.0), 0.042, m.vary(Color(0.95, 0.95, 0.95), 0.05), 2)
		if MeshKit.medium():
			for j in 7:
				m.rock(Transform3D(Basis.from_scale(Vector3(1, 0.6, 1)), Vector3(x + m.rand(-0.05, 0.05), 0.265, -0.9 + j * 0.3 + m.rand(-0.1, 0.1))),
					m.rand(0.025, 0.05), 0.35, i * 7 + j, Color(0.85, 0.85, 0.85), 1, 0.08)
	m.st.index()
	_soil_mesh = m.st.commit()
	return _soil_mesh


func get_prompt() -> String:
	var farm := GameState.farm
	if index >= farm.unlocked:
		return "Repara la base para usar esta parcela"
	var p: Dictionary = farm.plots[index]
	match p.state:
		Farm.PlotState.EMPTY:
			return "Parcela vacía · 1: azada · E: labrar"
		Farm.PlotState.TILLED:
			return "Tierra labrada · 3: semillas · E: plantar"
		_:
			var c := GameState.content.crop(p.crop_id)
			var it := GameState.content.item(c.harvest_id)
			if farm.is_ready(index):
				return "E: cosechar %d × %s" % [farm.harvest_amount(index),
					GameState.content.label(Stack.key(c.harvest_id, farm.harvest_quality(index)))]
			var w := "regada" if p.watered else "sin regar (da menos cosecha) · 2: regadera · E: regar"
			var f := "con abono" if p.fertilized else "sin abono · 4: abono (mejor calidad)"
			return "%s (%d/%d días) · %s · %s" % [it.display_name, p.days_grown, c.days_to_grow, w, f]


## Tecla E: cosecha si está listo; si no, usa la herramienta elegida.
func interact(character) -> void:
	if not GameState.farm.is_ready(index):
		use_tool(character.tool if character else "hoe", character)
		return
	if GameState.farm.harvest(index, GameState.backpack, GameState.clock.day, _rng) == "":
		_warn("Mochila llena")
	refresh()


func use_tool(tool: String, character) -> void:
	var farm := GameState.farm
	if index >= farm.unlocked:
		_warn("Repara la base para usar esta parcela")
		return
	match tool:
		"hoe":
			farm.till(index)
		"water":
			farm.water(index)
		"seed":
			var seed_id: String = character.selected_seed if character else ""
			if seed_id == "":
				_warn("No llevas semillas en la mochila")
			elif not farm.plant(index, seed_id, GameState.backpack):
				_warn("Primero labra la tierra (1: azada)")
		"fertilizer":
			if GameState.backpack.count(Farm.FERTILIZER_ID) == 0:
				_warn("No llevas abono en la mochila")
			elif not farm.fertilize(index, GameState.backpack):
				_warn("El abono se echa en una parcela plantada que aún no lo tenga")
	refresh()


func refresh() -> void:
	var farm := GameState.farm
	var locked := index >= farm.unlocked
	rubble.visible = locked
	var p: Dictionary = farm.plots[index]
	match p.state:
		Farm.PlotState.EMPTY:
			_soil_mat.albedo_color = Color(0.35, 0.3, 0.27)
		_:
			_soil_mat.albedo_color = Color(0.22, 0.15, 0.1) if p.watered else Color(0.4, 0.28, 0.18)
	var crop_id: String = p.crop_id if p.state == Farm.PlotState.PLANTED else ""
	if crop_id != _shown_crop:
		_shown_crop = crop_id
		_build_plants(crop_id)
	ready_marker.visible = false
	if crop_id != "":
		var c := GameState.content.crop(crop_id)
		var growth := clampf(float(p.days_grown) / c.days_to_grow, 0.0, 1.0)
		plants.scale = Vector3.ONE * lerpf(0.3, 1.0, growth)
		ready_marker.visible = farm.is_ready(index)


## Monta las nueve plantas del cultivo (o ninguna si la parcela no está plantada).
func _build_plants(crop_id: String) -> void:
	for c in plants.get_children():
		plants.remove_child(c)
		c.queue_free()
	if crop_id == "":
		return
	var shape: String = CROP_SHAPES.get(crop_id, "brote")
	var tint: Color = CROP_COLORS.get(crop_id, Color.GREEN)
	for i in 9:
		var model := BaseModels.crop(shape, index * 9 + i, tint)
		model.position = Vector3((i % 3 - 1) * 0.62, 0, (i / 3 - 1) * 0.62)
		model.rotation.y = (index * 7 + i * 3) * 0.9
		plants.add_child(model)


func _warn(text: String) -> void:
	var b := base()
	if b:
		b.show_warning(text)
