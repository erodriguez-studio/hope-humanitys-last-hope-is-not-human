class_name ArchivistModel
## ARCHIVIST on its joints: the shell, the memory inside it, the windows around it and two false copies,
## holograms of the sphere.

const HOVER := 2.3
## The joint name prefix of the true sphere and of each false copy.
const SPHERES: Array[String] = ["", "copy0_", "copy1_"]


static func build(boss: ArchivistVisual) -> void:
	var b := MeshBuilder.new()
	# A hard gloss black, worn and veined, with its data as light over it.
	var data := boss.screen(preload("res://src/bosses/archivist/materials/archivist_data.gdshader"))
	data.set_shader_parameter("radius", ArchivistShell.RADIUS)
	boss.shell = boss.paint("armor", "plastic")
	boss.shell.set_shader_parameter("rough", 0.18)
	boss.shell.set_shader_parameter("metal", 0.35)
	Finish.dress(boss.shell, "boss", 0.5)
	# Its data is drawn over the shell, ahead of the outline.
	data.next_pass = boss.shell.next_pass
	boss.shell.next_pass = data
	var core := boss.joint(boss.body, Vector3(0, HOVER, 0))
	boss.j["core"] = core
	ArchivistShell.build(b, boss, core)
	ArchivistMemory.build(b, boss, core)
	ArchivistWindows.build(boss, core)
	_copies(boss, b)
	boss.beam("sweep", core, Vector3(0, 0, ArchivistShell.RADIUS), 3.8, 0.1, boss.tone("energy"))


## Its false copies are the closed sphere made of light, red as the attack that casts them. They never open,
## so they hold no memory to show through.
static func _copies(boss: ArchivistVisual, b: MeshBuilder) -> void:
	var light := CelMaterials.hologram(ConfigService.enemy_palette["eye"])
	for index in 2:
		var prefix := SPHERES[index + 1]
		var copy := boss.joint(boss.body, Vector3(0, HOVER, 0))
		boss.j["copy%d" % index] = copy
		ArchivistShell.build(b, boss, copy, prefix)
		for mesh: MeshInstance3D in copy.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = light
