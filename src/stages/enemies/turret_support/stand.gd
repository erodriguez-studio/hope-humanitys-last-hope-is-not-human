extends Node3D
## Folded steel field stand. Model coordinates span a unit cube with its origin
## on the floor. The placement scales it to the post dimensions.

static var _mesh: ArrayMesh


func _ready() -> void:
	if _mesh == null:
		var finish := CsvTableLoader.load_values("res://gamedata/stages/enemies/turret_support/finish.csv", [
			ColumnSpec.text("frame"), ColumnSpec.text("armor"), ColumnSpec.text("steel"),
			ColumnSpec.text("rubber"), ColumnSpec.text("warning"),
			ColumnSpec.number("wear"), ColumnSpec.number("metallic")
		], ConfigService.errors)
		if finish.is_empty():
			return
		var model := preload("res://src/stages/enemies/turret_support/frame.gd").new(finish)
		_mesh = model.build(self).mesh
	else:
		var instance := MeshInstance3D.new()
		instance.mesh = _mesh
		add_child(instance)
