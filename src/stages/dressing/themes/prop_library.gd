class_name PropLibrary
extends RefCounted
## Builds each piece once per zone and variant, then hands out copies that share its meshes.

const VARIANTS := 3
const THEMES := {
	"comms": preload("res://src/stages/decoration/comms/comms_props.gd"),
	"power": preload("res://src/stages/decoration/power/power_props.gd"),
	"depot": preload("res://src/stages/decoration/depot/depot_props.gd"),
	"transit": preload("res://src/stages/decoration/transit/transit_props.gd"),
	"factory": preload("res://src/stages/decoration/factory/factory_props.gd"),
	"military": preload("res://src/stages/decoration/military/military_props.gd"),
	"datacenter": preload("res://src/stages/decoration/datacenter/datacenter_props.gd"),
	"lab": preload("res://src/stages/decoration/lab/lab_props.gd"),
	"perimeter": preload("res://src/stages/decoration/perimeter/perimeter_props.gd"),
	"network": preload("res://src/stages/decoration/network/network_props.gd"),
	"core": preload("res://src/stages/decoration/core/core_props.gd"),
}

var _templates := {}


## What a theme offers, by layer.
static func layers(theme: String) -> Dictionary:
	return THEMES[theme].layers()


## `ground` darkens the foot of the piece; leave it out for what hangs or stands far off.
func place(parent: Node3D, zone: DressingZone, kind: String, at: Vector3, variant: int, ink: float = 1.0, ground: float = -1000.0) -> Node3D:
	var key := "%s/%s/%d" % [zone.id, kind, variant % VARIANTS]
	if not _templates.has(key):
		var root := Node3D.new()
		var random := RandomNumberGenerator.new()
		random.seed = hash(key)
		var kit := DressKit.new(root, random, zone, ink)
		THEMES[zone.theme].build(kind, kit)
		kit.commit()
		_templates[key] = root
	var copy := (_templates[key] as Node3D).duplicate() as Node3D
	copy.position = at
	parent.add_child(copy)
	for mesh: MeshInstance3D in copy.find_children("*", "MeshInstance3D", true, false):
		mesh.set_instance_shader_parameter("ground_y", ground)
	return copy


## Frees the originals once everything is placed.
func clear() -> void:
	for template: Node in _templates.values():
		template.free()
	_templates.clear()
