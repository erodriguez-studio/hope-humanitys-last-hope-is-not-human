class_name MortarBomb
extends Node3D
## A shell lobbed in an arc at a marked spot: it whistles down, explodes where it lands or against
## whatever it meets first, and hurts Hope near the blast.

const GRAVITY := 14.0
const WHISTLE_TIME := 0.76
## How long the blast is kept for its smoke and sound.
const REMAINS := 1.6
const BODY := 0.17

var _from: Vector3
var _to: Vector3
var _rise: float
var _age := 0.0
var _burst := false
var _whistled := false
var _shell := Node3D.new()
var _mark := Node3D.new()
var _sound := MortarSound.new()


## Adds a bomb to `parent` leaving `from` to land on `to`, on the play plane.
static func lob(parent: Node, from: Vector3, to: Vector3) -> MortarBomb:
	var bomb := MortarBomb.new()
	bomb._from = from
	bomb._to = to
	var time := ConfigService.mortar.bomb_time
	bomb._rise = (to.y - from.y + GRAVITY * time * time / 2.0) / time
	parent.add_child(bomb)
	return bomb


func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_sound)
	var color: Color = ConfigService.enemy_palette["mortar_core"]
	add_child(_shell)
	Shapes.sphere(_shell, BODY, Vector3.ZERO, Shapes.toon(Color(0.16, 0.15, 0.18)))
	var band := CylinderMesh.new()
	band.top_radius = BODY * 1.05
	band.bottom_radius = band.top_radius
	band.height = 0.07
	Shapes.add(_shell, band, Vector3.ZERO, CelMaterials.glow(color, 2.0))
	Shapes.sphere(_shell, BODY * 1.7, Vector3.ZERO, CelMaterials.beam(color, 0.2))
	_shell.position = _from
	_build_mark()


## A reticle lying where it will land.
func _build_mark() -> void:
	var color: Color = ConfigService.enemy_palette["eye"]
	var material := CelMaterials.glow(color, 1.6)
	var radius := ConfigService.mortar.blast_radius * 0.75
	var b := MeshBuilder.new()
	b.shell(material, radius - 0.06, radius, Vector2(0, TAU), Vector2(-0.03, 0.03), Transform3D.IDENTITY, 24, 1)
	b.shell(material, 0.12, 0.18, Vector2(0, TAU), Vector2(-0.08, 0.08), Transform3D.IDENTITY, 12, 1)
	for index in 4:
		var turn := Basis(Vector3.UP, PI / 2.0 * index)
		b.box(material, Vector3(0.06, 0.04, 0.3), Transform3D(turn, turn * Vector3(0, 0, radius)), 0.008)
	add_child(_mark)
	b.build(_mark)
	_mark.position = _to + Vector3(0, 0.04, 0)


func _physics_process(delta: float) -> void:
	_age += delta
	var time := ConfigService.mortar.bomb_time
	if _burst:
		if _age > REMAINS:
			queue_free()
		return
	# Closes in and pulses faster as the bomb comes down.
	var share := clampf(_age / time, 0.0, 1.0)
	_mark.scale = Vector3.ONE * (lerpf(1.35, 1.0, share) + sin(_age * (10.0 + share * 30.0)) * 0.06)
	if not _whistled and _age >= time - WHISTLE_TIME:
		_whistled = true
		_sound.play("whistle")
	var before := _shell.position
	var at := _from.lerp(_to, _age / time)
	at.y = _from.y + _rise * _age - GRAVITY * _age * _age / 2.0
	_shell.position = at
	_shell.rotation = Vector3(_age * 7.0, 0, _age * 4.0)
	var hope := get_tree().get_first_node_in_group(Player.GROUP) as Player
	var hit := hope != null and Vector2(at.x - hope.global_position.x, at.y - hope.global_position.y - 0.85).length() < 0.6
	# It clears the mortar's own surroundings before walls count.
	if hit or share >= 1.0 or (share > 0.2 and EnemyShot.blocked(self, before, at)):
		_explode(at if share < 1.0 else _to)


func _explode(at: Vector3) -> void:
	_burst = true
	_age = 0.0
	_shell.visible = false
	_mark.visible = false
	_sound.stop("whistle")
	_sound.play("blast")
	var effect := DeathEffect.new()
	effect.position = at + Vector3(0, 0.15, 0)
	add_child(effect)
	effect.explode(Vector3.ZERO, 0.8, Shapes.toon(Color(0.2, 0.17, 0.18)))
	var values := ConfigService.mortar
	var hope := get_tree().get_first_node_in_group(Player.GROUP) as Player
	if hope == null:
		return
	var away := hope.global_position - at
	if absf(away.x) < values.blast_radius and away.y > -1.9 and away.y < 1.2:
		hope.hurt(values.bomb_damage, at.x)
