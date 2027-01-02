class_name CoreChamber
extends Node3D
## The chamber of the central core, behind the play plane: a dark void, the core hung in turning rings,
## the pylons that feed it and shards adrift. Its origin is on the floor under the gate. Only scenery:
## the fight against the core is still to be made.

## Depth of the void behind, and of the core.
const BACK := -7.0
const CORE_Z := -5.2
const CORE_HEIGHT := 3.6
const CORE_RADIUS := 1.7

## Of the room it takes over.
var width := 20.0
var _rings: Array[Node3D] = []
var _core := Node3D.new()
var _shards: Array[Node3D] = []
var _age := 0.0


func _ready() -> void:
	var palette := EnemyPalette.new("chorus", "boss")
	var energy: Color = ConfigService.enemy_palette["chorus_energy"]
	var middle := Vector3(width * 0.55, CORE_HEIGHT, CORE_Z)

	var dark := StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.albedo_color = energy.darkened(0.93)
	Shapes.box(self, Vector3(width + 30.0, 32.0, 0.1), Vector3(width / 2.0, 2.0, BACK), dark)

	_core.position = middle
	add_child(_core)
	Shapes.sphere(_core, CORE_RADIUS * 0.55, Vector3.ZERO, CelMaterials.glow(energy.lerp(Color.WHITE, 0.4), 2.6))
	Shapes.sphere(_core, CORE_RADIUS, Vector3.ZERO, CelMaterials.beam(energy, 0.25))
	for index in 3:
		var ring := Node3D.new()
		ring.position = middle
		add_child(ring)
		var mesh := TorusMesh.new()
		mesh.outer_radius = CORE_RADIUS + 0.65 + index * 0.6
		mesh.inner_radius = mesh.outer_radius - 0.18
		Shapes.add(ring, mesh, Vector3.ZERO, palette.metal if index != 1 else palette.armor)
		_rings.append(ring)

	var b := MeshBuilder.new()
	# Pylons at both sides, each feeding the core with a cable.
	for side: float in [-1.0, 1.0]:
		for step in 2:
			var x := middle.x + side * (5.0 + step * 4.0)
			var tall := 8.0 - step * 1.5
			var z := BACK + 0.9 + step * 0.4
			b.box(palette.frame, Vector3(1.1, tall, 0.8), MeshBuilder.place(x, tall / 2.0, z), 0.08)
			b.box(palette.armor, Vector3(1.4, 0.5, 1.0), MeshBuilder.place(x, 0.25, z), 0.06)
			b.box(palette.trim, Vector3(1.3, 0.35, 0.95), MeshBuilder.place(x, tall, z), 0.05)
			for level in 4:
				b.box(CelMaterials.glow(energy, 1.4), Vector3(0.5, 0.08, 0.05), MeshBuilder.place(x, 1.4 + level * 1.3, z + 0.43), 0.01)
			b.rod(palette.metal, Vector3(x, tall - 0.6, z + 0.2), middle + Vector3(side * 1.9, 0.6 - step * 1.4, -0.4), 0.09)
	# A dais under it all.
	b.box(palette.frame, Vector3(7.0, 0.5, 1.4), MeshBuilder.place(middle.x, 0.25, CORE_Z), 0.08)
	b.box(CelMaterials.glow(energy, 1.6), Vector3(6.4, 0.06, 0.05), MeshBuilder.place(middle.x, 0.46, CORE_Z + 0.73), 0.01)
	b.build(self)

	var random := RandomNumberGenerator.new()
	random.seed = 11
	for index in 16:
		var shard := Node3D.new()
		shard.position = middle + Vector3(random.randf_range(-9.0, 8.0), random.randf_range(-2.4, 4.0), random.randf_range(-1.2, 1.0))
		add_child(shard)
		Shapes.box(shard, Vector3(0.12, random.randf_range(0.3, 0.9), 0.12), Vector3.ZERO,
			palette.armor if index % 3 != 0 else CelMaterials.glow(energy, 1.8))
		shard.rotation = Vector3(random.randf() * TAU, 0, random.randf() * TAU)
		_shards.append(shard)

	var light := OmniLight3D.new()
	light.light_color = energy
	light.light_energy = 3.0
	light.omni_range = 16.0
	light.position = middle + Vector3(0, 0, 2.5)
	add_child(light)


func _process(delta: float) -> void:
	_age += delta
	_core.scale = Vector3.ONE * (1.0 + sin(_age * 2.6) * 0.07)
	for index in _rings.size():
		var way := -1.0 if index == 1 else 1.0
		# Faces the camera, then tumbles.
		_rings[index].rotation = Vector3(PI / 2.0 + sin(_age * (0.5 + index * 0.2)) * 0.7, _age * way * (0.5 - index * 0.1), 0)
	for index in _shards.size():
		_shards[index].position.y += sin(_age * 1.4 + index) * delta * 0.12
		_shards[index].rotation.z += delta * 0.4
