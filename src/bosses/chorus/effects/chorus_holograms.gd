class_name ChorusHolograms
extends Node3D
## The holograms CHORUS casts: the model of a stage boss made of light, in the color of the chip that
## boss gives, crossing the room its own way. holograms.csv lists them.

const TABLE := "res://gamedata/bosses/chorus/holograms.csv"
## Seconds it takes to vanish at the end of the attack.
const FADE := 0.3
## Where they form, ahead of CHORUS and in front of its grille.
const AHEAD := 3.0
const DEPTH := 2.6
## Group of the meshes a model is cast without.
const LEFT_OUT := &"hologram_left_out"
## Paths on which they walk; on the others they hold their pose.
const WALKING: PackedStringArray = ["rush", "leap", "zigzag", "return", "wall"]

## In a fight: how far off its body the play plane is, how far ahead the room goes and where Hope stood
## when the cast began. A `span` of 0 casts them as the model viewer shows them.
var depth := DEPTH
var span := 0.0
var mark := 5.5
## What the hologram out now hurts, in world X and Y; empty while it does not.
var hurts := Rect2()

var _holders: Dictionary[String, Node3D] = {}
var _visuals: Dictionary[String, EnemyVisual] = {}
## The projection from the gem, and the mark on the floor under it.
var _cone: MeshInstance3D
var _mark: MeshInstance3D


static func load_rows() -> Array[Dictionary]:
	var schema: Array[ColumnSpec] = [ColumnSpec.id("boss"), ColumnSpec.text("chip"), ColumnSpec.text("path"),
		ColumnSpec.number("size", 0.1), ColumnSpec.number("fight_size", 0.1), ColumnSpec.number("hurt_width", 0.1),
		ColumnSpec.number("hurt_height", 0.1), ColumnSpec.number("hurt_foot", 0.0)]
	var errors: PackedStringArray = []
	var rows := CsvTableLoader.load_table(TABLE, schema, errors)
	for message in errors:
		push_error("Configuration error: " + message)
	return rows


func _init() -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 1.0
	cone.bottom_radius = 0.06
	cone.height = 1.0
	cone.cap_top = false
	cone.cap_bottom = false
	_cone = _add(cone, 0.3)
	var mark := TorusMesh.new()
	mark.inner_radius = 0.92
	mark.outer_radius = 1.0
	_mark = _add(mark, 1.0)


func pose(boss: ChorusVisual) -> void:
	# Straight in the world, however CHORUS is turned.
	rotation.y = -boss.rotation.y
	for holder: Node3D in _holders.values():
		holder.visible = false
	_cone.visible = false
	_mark.visible = false
	hurts = Rect2()
	var windup := boss.windup()
	var start := windup * 0.35
	var t := boss.time
	if boss.state != EnemyVisual.State.ATTACK or t < start:
		return
	var row := boss.rows[boss.attack]
	var path: String = row["path"]
	var size: float = row["size" if span <= 0.0 else "fight_size"]
	var color := ChipLoadout.color(row["chip"])
	var share := clampf((t - windup) / (boss.attack_time() - windup - FADE), 0.0, 1.0)
	var at := _reach(path, _path(path, share))
	var spot := Vector3(at.x * boss.facing, at.y, depth)
	# It unfolds out of the light; one that rises grows out of the floor instead.
	var formed := smoothstep(start, windup, t)
	if path == "rise":
		formed = smoothstep(windup, windup + 0.5, t)
	var gone := smoothstep(boss.attack_time() - FADE, boss.attack_time(), t)
	var wide := lerpf(1.5, 1.0, formed) * (1.0 - gone)
	var holder := _cast(row["boss"], color)
	holder.visible = true
	holder.position = spot
	holder.scale = Vector3(maxf(wide, 0.001), maxf(formed * (1.0 + gone), 0.001), maxf(wide, 0.001)) * size
	var visual: EnemyVisual = _visuals[row["boss"]]
	visual.facing = -boss.facing if path == "return" and share > 0.5 else boss.facing
	visual.state = EnemyVisual.State.MOVE if path in WALKING else EnemyVisual.State.IDLE
	visual.time = t
	visual.snap_heading()
	visual.advance(0.0)
	_mark.visible = true
	_mark.position = Vector3(spot.x, 0.05, depth)
	_mark.scale = Vector3.ONE * maxf(size * 2.3 * smoothstep(start, windup, t) * (1.0 - gone), 0.001)
	(_mark.material_override as ShaderMaterial).set_shader_parameter("color", color)
	if _dangerous(path, share, formed, gone):
		var width: float = row["hurt_width"]
		var foot := holder.global_position + Vector3(-width / 2.0, row["hurt_foot"], 0)
		hurts = Rect2(foot.x, foot.y, width, row["hurt_height"])
	# The beam from the gem that draws it.
	var strength := 1.0 - smoothstep(windup, windup + 0.35, t)
	if strength > 0.0:
		var from := to_local((boss.j["gem"] as Node3D).global_position)
		var along := spot + Vector3(0, 1.7 * size, 0) - from
		_cone.visible = true
		_cone.transform = Transform3D(Basis(Quaternion(Vector3.UP, along.normalized()))
			* Basis.from_scale(Vector3(size * 1.8, along.length(), size * 1.8)), from + along * 0.5)
		var material := _cone.material_override as ShaderMaterial
		material.set_shader_parameter("color", color)
		material.set_shader_parameter("strength", 0.3 * strength)


