class_name CoilCurrent
extends Node3D
## Rings of current climbing a Tesla coil from its foot to its orb, over and over. Child of the coil, in
## its own measures. At rest they climb slowly; charged, they race up and burn brighter.

const RINGS := 3
## Where a ring is born and where the orb takes it in.
const FOOT := 0.12
const HEAD := 1.18
## Share of the way up when it starts to close on the orb.
const CLOSING := 0.8
const WIDE := 0.4
## Climbs a second, at rest and charged.
const SLOW := 0.55
const FAST := 2.2
const SIDES := 18

var _climb := 0.0
var _jolt := 0.0
var _rings: Array[Node3D] = []
var _threads: Array[ShaderMaterial] = []
var _halos: Array[ShaderMaterial] = []


func _init(color: Color) -> void:
	_climb = randf()
	var tube := TorusMesh.new()
	tube.inner_radius = WIDE - 0.075
	tube.outer_radius = WIDE + 0.075
	tube.rings = 24
	tube.ring_segments = 8
	for index in RINGS:
		var ring := Node3D.new()
		add_child(ring)
		var thread := CelMaterials.glow(color.lerp(Color.WHITE, 0.2), 2.6)
		var b := MeshBuilder.new()
		_jagged(b, thread, index)
		b.build(ring)
		var halo := CelMaterials.beam(color, 0.12)
		Shapes.add(ring, tube, Vector3.ZERO, halo)
		_rings.append(ring)
		_threads.append(thread)
		_halos.append(halo)
	for node: Node in find_children("*", "GeometryInstance3D", true, false):
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visible = false


## `charge` from 0 to 1; below 0 there is no current.
func update(delta: float, charge: float) -> void:
	visible = charge >= 0.0
	if not visible:
		return
	_climb = fposmod(_climb + lerpf(SLOW, FAST, charge) * delta, 1.0)
	_jolt -= delta
	var jolted := _jolt <= 0.0
	if jolted:
		_jolt = 0.05
	for index in RINGS:
		var share := fposmod(_climb + float(index) / RINGS, 1.0)
		var closing := smoothstep(CLOSING, 1.0, share)
		var lit := smoothstep(0.0, 0.12, share) * (1.0 - 0.5 * closing)
		var ring := _rings[index]
		ring.position.y = lerpf(FOOT, HEAD, share)
		var wide := lerpf(lerpf(0.7, 1.0, smoothstep(0.0, 0.15, share)), 0.25, closing)
		ring.scale = Vector3(wide, 1.0, wide)
		if jolted:
			ring.rotation.y = randf() * TAU
		_threads[index].set_shader_parameter("energy", lit * lerpf(1.35, 3.2, charge))
		_halos[index].set_shader_parameter("energy", lit * lerpf(0.9, 1.8, charge))


## A closed ring that strays from its circle, so it reads as current and not as a hoop.
func _jagged(b: MeshBuilder, material: Material, form: int) -> void:
	var points: Array[Vector3] = []
	for side in SIDES:
		var angle := TAU * side / SIDES
		var off := ArclightBolt.STRAY[(side * 5 + form * 2) % ArclightBolt.STRAY.size()]
		var out := WIDE + off.x * 0.12
		points.append(Vector3(sin(angle) * out, off.y * 0.045, cos(angle) * out))
	for side in SIDES:
		b.rod(material, points[side], points[(side + 1) % SIDES], 0.017, 4)
