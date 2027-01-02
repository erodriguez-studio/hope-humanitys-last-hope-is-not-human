class_name CustodianRoot
extends ZoneHazard
## A root CUSTODIAN calls up: cracks of light where it will break out, then the spikes rise and sink.

const WIDTH := 1.1
const HEIGHT := 2.4
## Seconds it takes to shoot out, and to sink again.
const GROW := 0.08
const SINK := 0.15

var _root := Node3D.new()
var _x: float


func _init(x: float, floor_y: float, warning: float, lasting: float, amount: float, boss: CustodianVisual,
		hope: Player) -> void:
	super(Rect2(x - WIDTH / 2.0, floor_y, WIDTH, HEIGHT), warning, lasting, amount, boss.tone("energy"), hope)
	_x = x
	var b := MeshBuilder.new()
	for stalk: Array in [[0.0, HEIGHT, 0.2, 0.0], [-0.34, HEIGHT * 0.7, 0.13, 0.16], [0.36, HEIGHT * 0.6, 0.12, -0.2]]:
		EnemyParts.spike(b, boss.wood, stalk[1], stalk[2], MeshBuilder.place(stalk[0], 0, 0, 0, 0, stalk[3]))
		CustodianFoliage.leaf(b, boss.leaf, Vector3(stalk[0] + 0.12, stalk[1] * 0.55, 0.08), PI / 2.0 - 1.3, 0.22)
	b.ball(boss.shine("energy", 1.6), 0.07, MeshBuilder.place(0, HEIGHT, 0))
	b.build(_root)


func _ready() -> void:
	super()
	# The root itself shows what burns.
	_fill.mesh = null
	add_child(_root)
	_root.global_position = Vector3(_x, area.position.y, 0)
	_root.visible = false


func _physics_process(delta: float) -> void:
	super(delta)
	var out := _age - warn
	_root.visible = out >= 0.0
	_root.scale.y = maxf(minf(out / GROW, 1.0) * clampf((active - out) / SINK, 0.0, 1.0), 0.01)
