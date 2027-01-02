class_name HealthCapsuleVisual
extends ItemVisual
## A robotic capsule with a glowing core. Higher tiers add a band, fins, and a cage with a halo.

var definition: HealthCapsuleDefinition
const MOTES := 16

## Top and bottom caps, which fly apart on pickup, and everything between them.
var _caps: Array[Node3D] = [Node3D.new(), Node3D.new()]
var _body := Node3D.new()
var _motes: Array[MeshInstance3D] = []
var _halo: MeshInstance3D


func _init(capsule: HealthCapsuleDefinition) -> void:
	definition = capsule


func _build(root: Node3D) -> void:
	var h := definition.height
	var tier := definition.tier
	_color = definition.color
	_size = h
	# Caps and fins in metal of the energy color; collars and bands in grey.
	var armor := _metal(definition.color.darkened(definition.metal_shade))
	var frame := _metal(definition.ring_color, "steel")
	root.add_child(_body)
	var b := MeshBuilder.new()
	for index in 2:
		var side := 1.0 if index == 0 else -1.0
		# Domed metal cap with a collar.
		b.loft(armor, [
			Vector4(side * 0.27 * h, 0.25 * h, 0.25 * h, 0), Vector4(side * 0.38 * h, 0.24 * h, 0.24 * h, 0),
			Vector4(side * 0.46 * h, 0.17 * h, 0.17 * h, 0), Vector4(side * 0.5 * h, 0.08 * h, 0.08 * h, 0)], 10)
		b.cylinder(frame, 0.265 * h, 0.05 * h, MeshBuilder.place(0, side * 0.27 * h, 0), 10)
		# Bolts round the collar and the seam of the dome.
		EnemyParts.collar(b, frame, MeshBuilder.place(0, side * 0.27 * h, 0), 0.252 * h, 10, 0.016 * h)
		b.loft(frame, [Vector4(side * 0.376 * h, 0.244 * h, 0.244 * h, 0), Vector4(side * 0.392 * h, 0.236 * h, 0.236 * h, 0)], 10)
		root.add_child(_caps[index])
		b.build(_caps[index])
	var tube := CylinderMesh.new()
	tube.top_radius = 0.21 * h
	tube.bottom_radius = 0.21 * h
	tube.height = 0.54 * h
	tube.radial_segments = 16
	Shapes.add(_body, tube, Vector3.ZERO, ItemMaterials.glass(definition.color, tube.height))
	var mote := _ball(0.022 * h)
	var bright := CelMaterials.glow(definition.color.lightened(0.75), 1.8)
	for index in MOTES:
		_motes.append(Shapes.add(_body, mote, Vector3.ZERO, bright))
	if tier == 2:
		b.cylinder(frame, 0.235 * h, 0.09 * h, Transform3D.IDENTITY, 10)
	elif tier >= 3:
		for side: float in [-1.0, 1.0]:
			b.cylinder(frame, 0.235 * h, 0.05 * h, MeshBuilder.place(0, side * 0.1 * h, 0), 10)
			b.plate(armor, MeshBuilder.outline([0.2 * h, 0.22 * h, 0.4 * h, 0.34 * h, 0.36 * h, -0.2 * h, 0.2 * h, -0.26 * h], side),
				0.08 * h, Transform3D.IDENTITY, 0.012 * h)
	if tier >= 4:
		# Cage bars in front of and behind the core.
		for turn: float in [0.0, PI]:
			for x: float in [-0.09, 0.09]:
				b.box(armor, Vector3(0.05 * h, 0.56 * h, 0.04 * h), Transform3D(Basis(Vector3.UP, turn)) * MeshBuilder.place(x * h, 0, 0.215 * h), 0.008 * h)
	if tier >= 2:
		b.build(_body)
	if tier >= 4:
		var ring := TorusMesh.new()
		ring.inner_radius = 0.47 * h
		ring.outer_radius = 0.5 * h
		_halo = Shapes.add(root, ring, Vector3.ZERO, CelMaterials.glow(definition.color, 1.3))


func _animate(at: float) -> void:
	var h := definition.height
	for index in MOTES:
		# Each rises at its own pace while circling, and shrinks away at the ends of the tube.
		var seed_value := fmod(index * 0.618, 1.0)
		var rise := fmod(seed_value * 7.0 + at * (0.18 + 0.2 * seed_value), 1.0)
		var angle := index * 2.4 + at * (0.6 + seed_value)
		var radius := (0.05 + 0.13 * fmod(index * 0.377, 1.0)) * h
		_motes[index].position = Vector3(cos(angle) * radius, (rise - 0.5) * 0.48 * h, sin(angle) * radius)
		_motes[index].scale = Vector3.ONE * (0.4 + sin(rise * PI))
	if _halo != null:
		_halo.rotation = Vector3(0.35, at * 2.0, 0.2)


func _burst(amount: float) -> void:
	var h := definition.height
	var away := 1.0 - pow(1.0 - amount, 3.0)
	for index in 2:
		var side := 1.0 if index == 0 else -1.0
		_caps[index].position.y = side * away * h * 0.8
		_caps[index].rotation.z = side * away * 0.9
		_caps[index].scale = Vector3.ONE * clampf((1.0 - amount) * 2.5, 0.01, 1.0)
	_body.scale = Vector3.ONE * maxf(1.0 - amount * 4.0, 0.01)
	if _halo != null:
		_halo.scale = Vector3.ONE * maxf(1.0 - amount * 4.0, 0.01)


func _metal(color: Color, material_kind: String = "paint") -> ShaderMaterial:
	return ItemMaterials.metal(color, definition.color, material_kind)
