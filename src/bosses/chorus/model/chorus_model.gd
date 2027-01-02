class_name ChorusModel
## CHORUS on its joints: the head set into the deck with a gem on its brow, the cables behind it, the
## grille at its back, the power source that feeds it and the lamps that light it. Every piece is a mesh
## of its own, so the blast can tear them apart.

## Where the head's joint sits; the chin ends up level with the deck.
const HEAD := Vector3(0, 0.34, 0.0)
## Middle of the face, where the blast starts from.
const CENTRE := HEAD + Vector3(0, 1.75, 0)
const SOURCE := Vector3(-4.5, 0, -0.1)
## Depth of the grille behind the head.
const GRILLE := -2.45


static func build(boss: ChorusVisual) -> void:
	var b := MeshBuilder.new()
	ChorusSocket.build(b, boss)
	ChorusGrille.build(b, boss)
	ChorusPower.build(b, boss)
	ChorusHead.build(b, boss)
	ChorusRuin.build(b, boss)
	ChorusGem.build(b, boss)
	ChorusHarness.build(b, boss)
	ChorusLamps.build(boss)
	_blast_light(boss)


## The flash and shockwave of its end, outside the body so they are not blown away with it.
static func _blast_light(boss: ChorusVisual) -> void:
	var color := boss.tone("energy").lerp(Color.WHITE, 0.35)
	var flash := boss.joint(boss, CENTRE)
	var light := CelMaterials.beam(color, 0.45)
	Shapes.sphere(flash, 1.0, Vector3.ZERO, light)
	var shock := boss.joint(boss, Vector3(0, 0.4, 0))
	var ring := CelMaterials.beam(color, 0.2)
	var mesh := TorusMesh.new()
	mesh.inner_radius = 0.86
	mesh.outer_radius = 1.0
	Shapes.add(shock, mesh, Vector3.ZERO, ring)
	flash.visible = false
	shock.visible = false
	boss.j["flash"] = flash
	boss.j["shock"] = shock
	boss.blast_materials = [light, ring]
