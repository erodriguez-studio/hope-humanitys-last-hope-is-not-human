class_name EnemyPalette
extends RefCounted
## Materials shared by the enemy models, colored from gamedata/enemies/shared/palette.csv.
## One instance per model, so its lights can brighten on their own. A `<kind>_<id>` row replaces the
## shared color for that enemy.

const IDS: PackedStringArray = ["armor", "accent", "frame", "metal", "eye", "ink", "shadow", "rim", "turret_shot",
	"hazard", "steel", "trim"]
const LIGHT_ENERGY := 1.35

var armor: ShaderMaterial
var accent: ShaderMaterial
var frame: ShaderMaterial
var metal: ShaderMaterial
## A second armor tone, for plates that have to stand out from the armor.
var trim: ShaderMaterial
var ink: ShaderMaterial
var eye: ShaderMaterial
var _lens := ShaderMaterial.new()
var _alert := 0.0
var _power := 1.0
var _kind: String
var _family: String


## `family` is the row of the wear these materials take.
func _init(kind: String = "", family: String = "enemy") -> void:
	_kind = kind
	_family = family
	var colors := ConfigService.enemy_palette
	armor = surface("armor", "paint", 1.0)
	accent = surface("accent", "paint")
	frame = surface("frame", "frame")
	metal = surface("metal", "steel")
	trim = surface("trim", "paint", 0.5)
	ink = surface("ink", "rubber")
	var sight: Color = colors.get("%s_eye" % kind, colors["eye"])
	eye = CelMaterials.glow(sight, LIGHT_ENERGY)
	_lens.shader = preload("res://src/enemies/shared/lens.gdshader")
	_lens.set_shader_parameter("color", sight)
	_light()


## The material of the palette color `id`, made of `material_kind`; `shell` as in `Finish.make`.
func surface(id: String, material_kind: String, shell: float = 0.0) -> ShaderMaterial:
	var colors := ConfigService.enemy_palette
	var color: Color = colors.get("%s_%s" % [_kind, id], colors[id])
	return Finish.make(color, _family, material_kind, corruption(_kind), shell)


## The color of the veins the virus leaves on `kind`: its energy, or else the red of its eyes.
static func corruption(kind: String) -> Color:
	var colors := ConfigService.enemy_palette
	return colors.get("%s_energy" % kind, colors["eye"])


## One forward-facing optic per model. Keep its coordinates local to its moving part.
func add_lens(b: MeshBuilder, at: Vector3, radius: float) -> void:
	_lens.set_shader_parameter("center", Vector2(at.x, at.y))
	_lens.set_shader_parameter("radius", radius)
	b.cylinder(_lens, radius, 0.016, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), at), 16)


## 0 is the resting brightness of the eye; 1 warns of an attack.
func set_alert(amount: float) -> void:
	_alert = amount
	_light()


## 0 switches the eye off; 1 is normal.
func set_power(amount: float) -> void:
	_power = amount
	_light()


func _light() -> void:
	var energy := (LIGHT_ENERGY + _alert * 1.2) * lerpf(0.15, 1.0, _power)
	eye.set_shader_parameter("energy", energy)
	_lens.set_shader_parameter("energy", energy)
