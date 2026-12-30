class_name TurretBullet
extends Node3D
## One round of a burst: a tracer that stretches out of the muzzle.

const LIFETIME := 1.2
const TRAIL := 0.8

var direction: Vector3
var _age := 0.0
## The first frame shows the round where it starts, before it travels.
var _fresh := true
var _origin: Vector3
var _head := Node3D.new()
var _trail: MeshInstance3D


func _ready() -> void:
	top_level = true
	# Rounds keep their own size, whatever the scale of the turret that fires them.
	global_transform = Transform3D.IDENTITY
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var color: Color = ConfigService.enemy_palette["turret_shot"]
	var radius := ConfigService.turret.shot_radius
	add_child(_head)
	var glow := SphereMesh.new()
	glow.radius = radius
	glow.height = radius * 2.0
	Shapes.add(_head, glow, Vector3.ZERO, CelMaterials.beam(color, 0.2))
	# One unit long, stretched as it leaves. Its faded end (+Y) points back.
	var tube := CylinderMesh.new()
	tube.top_radius = radius * 0.7
	tube.bottom_radius = tube.top_radius
	tube.height = 1.0
	tube.cap_top = false
	tube.cap_bottom = false
	_trail = Shapes.add(self, tube, Vector3.ZERO, CelMaterials.beam(color, 0.2, 1.0))


## Call after adding it, with the tip of the barrel.
func launch(from: Vector3) -> void:
	_origin = from
	_place()


func _process(delta: float) -> void:
	if _fresh:
		_fresh = false
		return
	var from := global_position
	_age += delta
	_place()
	if _age > LIFETIME or TurretHit.check(self, from) or not ScreenView.shows(self, global_position):
		queue_free()


func _place() -> void:
	var travel := ConfigService.turret.shot_speed * _age
	var length := clampf(travel, 0.01, TRAIL)
	global_position = _origin + direction * travel
	var back := -direction
	var side := back.cross(Vector3.BACK).normalized()
	_trail.basis = Basis(side, back * length, side.cross(back))
	_trail.position = back * length * 0.5
