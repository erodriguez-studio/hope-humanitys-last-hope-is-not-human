class_name SmokePlume
extends Node3D
## Smoke from a live enemy. Its wisps are children, so the column always rises from the body and
## moves with it instead of being left behind. Scale the node to fit the body.

const SHADER := preload("plume.gdshader")

## Off, the wisps already in the air finish and the column frees itself.
var emitting := true
## Half width and half depth of the body: wisps are born all around it, in front too.
var radius := Vector2(0.3, 0.3)
var _wisps: Array[MeshInstance3D] = []
var _ages := PackedFloat32Array()
var _velocities := PackedVector2Array()
var _sizes := PackedFloat32Array()
var _spins := PackedFloat32Array()
var _fade := Gradient.new()
var _size: float
var _lifetime: float
var _speed: float
var _lift: float
var _spread: float


static func create(parent: Node3D, amount: int, size: float, color: Color) -> SmokePlume:
	var plume := SmokePlume.new()
	plume._build(amount, size, color)
	plume.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	parent.add_child(plume)
	return plume


func _build(amount: int, size: float, color: Color) -> void:
	var values := preload("settings.gd").read()
	var samples: int = values["smoke_samples"]
	_size = size
	_lifetime = values["smoke_lifetime"]
	_speed = values["smoke_speed"]
	_lift = values["smoke_lift"]
	_spread = deg_to_rad(values["smoke_spread"])
	var alpha: float = color.a * values["smoke_opacity"] / samples
	_fade.offsets = PackedFloat32Array([0.0, 0.14, 0.4, 0.72, 1.0])
	_fade.colors = PackedColorArray([Color(color, 0.0), Color(color, alpha * 0.65),
		Color(color, alpha), Color(color.lightened(0.12), alpha * 0.48), Color(color.lightened(0.22), 0.0)])
	var quad := QuadMesh.new()
	quad.material = ShaderMaterial.new()
	quad.material.shader = SHADER
	for i in amount * samples:
		var wisp := MeshInstance3D.new()
		wisp.mesh = quad
		wisp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wisp.visible = false
		wisp.set_instance_shader_parameter("seed", i * 13.73)
		add_child(wisp)
		_wisps.append(wisp)
		# Negative ages stagger the births over one lifetime.
		_ages.append(-_lifetime * i / (amount * samples))
	_velocities.resize(_wisps.size())
	_sizes.resize(_wisps.size())
	_spins.resize(_wisps.size())


func _process(delta: float) -> void:
	var alive := false
	for i in _wisps.size():
		var wisp := _wisps[i]
		var before := _ages[i]
		var age := before + delta
		if (before <= 0.0 and age > 0.0) or age >= _lifetime:
			age = fmod(age, _lifetime)
			if emitting:
				_birth(i)
			else:
				wisp.visible = false
				_ages[i] = -INF
				continue
		_ages[i] = age
		if age <= 0.0 or not wisp.visible:
			continue
		alive = true
		var share := age / _lifetime
		_velocities[i].y += _lift * delta
		wisp.position += Vector3(_velocities[i].x, _velocities[i].y, 0) * delta
		wisp.rotate_z(_spins[i] * delta)
		var grow := lerpf(0.4, 1.15, share / 0.35) if share < 0.35 else lerpf(1.15, 2.4, (share - 0.35) / 0.65)
		# Scaled after turning, so the basis keeps no skew.
		wisp.scale = Vector3.ONE * _sizes[i] * grow
		wisp.set_instance_shader_parameter("age", share)
		wisp.set_instance_shader_parameter("tint", _fade.sample(share))
	if not emitting and not alive:
		queue_free()


func _birth(i: int) -> void:
	var wisp := _wisps[i]
	# Spread evenly over the ellipse seen from above.
	var around := Vector2.from_angle(randf() * TAU) * sqrt(randf()) * radius
	wisp.position = Vector3(around.x, randf_range(-1.0, 1.0) * _size * 0.11, around.y)
	wisp.rotation = Vector3(0, 0, randf() * TAU)
	wisp.visible = true
	_velocities[i] = Vector2(0, _speed * randf_range(0.85, 1.15)).rotated(randf_range(-_spread, _spread))
	_sizes[i] = _size * randf_range(0.78, 1.0)
	_spins[i] = deg_to_rad(randf_range(-75.0, 75.0))
