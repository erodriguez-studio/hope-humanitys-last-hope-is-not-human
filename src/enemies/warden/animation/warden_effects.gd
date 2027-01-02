class_name WardenEffects
extends RefCounted
## Light of the Warden's weapons: the flash of the machine gun, the pilot flame and the jet of the
## flamethrower. They are not parts, so they come off while it is blown apart.

var _flash := Node3D.new()
var _pilot := Node3D.new()
var _jet := CPUParticles3D.new()
var _glow := OmniLight3D.new()
var _homes: Array[Node3D] = []


func _init(rig: WardenRig) -> void:
	var color: Color = ConfigService.enemy_palette["warden_flame"]
	var b := MeshBuilder.new()
	b.ball(CelMaterials.glow(Color(1.0, 0.8, 0.35), 2.6), 0.15, Transform3D.IDENTITY)
	b.build(_flash)
	_flash.position = WardenModel.GUN_MOUTH
	b.ball(CelMaterials.glow(color.lerp(Color.WHITE, 0.3), 2.4), 0.045, Transform3D.IDENTITY)
	b.build(_pilot)
	_pilot.position = WardenModel.FLAME_MOUTH + Vector3(0, -0.13, 0)
	_build_jet(color)
	_jet.position = WardenModel.FLAME_MOUTH
	_glow.light_color = color
	_glow.omni_range = 3.0
	_glow.position = WardenModel.FLAME_MOUTH + Vector3(0, 0, 0.8)
	_homes = [rig.arms[1], rig.arms[0], rig.arms[0], rig.arms[0]]
	attach()


## A cone of fire leaving the nozzle along +Z.
func _build_jet(color: Color) -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.vertex_color_use_as_albedo = true
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.billboard_keep_scale = true
	material.albedo_texture = _soft_dot()
	var puff := QuadMesh.new()
	puff.size = Vector2(0.38, 0.38)
	puff.material = material
	_jet.mesh = puff
	_jet.amount = 100
	_jet.lifetime = 0.42
	_jet.emitting = false
	_jet.direction = Vector3(0, 0, 1)
	_jet.spread = 10.0
	_jet.initial_velocity_min = 5.5
	_jet.initial_velocity_max = 7.5
	_jet.gravity = Vector3(0, 1.2, 0)
	_jet.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var growth := Curve.new()
	growth.max_value = 2.4
	growth.add_point(Vector2(0, 0.45))
	growth.add_point(Vector2(1, 2.4))
	_jet.scale_amount_curve = growth
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.65, 1.0])
	ramp.colors = PackedColorArray([Color(1.0, 0.95, 0.6, 0.9), Color(color, 0.75),
		Color(color.darkened(0.45), 0.4), Color(color.darkened(0.8), 0.0)])
	_jet.color_ramp = ramp


## A round dot fading out to its rim.
func _soft_dot() -> GradientTexture2D:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	fade.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.75), Color(1, 1, 1, 0.0)])
	var dot := GradientTexture2D.new()
	dot.gradient = fade
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	return dot


func show(flash: float, firing: bool, heat: float) -> void:
	_flash.visible = flash > 0.0
	_flash.scale = Vector3.ONE * maxf(flash, 0.01)
	_pilot.scale = Vector3.ONE * (1.0 + heat * 1.4)
	_jet.emitting = firing
	_glow.light_energy = 2.2 if firing else heat * 0.8


func attach() -> void:
	var nodes := _nodes()
	for index in nodes.size():
		if nodes[index].get_parent() == null:
			_homes[index].add_child(nodes[index])


func detach() -> void:
	for node in _nodes():
		if node.get_parent() != null:
			node.get_parent().remove_child(node)


## Frees what is out of the tree, which nothing else would.
func release() -> void:
	for node: Variant in [_flash, _pilot, _jet, _glow]:
		if is_instance_valid(node) and node.get_parent() == null:
			node.free()


func _nodes() -> Array[Node3D]:
	return [_flash, _pilot, _jet, _glow]
