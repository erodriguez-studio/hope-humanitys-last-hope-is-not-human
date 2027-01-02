class_name RelayModel
## RELAY on its joints: a long thorax with two antennae, a head with one eye over its mouth, a barrel behind
## with a radar and the bay of its brood, and six heavy legs on round pads.

const MeshMold := preload("res://src/shared/rendering/mesh_mold.gd")
## Height of the core with the feet on the floor.
const STAND := 1.0
## Where the middle legs meet the body, and how far apart the three of each side are.
const HIP := Vector3(0.42, 0.0, 0.5)
## Yaw that fans out the front and back legs.
const SPLAY := 0.66
## Size of its thorax, head and barrel next to its legs.
const HULL := 1.2

## Its brood shares them.
static var _meshes: Array[Mesh] = []


static func build(boss: RelayVisual) -> void:
	var b: MeshBuilder = MeshMold.new(_meshes)
	var core := boss.joint(boss.body, Vector3(0, STAND, 0))
	boss.j["core"] = core
	var hull := boss.joint(core, Vector3.ZERO)
	hull.scale = Vector3.ONE * HULL
	RelayChassis.build(b, boss, hull)
	RelayHead.build(b, boss, hull)
	RelayAbdomen.build(b, boss, hull)
	for index in 6:
		RelayLeg.build(b, boss, core, index)
