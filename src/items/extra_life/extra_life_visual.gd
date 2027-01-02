class_name ExtraLifeVisual
extends ItemVisual
## Hope's own head, built by HopeHead, over a cyan halo.

var _halo := MeshInstance3D.new()


func _build(root: Node3D) -> void:
	var definition := ConfigService.extra_life
	_color = ConfigService.palette["light"]
	_size = definition.halo_radius * 1.6
	var holder := Node3D.new()
	holder.scale = Vector3.ONE * definition.head_scale
	root.add_child(holder)
	var rig := HopeRig.new(holder)
	HopeHead.build(rig, HopePalette.new("item"))
	# Puts the middle of the helmet on the item's centre.
	rig.hips.position.y = -0.66
	_halo.mesh = _ball(definition.halo_radius)
	_halo.material_override = CelMaterials.beam(_color, 0.1)
	_halo.position.z = -0.5
	add_child(_halo)


func advance(delta: float) -> void:
	super(delta)
	# Sways instead of turning round, so the face is always recognizable.
	_pivot.rotation.y = sin(_time * TAU / ConfigService.item.spin_time) * 0.8
	_halo.visible = not is_collected()
