class_name ChorusLamps
## The lamps that light CHORUS: a warm key from high to one side that casts its shadows, a cool fill
## from the other, a corrupted light behind the head and the one the gem gives off.


static func build(boss: ChorusVisual) -> void:
	var key := SpotLight3D.new()
	key.position = Vector3(-6.0, 7.5, 8.0)
	key.basis = Basis.looking_at(Vector3(-0.3, 1.6, 0) - key.position)
	key.light_color = Color(1.0, 0.93, 0.85)
	key.light_energy = 2.5
	key.spot_range = 24.0
	key.spot_attenuation = 0.0
	key.spot_angle = 40.0
	key.spot_angle_attenuation = 0.4
	key.shadow_enabled = true
	key.shadow_blur = 1.4
	boss.add_child(key)
	_omni(boss, Vector3(6.5, 2.4, 4.5), Color(0.45, 0.6, 1.0), 0.75, 18.0, 0.2)
	_omni(boss, Vector3(0.8, 3.6, -1.9), boss.tone("energy"), 1.8, 5.5, 1.0)
	var head: Node3D = boss.j["head"]
	boss.gem_lamp = _omni(head, ChorusGem.AT + Vector3(0, 0, 0.75), boss.tone("energy"), 1.0, 4.0, 1.0)


static func _omni(parent: Node3D, at: Vector3, color: Color, energy: float, reach: float, falloff: float) -> OmniLight3D:
	var result := OmniLight3D.new()
	result.position = at
	result.light_color = color
	result.light_energy = energy
	result.omni_range = reach
	result.omni_attenuation = falloff
	parent.add_child(result)
	return result