## Stretched over the whole room in a fight: what drops, rises or dives does it where Hope stood.
func _reach(path: String, at: Vector2) -> Vector2:
	if span <= 0.0:
		return at
	match path:
		"slam", "rise":
			return Vector2(mark, at.y)
		"dive":
			return Vector2(1.6 + (at.x - 1.6) * (mark - 1.6) / 7.0, at.y)
	var most: float = {"leap": 6.0, "zigzag": 6.0, "return": 3.8, "wall": 3.6}.get(path, 6.5)
	return Vector2(AHEAD + (at.x - AHEAD) * (span - AHEAD) / most, at.y)


## Once formed and until it fades; what drops or rises only while it is doing it.
func _dangerous(path: String, share: float, formed: float, gone: float) -> bool:
	if span <= 0.0 or gone > 0.2:
		return false
	match path:
		"slam":
			return share > 0.0 and share < 0.55
		"rise":
			return formed > 0.5 and share < 0.5
	return formed > 0.9 and share > 0.02


## Where a hologram is, ahead of CHORUS (x) and off the floor (y), `share` of the way through.
static func _path(path: String, share: float) -> Vector2:
	match path:
		"leap":
			return Vector2(AHEAD + 6.0 * share, absf(sin(share * TAU)) * 2.6)
		"dive":
			return Vector2(1.6 + 7.0 * share, 4.6 * (1.0 - share))
		"zigzag":
			return Vector2(AHEAD + 6.0 * share, pingpong(share * 4.0, 1.0) * 2.4)
		"slam":
			var fall := minf(share / 0.35, 1.0)
			return Vector2(5.5, 4.4 * (1.0 - fall * fall))
		"rise":
			return Vector2(5.5, 0.0)
		"return":
			return Vector2(AHEAD + 3.8 * sin(share * PI), 0.0)
		"wall":
			return Vector2(AHEAD + 3.6 * share, 0.0)
	return Vector2(AHEAD + 6.5 * share, 0.0)


## The hologram of `id`, made the first time it is cast.
func _cast(id: String, color: Color) -> Node3D:
	if not _holders.has(id):
		var holder := Node3D.new()
		add_child(holder)
		var visual := (load("res://src/bosses/%s/%s_visual.gd" % [id, id]) as GDScript).new() as EnemyVisual
		holder.add_child(visual)
		var light := CelMaterials.hologram(color, 1.0)
		for mesh: MeshInstance3D in visual.find_children("*", "MeshInstance3D", true, false):
			if mesh.is_in_group(LEFT_OUT):
				mesh.free()
				continue
			mesh.material_override = light
		_holders[id] = holder
		_visuals[id] = visual
	return _holders[id]


func _add(mesh: Mesh, strength: float) -> MeshInstance3D:
	var result := MeshInstance3D.new()
	result.mesh = mesh
	result.material_override = CelMaterials.hologram(Color.WHITE, strength)
	result.visible = false
	add_child(result)
	return result
