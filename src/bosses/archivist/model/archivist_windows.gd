class_name ArchivistWindows
## The hologram windows that hang around it, named `window<n>` under `windows`, which keeps them facing
## the camera. A hologram of it is cast without them.

## Where each floats from the core (across the screen, up, toward the camera), its size and its readout.
const WINDOWS: Array = [
	[Vector3(-1.95, 0.85, 0.2), Vector2(0.95, 0.68), 0],
	[Vector3(1.9, 1.05, -0.3), Vector2(0.82, 0.56), 1],
	[Vector3(-1.75, -0.75, -0.3), Vector2(0.66, 0.68), 2],
	[Vector3(1.95, -0.6, 0.2), Vector2(0.9, 0.62), 0],
]


static func build(boss: ArchivistVisual, core: Node3D) -> void:
	var holder := boss.joint(core, Vector3.ZERO)
	boss.j["windows"] = holder
	for index in WINDOWS.size():
		var row: Array = WINDOWS[index]
		var window := boss.joint(holder, row[0])
		boss.j["window%d" % index] = window
		var material := boss.screen(preload("res://src/bosses/archivist/materials/archivist_window.gdshader"))
		material.set_shader_parameter("size", row[1])
		material.set_shader_parameter("kind", row[2])
		material.set_shader_parameter("text", boss.tone("hologram"))
		material.set_shader_parameter("opacity", boss.v("hologram_opacity"))
		var quad := QuadMesh.new()
		quad.size = row[1]
		Shapes.add(window, quad, Vector3.ZERO, material).add_to_group(ChorusHolograms.LEFT_OUT)
