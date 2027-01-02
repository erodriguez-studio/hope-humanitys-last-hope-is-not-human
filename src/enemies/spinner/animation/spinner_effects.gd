class_name SpinnerEffects
extends RefCounted
## What the spinner leaves around it: the smear of its blades, the sparks as they rev up, the flame of
## its nozzle and the streak of its dash. Looks only.

const ARC_STEPS := 10
## Inner and outer radius of the smear behind each blade, where its tip is and how far back it reaches.
const ARC_REACH := Vector2(0.42, 0.61)
const ARC_FROM := -0.33
const ARC_SWEEP := 1.15
const STREAK_STEPS := 8
## Longest the streak of the dash gets, and how long it takes to fade once stopped.
const STREAK := 1.7
const STREAK_FADE := 0.16
const FLAME := 0.14
const SPARK := Color("ffd27a")

var _blur: MeshInstance3D
var _streak: MeshInstance3D
var _flame := Node3D.new()
var _fire := MeshInstance3D.new()
var _sparks := CPUParticles3D.new()


func _init(visual: Node3D, body: Node3D, parts: SpinnerModel.Parts) -> void:
	var color: Color = ConfigService.enemy_palette["eye"]
	_blur = _light(_arcs(color))
	parts.rotor.add_child(_blur)
	_streak = _light(_lanes(color))
	visual.add_child(_streak)
	_build_flame(color)
	body.add_child(_flame)
	_build_sparks()
	parts.mount.add_child(_sparks)


## The meshes of light, which take no part in the white blink of a hit.
func lights() -> Array[MeshInstance3D]:
	return [_blur, _streak, _fire]


## `charge` is how fast the blades run, 0 at rest and 1 flat out.
func update(spinner: SpinnerVisual, charge: float) -> void:
	var values := ConfigService.spinner
	var alive := spinner.state != EnemyVisual.State.DEATH
	var since := spinner.time - values.attack_windup if spinner.state == EnemyVisual.State.ATTACK else -1.0
	_blur.visible = alive
	(_blur.material_override as StandardMaterial3D).albedo_color.a = lerpf(0.25, 1.0, charge)
	_flame.visible = alive
	_flame.scale.y = (1.0 + charge * 0.9) * (0.85 + 0.15 * sin(spinner.time * 53.0))
	_sparks.emitting = spinner.state == EnemyVisual.State.ATTACK and since < spinner.dash_time and charge > 0.35
	var strength := 0.0 if since < 0.0 else 1.0 - clampf((since - spinner.dash_time) / STREAK_FADE, 0.0, 1.0)
	_streak.visible = strength > 0.0
	if not _streak.visible:
		return
	_streak.position = spinner.body.position + Vector3(0, 0, -0.12)
	_streak.rotation.z = spinner.aim.angle()
	_streak.scale.x = clampf(minf(since, spinner.dash_time) * values.dash_speed, 0.01, STREAK)
	(_streak.material_override as StandardMaterial3D).albedo_color.a = strength


func _build_flame(color: Color) -> void:
	var cone := CylinderMesh.new()
	# Upside down, so the tip that fades is the one farthest from the nozzle.
	cone.bottom_radius = 0.055
	cone.top_radius = 0.004
	cone.height = FLAME
	cone.radial_segments = 12
	cone.rings = 1
	cone.cap_top = false
	cone.cap_bottom = false
	_fire.mesh = cone
	_fire.material_override = CelMaterials.beam(color, 0.35, FLAME)
	_fire.position.y = -FLAME / 2.0
	_fire.rotation.x = PI
	_flame.position = Vector3(0, -0.28, SpinnerModel.HUB.z)
	_flame.add_child(_fire)


func _build_sparks() -> void:
	var bit := BoxMesh.new()
	bit.size = Vector3(0.01, 0.055, 0.01)
	bit.material = CelMaterials.glow(SPARK, 2.0)
	_sparks.mesh = bit
	_sparks.amount = 18
	_sparks.lifetime = 0.22
	_sparks.emitting = false
	_sparks.local_coords = false
	_sparks.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	_sparks.emission_ring_axis = Vector3.UP
	_sparks.emission_ring_radius = ARC_REACH.y
	_sparks.emission_ring_inner_radius = ARC_REACH.x
	_sparks.emission_ring_height = 0.02
	_sparks.spread = 180.0
	_sparks.initial_velocity_min = 0.8
	_sparks.initial_velocity_max = 2.4
	_sparks.gravity = Vector3(0, -6.0, 0)
	_sparks.particle_flag_align_y = true


## A fading arc behind each blade, flat like the wheel.
static func _arcs(color: Color) -> ArrayMesh:
	var strips := []
	for blade in SpinnerModel.BLADES:
		var stations := []
		for step in ARC_STEPS + 1:
			var share := float(step) / ARC_STEPS
			var angle := TAU * blade / SpinnerModel.BLADES + ARC_FROM + ARC_SWEEP * share
			var out := Vector3(cos(angle), 0, -sin(angle))
			var left := 1.0 - share
			stations.append([out * lerpf(ARC_REACH.x, ARC_REACH.y - 0.03, share), out * ARC_REACH.y,
				Color(color, 0.0), Color(color.lerp(Color.WHITE, left * 0.5), left * left)])
		strips.append(stations)
	return _strips(strips)


## Three lanes of light one unit long toward -X: the wide one of the core and one off each side.
static func _lanes(color: Color) -> ArrayMesh:
	var strips := []
	# Height, half width and opacity.
	for lane: Vector3 in [Vector3(0.0, 0.14, 0.5), Vector3(0.17, 0.016, 0.9), Vector3(-0.2, 0.016, 0.9)]:
		var stations := []
		for step in STREAK_STEPS + 1:
			var share := float(step) / STREAK_STEPS
			var half := lane.y * (1.0 - share * 0.85)
			var tint := Color(color.lerp(Color.WHITE, (1.0 - share) * 0.4), lane.z * (1.0 - share))
			stations.append([Vector3(-share, lane.x - half, 0), Vector3(-share, lane.x + half, 0), tint, tint])
		strips.append(stations)
	return _strips(strips)


## Each strip is a list of [one edge, other edge, color, color] along it.
static func _strips(strips: Array) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var colors := PackedColorArray()
	for stations: Array in strips:
		for step in stations.size() - 1:
			var near: Array = stations[step]
			var far: Array = stations[step + 1]
			for corner: Array in [[near, 0], [near, 1], [far, 1], [near, 0], [far, 1], [far, 0]]:
				vertices.append(corner[0][corner[1]])
				colors.append(corner[0][corner[1] + 2])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result


static func _light(mesh: ArrayMesh) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo = true
	var result := MeshInstance3D.new()
	result.mesh = mesh
	result.material_override = material
	return result
