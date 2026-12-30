class_name Billboard
## A lattice billboard on concrete footings. Its torn poster still says what the city was told last.

const STEEL := Color(0.1, 0.125, 0.22)
const FRAME := Color(0.16, 0.19, 0.31)
const CONCRETE := Color(0.2, 0.21, 0.3)
const PRINT := Color(0.78, 0.82, 0.92)


static func build(root: Node3D, width: float, height: float, poster: PosterDefinition, random: RandomNumberGenerator) -> void:
	var panel := height * 0.5
	var foot := height - panel
	ContactShadow.add(root, Vector2(width * 1.1, 1.0), Vector3.ZERO)
	var frame := Sculpt.new()
	for side: float in [-0.36, 0.36]:
		var x := side * width
		frame.box(CONCRETE, Vector3(0.38, 0.22, 0.5), Vector3(x, 0.11, -0.1))
		frame.box(STEEL, Vector3(0.11, height - 0.1, 0.11), Vector3(x, (height - 0.1) / 2.0, -0.12))
	var half := width * 0.36
	var rise := (foot - 0.2) / 2.0
	for level in 2:
		var y := 0.22 + level * rise
		frame.rod(STEEL, Vector3(-half, y, -0.12), Vector3(half, y + rise, -0.12), 0.022)
		frame.rod(STEEL, Vector3(half, y, -0.12), Vector3(-half, y + rise, -0.12), 0.022)
	# Walkway under the panel.
	frame.box(FRAME, Vector3(width + 0.2, 0.07, 0.42), Vector3(0, foot - 0.08, 0.06))
	for index in int(width / 0.45) + 1:
		var x := -width / 2.0 + index * 0.45
		frame.rod(STEEL, Vector3(x, foot - 0.08, 0.25), Vector3(x, foot + 0.2, 0.25), 0.014, 4)
	frame.rod(STEEL, Vector3(-width / 2.0, foot + 0.2, 0.25), Vector3(width * random.randf_range(0.1, 0.5), foot + 0.2, 0.25), 0.018, 4)
	var y := foot + panel / 2.0
	frame.box(FRAME, Vector3(width + 0.14, panel + 0.14, 0.1), Vector3(0, y, -0.05))
	frame.box(STEEL.darkened(0.3), Vector3(width, panel, 0.04), Vector3(0, y, 0.01))
	# The poster, torn away at one corner.
	var w := width / 2.0 - 0.06
	var h := panel / 2.0 - 0.06
	var paper := PackedVector2Array([Vector2(-w, -h), Vector2(-w, h), Vector2(w * 0.62, h), Vector2(w * 0.7, h * 0.6),
		Vector2(w * 0.86, h * 0.45), Vector2(w * 0.8, h * 0.05), Vector2(w, -h * 0.2), Vector2(w, -h)])
	frame.slab(poster.paper, paper, 0.014, Vector3(0, y, 0.04), Vector3.ZERO, 0.004)
	frame.box(poster.paper.lightened(0.3), Vector3(width * 0.86, 0.025, 0.012), Vector3(-width * 0.03, y - panel * 0.04, 0.055))
	for scrap in 3:
		var x := random.randf_range(-w, w * 0.4)
		var long := random.randf_range(0.18, 0.4)
		var rag := PackedVector2Array([Vector2(0, 0), Vector2(random.randf_range(0.12, 0.26), 0), Vector2(random.randf_range(0.02, 0.14), -long)])
		frame.slab(poster.paper.darkened(0.15), rag, 0.012, Vector3(x, foot + 0.08, 0.07), Vector3.ZERO, 0.003)
	# Arms of the lights that once lit it; one bulb holds out.
	var alive := random.randi_range(0, 2)
	for index in 3:
		var x := (index - 1) * width * 0.34
		frame.path(STEEL, PackedVector3Array([Vector3(x, height + 0.05, -0.05), Vector3(x, height + 0.26, 0.08), Vector3(x, height + 0.22, 0.34)]), 0.018, 4)
		frame.box(FRAME, Vector3(0.18, 0.08, 0.12), Vector3(x, height + 0.21, 0.37))
		if index == alive:
			frame.glow(Color(1.0, 0.84, 0.55), Vector3(0.14, 0.02, 0.09), Vector3(x, height + 0.165, 0.37))
	frame.commit(root, root.position.y)
	var light := OmniLight3D.new()
	light.position = Vector3((alive - 1) * width * 0.34, height - 0.05, 0.55)
	light.light_color = Color(1.0, 0.82, 0.55)
	light.light_energy = 1.1
	light.omni_range = width * 0.8
	root.add_child(light)
	_write(root, poster.headline, Vector3(-width * 0.05, y + panel * 0.17, 0.066), width * 0.84, panel * 0.34)
	_write(root, poster.line, Vector3(-width * 0.04, y - panel * 0.23, 0.066), width * 0.84, panel * 0.2)


## Lettering fitted inside `wide` by `tall`.
static func _write(root: Node3D, text: String, at: Vector3, wide: float, tall: float) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 96
	label.outline_size = 0
	label.modulate = PRINT
	var size := ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 96)
	label.pixel_size = minf(wide / size.x, tall / (96.0 * 0.95))
	label.position = at
	root.add_child(label)
