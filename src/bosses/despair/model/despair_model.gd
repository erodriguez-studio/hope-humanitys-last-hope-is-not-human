class_name DespairModel
## DESPAIR is Hope's in-game model in the colors of the infection, with the veins the virus left on it.


static func build(boss: DespairVisual) -> void:
	var size := boss.v("size")
	var hope := HopeVisual.new()
	var palette := _paint(boss, size)
	hope.palette = palette
	boss.body.add_child(hope)
	hope.scale = Vector3.ONE * size
	boss.hope = hope
	# It has lost the cloth that hangs from her belt.
	hope.rig().cloth[0].visible = false
	boss.vein_material = boss.shine("energy", 1.8)
	_match_shoulders(hope.rig())
	var wrist := hope.rig().wrists[1]
	for child in wrist.get_children():
		if child is MeshInstance3D:
			boss.open_hand.append(child as MeshInstance3D)
	boss.fist = DespairFist.build(wrist, palette)
	var b := MeshBuilder.new()
	DespairVeins.build(b, hope.rig(), boss.vein_material)


## Its left shoulder is the mirror image of its right one.
static func _match_shoulders(rig: HopeRig) -> void:
	for child in rig.shoulders[1].get_children():
		if child is MeshInstance3D:
			child.free()
	for child in rig.shoulders[0].get_children():
		var part := child as MeshInstance3D
		if part != null:
			var copy := part.duplicate() as MeshInstance3D
			copy.transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1))) * part.transform
			rig.shoulders[1].add_child(copy)


static func _paint(boss: DespairVisual, size: float) -> HopePalette:
	var paint := HopePalette.new("boss")
	var energy := boss.tone("energy")
	for entry: Array in [[paint.armor, "armor"], [paint.frame, "frame"], [paint.suit, "frame"], [paint.orange, "accent"],
			[paint.cloth, "accent"]]:
		var material := entry[0] as ShaderMaterial
		material.set_shader_parameter("base", boss.tone(entry[1]))
		material.set_shader_parameter("corrupt", energy)
		Finish.outline(material, Finish.OUTLINE / size)
	for glow: ShaderMaterial in [paint.light, paint.core_light, paint.cannon_light]:
		glow.set_shader_parameter("color", energy)
	return paint
