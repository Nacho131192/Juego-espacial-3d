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

## Semilla recuperada al cosechar: cada parcela tira su propia suerte.
static var _rng := RandomNumberGenerator.new()

@export var index := 0

@onready var soil: MeshInstance3D = $Soil
@onready var plant: MeshInstance3D = $Plant
@onready var rubble: Node3D = $Rubble

var _soil_mat: StandardMaterial3D
var _plant_mat: StandardMaterial3D


func _ready() -> void:
	add_to_group("plots")
	_soil_mat = StandardMaterial3D.new()
	soil.material_override = _soil_mat
	_plant_mat = StandardMaterial3D.new()
	_plant_mat.emission_enabled = true
	plant.material_override = _plant_mat
	GameState.day_started.connect(func(_d): refresh())
	refresh()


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
	plant.visible = p.state == Farm.PlotState.PLANTED
	if plant.visible:
		var c := GameState.content.crop(p.crop_id)
		var growth := clampf(float(p.days_grown) / c.days_to_grow, 0.0, 1.0)
		var ready := farm.is_ready(index)
		var col: Color = CROP_COLORS.get(p.crop_id, Color.GREEN)
		_plant_mat.albedo_color = col
		_plant_mat.emission = col
		_plant_mat.emission_energy_multiplier = 1.5 if ready else 0.2
		plant.scale = Vector3.ONE * lerpf(0.25, 1.0, growth)


func _warn(text: String) -> void:
	var b := base()
	if b:
		b.show_warning(text)
