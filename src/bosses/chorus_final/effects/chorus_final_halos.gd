class_name ChorusFinalHalos
extends Node3D
## The light of its death: rings that break out of the gem one after another, rays that grow from it, a
## burst for each orb and, as it comes apart, a great flash with three halos and a shower of sparks.

## When each small ring leaves, before the burst.
const RINGS: PackedFloat32Array = [0.55, 1.05, 1.5, 1.9, 2.25, 2.55, 2.8]
## The great halos of the burst: delay after it, final radius and tilt.
const GREAT: Array = [[0.0, 11.0, Vector3(1.571, 0, 0)], [0.18, 8.5, Vector3(1.571, 0, 0.9)], [0.36, 13.0, Vector3(0.35, 0, -0.25)]]
const RAYS := 11

var _rings: Array[MeshInstance3D] = []
var _great: Array[MeshInstance3D] = []
var _rays: Array[Node3D] = []
var _ray_material: ShaderMaterial
var _flash: MeshInstance3D
var _core: MeshInstance3D
## The flash and ring of each orb bursting, and where it did.
var _pops: Array[MeshInstance3D] = []
var _pop_rings: Array[MeshInstance3D] = []
var _popped: Array[Vector3] = []
var _sparks := CPUParticles3D.new()
var _sparked := false


func _init(color: Color) -> void:
	var pale := color.lerp(Color.WHITE, 0.18)
	var torus := TorusMesh.new()
	torus.inner_radius = 0.93
	torus.outer_radius = 1.07
	torus.rings = 64
	for index in RINGS.size():
		_rings.append(Shapes.add(self, torus, Vector3.ZERO, CelMaterials.beam(pale if index % 2 == 0 else color, 0.2)))
	for index in GREAT.size():
		_great.append(Shapes.add(self, torus, Vector3.ZERO, CelMaterials.beam(pale, 0.24)))
	_ray_material = CelMaterials.beam(pale, 0.22)
	var ray := CylinderMesh.new()
	ray.bottom_radius = 0.02
	ray.top_radius = 0.16
	ray.height = 1.0
	ray.cap_top = false
	ray.cap_bottom = false
	for index in RAYS:
		var holder := Node3D.new()
		add_child(holder)
		Shapes.add(holder, ray, Vector3(0, 0.5, 0), _ray_material)
		_rays.append(holder)
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	_flash = Shapes.add(self, ball, Vector3.ZERO, CelMaterials.beam(pale, 0.3))
	_core = Shapes.add(self, ball, Vector3.ZERO, CelMaterials.beam(Color.WHITE.lerp(color, 0.25), 0.55))
	for index in ChorusFinalDeath.ORB_BURSTS.size():
		_pops.append(Shapes.add(self, ball, Vector3.ZERO, CelMaterials.beam(pale, 0.35)))
		_pop_rings.append(Shapes.add(self, torus, Vector3.ZERO, CelMaterials.beam(color, 0.2)))
		_popped.append(Vector3.ZERO)
	var spark := SphereMesh.new()
	spark.radius = 0.035
	spark.height = 0.28
	spark.radial_segments = 6
	spark.rings = 3
	spark.material = CelMaterials.glow(pale, 2.2)
	_sparks.mesh = spark
	_sparks.emitting = false
	_sparks.one_shot = true
	_sparks.amount = 90
	_sparks.lifetime = 1.3
	_sparks.explosiveness = 0.96
	_sparks.local_coords = false
	_sparks.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_sparks.particle_flag_align_y = true
	_sparks.spread = 180.0
	_sparks.initial_velocity_min = 3.0
	_sparks.initial_velocity_max = 11.0
	_sparks.damping_min = 2.0
	_sparks.damping_max = 5.0
	_sparks.gravity = Vector3(0, -6.0, 0)
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 1))
	shrink.add_point(Vector2(1, 0))
	_sparks.scale_amount_curve = shrink
	add_child(_sparks)
	visible = false


