class_name HitFlash
extends RefCounted
## The white blink of a blow that did damage, the same on Hope and on every enemy: a flat white laid
## over a model's meshes, and taken off again without losing what was laid over them before.

const TIME := 0.1

var _white := StandardMaterial3D.new()
## What each covered mesh had over it.
var _under := {}


func _init() -> void:
	_white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_white.albedo_color = Color.WHITE
	# Drawn after every solid surface, or the model's own paint can end up on top of it.
	_white.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


func cover(root: Node) -> void:
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mesh.material_overlay != _white:
			_under[mesh] = mesh.material_overlay
			mesh.material_overlay = _white


## Leaves alone a mesh that was given another overlay in the meantime.
func uncover() -> void:
	for mesh: Variant in _under:
		if is_instance_valid(mesh) and mesh.material_overlay == _white:
			mesh.material_overlay = _under[mesh]
	_under.clear()
