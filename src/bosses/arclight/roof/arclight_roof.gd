class_name ArclightRoof
extends Node3D
## The Tesla coils ARCLIGHT fires from the roof of its arena. They hang there dark: one that lights up is
## about to fire. Placed in world coordinates.

## Size of a coil against the ones on its back as modeled.
const SCALE := 0.7
## Brightness of one against a lit coil of its back: dark, as it lights up, full and firing.
const DARK := 0.12
const LIGHTING := 1.5
const FULL := 2.8
const FIRING := 3.6
## Radius of the light around a lit one, in measures of the coil.
const GLOW := 2.6
## Seconds an arc from ARCLIGHT stays on the coil it lights, and a coil takes to go dark again.
const LINK := 0.28
const COOLS := 0.35


class Coil:
	var orb: ShaderMaterial
	var strip: ShaderMaterial
	var current: CoilCurrent
	var halo: MeshInstance3D
	var lamp: OmniLight3D
	## Seconds since it was lit, and how long it takes to fire; INF while it is dark.
	var since := INF
	var warn := 0.0


## Where the coils hang along the arena.
var spots: PackedFloat32Array = []
## Width of the stretch of floor under each one.
var span: float
var _top: float
var _boss: ArclightVisual
var _coils: Array[Coil] = []
var _bolts: ArclightLightning


func _init(boss: ArclightVisual, left: float, right: float, top: float, count: int) -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_boss = boss
	_top = top
	span = (right - left) / count
	var color := boss.tone("energy")
	_bolts = ArclightLightning.new(color, ArclightLightning.BOLT_ENERGY)
	add_child(_bolts)
	var b := MeshBuilder.new()
	for index in count:
		spots.append(left + span * (index + 0.5))
		var holder := Node3D.new()
		holder.position.x = spots[index]
		holder.rotation.z = PI
		holder.scale = Vector3.ONE * SCALE
		add_child(holder)
		var coil := Coil.new()
		coil.orb = CelMaterials.glow(color, 0.0)
		coil.strip = CelMaterials.glow(color, 0.0)
		ArclightCoil.shape(b, boss, coil.orb, coil.strip)
		b.build(holder)
		coil.current = CoilCurrent.new(color)
		holder.add_child(coil.current)
		coil.halo = Shapes.sphere(holder, GLOW, ArclightCoil.TIP + Vector3(0, -0.35, 0), CelMaterials.beam(color, 0.0))
		coil.lamp = OmniLight3D.new()
		coil.lamp.position = ArclightCoil.TIP + Vector3(0, 0.1, 1.1)
		coil.lamp.light_color = color
		coil.lamp.omni_range = 4.5
		coil.lamp.light_specular = 0.0
		holder.add_child(coil.lamp)
		_light(coil, DARK, 0.0)
		_coils.append(coil)


func _ready() -> void:
	global_position = Vector3(0, _top, 0)


## The lit tip of a coil.
func tip(index: int) -> Vector3:
	return Vector3(spots[index], _top - ArclightCoil.TIP.y * SCALE, 0)


## The coil over `x`.
func over(x: float) -> int:
	return clampi(int((x - spots[0]) / span + 0.5), 0, spots.size() - 1)


## ARCLIGHT lights a coil, which fires `warn` seconds later.
func light(index: int, warn: float) -> void:
	_coils[index].since = 0.0
	_coils[index].warn = warn


## All of them dark at once.
func douse() -> void:
	for coil in _coils:
		coil.since = INF
		coil.current.update(0.0, -1.0)
		_light(coil, DARK, 0.0)
	_bolts.douse()


func _physics_process(delta: float) -> void:
	var due := _bolts.due(delta)
	for index in _coils.size():
		var coil := _coils[index]
		if coil.since == INF:
			continue
		coil.since += delta
		var fired := coil.since - coil.warn
		if fired > COOLS:
			coil.since = INF
			coil.current.update(0.0, -1.0)
			_light(coil, DARK, 0.0)
			continue
		if fired < 0.0:
			var share := coil.since / coil.warn
			_light(coil, lerpf(LIGHTING, FULL, share) * (0.85 + 0.15 * sin(coil.since * 60.0)), lerpf(0.6, 1.0, share))
			coil.current.update(delta, share)
			if due:
				_crackle(index, coil.since)
		else:
			var left := 1.0 - fired / COOLS
			_light(coil, lerpf(DARK, FIRING, left), left)
			coil.current.update(delta, left)
	if due:
		_bolts.flash()


## The arc that lights it, off both coils of its back, and the sparks around its cap.
func _crackle(index: int, since: float) -> void:
	var at := tip(index)
	if since < LINK:
		for side in 2:
			_bolts.thread(_boss.coil_tip(side), at, ArclightLightning.BOLT, 0.45, ArclightLightning.BOLT_FORKS)
	for arc in 2:
		var way := Vector2.from_angle(randf() * TAU) * randf_range(0.3, 0.55)
		_bolts.thread(at + Vector3(0, 0.1, 0.1), at + Vector3(way.x, way.y * 0.6, 0.15), 0.04, 0.1)


func _light(coil: Coil, energy: float, halo: float) -> void:
	coil.orb.set_shader_parameter("energy", ArclightCoil.ORB * energy)
	coil.strip.set_shader_parameter("energy", ArclightCoil.STRIP * energy)
	coil.halo.visible = halo > 0.0
	(coil.halo.material_override as ShaderMaterial).set_shader_parameter("energy", halo * 1.1)
	coil.lamp.visible = halo > 0.0
	coil.lamp.light_energy = halo * 4.5