func pose(boss: ChorusFinalVisual) -> void:
	visible = boss.state == EnemyVisual.State.DEATH
	if not visible:
		_sparked = false
		return
	var t := boss.time
	var burst := boss.blast_at()
	var since := t - burst
	# Straight in the world, centred where the gem was last.
	rotation.y = -boss.rotation.y
	if since < 0.0:
		position = boss.to_local(boss.j["gem"].global_position)
	for index in _rings.size():
		var age := t - RINGS[index]
		var ring := _rings[index]
		ring.visible = age >= 0.0 and age < 0.75
		if not ring.visible:
			continue
		var share := age / 0.75
		var radius := lerpf(0.15, 2.2 + index * 0.28, sqrt(share))
		var lean := Vector3(1.571 + sin(index * 2.4) * 0.5, 0, sin(index * 4.1) * 0.6)
		ring.basis = Basis.from_euler(lean) * Basis.from_scale(Vector3(radius, radius * 0.6, radius))
		_light(ring, 2.6 * (1.0 - share))
	for index in _great.size():
		var age := since - float(GREAT[index][0])
		var ring := _great[index]
		ring.visible = age >= 0.0 and age < 1.5
		if not ring.visible:
			continue
		var share := age / 1.5
		var radius := lerpf(0.3, float(GREAT[index][1]), 1.0 - (1.0 - share) * (1.0 - share))
		ring.basis = Basis.from_euler(GREAT[index][2]) * Basis.from_scale(Vector3(radius, radius * 0.35, radius))
		_light(ring, 2.8 * (1.0 - share))
	_orb_bursts(boss)
	if since >= 0.0 and not _sparked:
		_sparked = true
		_sparks.restart()
	var grow := boss.dying(1.1, burst)
	var fade := 1.0 - smoothstep(0.0, 0.7, since)
	_ray_material.set_shader_parameter("energy", grow * fade * (1.6 + sin(t * 33.0) * 0.4))
	for index in _rays.size():
		var holder := _rays[index]
		holder.visible = grow > 0.01 and fade > 0.01
		var turn := TAU * index / RAYS + t * (0.5 if index % 2 == 0 else -0.35)
		var length := grow * (1.6 + fposmod(index * 0.618, 1.0) * 2.4) * (1.0 + maxf(since, 0.0) * 4.0)
		holder.basis = (Basis(Vector3.UP, sin(index * 3.3) * 0.9) * Basis(Vector3.BACK, turn)
			* Basis.from_scale(Vector3(1.0 + grow, maxf(length, 0.001), 1.0 + grow)))
	_flash.visible = since >= 0.0 and since < 0.9
	_flash.scale = Vector3.ONE * (0.4 + 3.4 * sqrt(clampf(since / 0.45, 0.0, 1.0)))
	_light(_flash, 1.9 * (1.0 - clampf(since / 0.9, 0.0, 1.0)))
	# The light gathering in the gem before it lets go.
	_core.visible = grow > 0.01 and since < 0.35
	_core.scale = Vector3.ONE * (0.12 + grow * 0.5 + maxf(since, 0.0) * 5.0)
	_light(_core, grow * 1.5 * (1.0 - clampf(since / 0.35, 0.0, 1.0)))


## Orb `index` bursts at `at`, a point of the boss.
func pop(boss: ChorusFinalVisual, index: int, at: Vector3) -> void:
	_popped[index] = boss.to_global(at)


func _orb_bursts(boss: ChorusFinalVisual) -> void:
	for index in _pops.size():
		var age := boss.time - ChorusFinalDeath.ORB_BURSTS[index]
		var live := age >= 0.0 and age < 0.5
		_pops[index].visible = live
		_pop_rings[index].visible = live
		if not live:
			continue
		var share := age / 0.5
		_pops[index].position = to_local(_popped[index])
		_pops[index].scale = Vector3.ONE * (0.15 + 0.75 * sqrt(share))
		_light(_pops[index], 2.4 * (1.0 - share))
		var radius := 0.2 + 1.1 * sqrt(share)
		_pop_rings[index].transform = Transform3D(Basis(Vector3.RIGHT, PI / 2.0) * Basis.from_scale(Vector3(radius, radius, radius)),
			to_local(_popped[index]))
		_light(_pop_rings[index], 2.0 * (1.0 - share))


static func _light(mesh: MeshInstance3D, energy: float) -> void:
	(mesh.material_override as ShaderMaterial).set_shader_parameter("energy", energy)
