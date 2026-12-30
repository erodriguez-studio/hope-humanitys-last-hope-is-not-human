class_name EnemyPalette
extends RefCounted
## Materials shared by the enemy models, colored from gamedata/enemies/shared/palette.csv.
## One instance per model, so its lights can brighten on their own. A `<kind>_<id>` row replaces the
## shared color for that enemy.

const IDS: PackedStringArray = ["armor", "accent", "frame", "metal", "eye", "ink", "shadow", "rim", "turret_shot",
	"hazard", "steel"]
const LIGHT_ENERGY := 1.35
const METALLIC := 1.0

var armor: ShaderMaterial
var accent: ShaderMaterial
var frame: ShaderMaterial
var metal: ShaderMaterial
var ink: ShaderMaterial
var eye: ShaderMaterial
var _lens := ShaderMaterial.new()
var _alert := 0.0
var _power := 1.0
var _kind: String


func _init(kind: String = "") -> void:
	_kind = kind
	var colors := ConfigService.enemy_palette
	var outline := CelMaterials.outline(colors["ink"])
	armor = _cel("armor", outline, 0.03)
	accent = _cel("accent", outline, 0.02)
	frame = _cel("frame", outline, 0.012)
	metal = _cel("metal", outline, 0.012)
	ink = _cel("ink", null)
	eye = CelMaterials.glow(colors["eye"], LIGHT_ENERGY)
	_lens.shader = preload("res://src/enemies/shared/lens.gdshader")
	_lens.set_shader_parameter("color", colors["eye"])
	_light()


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


func _cel(id: String, outline: Material, wear: float = 0.0) -> ShaderMaterial:
	var colors := ConfigService.enemy_palette
	var color: Color = colors.get("%s_%s" % [_kind, id], colors[id])
	var material := CelMaterials.cel(color, colors["shadow"], colors["rim"], outline, wear)
	if id != "ink":
		material.set_shader_parameter("metallic", METALLIC)
	return material
