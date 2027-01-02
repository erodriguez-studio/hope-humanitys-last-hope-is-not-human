class_name BossVisual
extends EnemyVisual
## A boss's looks, faced toward +Z. `attack` chooses what ATTACK plays. Dying runs its own
## choreography until `blast_at`, then it comes apart. Each boss extends it.

## Yaw when looking sideways along the play plane.
const TURN := 1.2

var attack := 0
## Seconds into ATTACK where the pose waits until this is set back below zero.
var hold_at := -1.0
## Set by a fight: the attacks' effects are then real hazards, and the model's stand-ins stay off.
var fighting := false
## Times the attack under way strikes, `<attack>_interval` apart; it lasts that much longer.
var strikes := 1
var stats: BossStats
## Holds every part.
var body: Node3D
var _wreck: EnemyWreck
## Named joints of the model.
var j: Dictionary[String, Node3D] = {}
## Death cues already set off, one bit each.
var _cues := 0


func _ready() -> void:
	stats = _load_stats()
	definition = stats
	palette = EnemyPalette.new(kind(), "boss")
	body = Node3D.new()
	add_child(body)
	_build()
	_pose(0.0)


func _load_stats() -> BossStats:
	return BossStats.load_for(kind())


## Whether it walks; the model viewer offers Move only if it does.
func moves() -> bool:
	return true


## Whether it holds on to walls and ceilings; one that does has `mount(normal)`, and the model viewer
## shows it on them.
func climbs() -> bool:
	return false


## The unit id, which names its folders and palette rows.
func kind() -> String:
	return ""


## Animation names of its attacks, in the order of `attack`.
func attack_names() -> Array[String]:
	return []


func strike_times() -> PackedFloat32Array:
	var times := PackedFloat32Array()
	for index in strikes:
		times.append(windup() + index * timing("interval"))
	return times


func attack_time() -> float:
	return length()


## The attack under way as its keys name it: "Dash slash" is `dash_slash`.
func slug() -> String:
	return attack_names()[attack].to_lower().replace(" ", "_")


## `<attack>_<what>` if its file has it, or else `what`.
func timing(what: String) -> float:
	var own := "%s_%s" % [slug(), what]
	return stats.values[own] if stats.values.has(own) else stats.values.get(what, 0.0)


## Seconds of warning before the attack under way.
func windup() -> float:
	return timing("windup")


func length() -> float:
	return timing("length") + (strikes - 1) * timing("interval")


## 0 to 1 through the windup of an attack, back to 0 as it recovers.
func wind() -> float:
	return smoothstep(0.0, windup() * 0.9, time) * (1.0 - _back()) if state == State.ATTACK else 0.0


## 0 to 1 as the blow lands, back to 0 as it recovers.
func act() -> float:
	return smoothstep(windup() - 0.1, windup() + 0.1, time) * (1.0 - _back()) if state == State.ATTACK else 0.0


## While the attack itself is out.
func striking() -> bool:
	return state == State.ATTACK and time >= windup() and time < length() - 0.5


## Progress of the death between two of its seconds.
func dying(from: float, to: float) -> float:
	return smoothstep(from, to, time) if state == State.DEATH else 0.0


## Seconds of walking, 0 when it is not.
func stride() -> float:
	return time if state == State.MOVE else 0.0


func _back() -> float:
	return smoothstep(length() - 0.5, length(), time)


func advance(delta: float) -> void:
	if state == State.ATTACK and hold_at >= 0.0:
		var held := clampf(hold_at - time, 0.0, delta)
		# It still turns while its pose is held.
		_turn(delta - held)
		delta = held
	super(delta)


func turn_time() -> float:
	return ConfigService.boss_turn_time


func v(key: String) -> float:
	return stats.values[key]


## A color of its own from the palette, such as `energy`.
func tone(id: String) -> Color:
	return ConfigService.enemy_palette["%s_%s" % [kind(), id]]


## Seconds into DEATH when it blows apart.
func blast_at() -> float:
	return 1.6


## What its health panel frames.
func portrait_point() -> Vector3:
	return global_position + Vector3(0, 2.0, 0)


func portrait_framing() -> float:
	return 0.9


## Height to look at and distance in the model viewer.
func viewer_framing() -> Vector2:
	return Vector2(1.5, 10.0)


func joint(parent: Node3D, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.position = at
	parent.add_child(node)
	return node


## A material in a color of its own from the palette, for parts the shared ones do not cover.
func paint(id: String, material_kind: String = "paint") -> ShaderMaterial:
	return Finish.make(tone(id), "boss", material_kind, EnemyPalette.corruption(kind()))


## A glowing part's material.
func shine(id: String, energy: float = 1.6) -> ShaderMaterial:
	return CelMaterials.glow(tone(id), energy)


## A hidden beam of light `length` long from `at`, along +Z of `parent`; attacks show it.
func beam(name: String, parent: Node3D, at: Vector3, length: float, radius: float, color: Color) -> void:
	var holder := joint(parent, at)
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	var tube := Shapes.add(holder, mesh, Vector3(0, 0, length / 2.0), CelMaterials.beam(color, 0.3))
	tube.rotation.x = PI / 2.0
	holder.visible = false
	j[name] = holder


## True once, the first frame DEATH is at or past `at`.
func once(index: int, at: float) -> bool:
	if state != State.DEATH or time < at or _cues & (1 << index) != 0:
		return false
	_cues |= 1 << index
	return true


## A small blast at a point of its own space.
func pop(at: Vector3, size: float) -> void:
	effect.explode(Vector3(at.x, at.y, at.z), size, palette.armor)


func _build() -> void:
	pass


## How its parts come off in the blast.
func _shatter() -> EnemyWreck:
	return EnemyWreck.new(self, body, true, true)


## Poses every state; in DEATH, its own way of going down until `blast_at`.
func _animate(_delta: float) -> void:
	pass


## The final burst, as it comes apart.
func _blast() -> void:
	effect.explode(Vector3(0, 1.6, 0), 2.2, palette.armor)
	effect.boom()


func _start_death() -> void:
	_cues = 0


func _end_death() -> void:
	if _wreck != null:
		_wreck.restore()
		_wreck = null


func _pose(delta: float) -> void:
	if state != State.DEATH or time < blast_at():
		# A death shown again starts whole.
		if _wreck != null:
			_end_death()
			_cues = 0
		if state != State.DEATH:
			body.transform = Transform3D.IDENTITY
			body.visible = true
		rotation.y = heading * TURN
		_animate(delta)
		return
	if _wreck == null:
		body.visible = true
		_wreck = _shatter()
		_blast()
	_wreck.pose(time - blast_at(), definition.death_time + definition.smoke_time - blast_at())
	palette.set_alert(0.0)
	palette.set_power(0.0)
