class_name BulwarkShell
extends Node3D
## A mortar shell lobbed onto a marked spot of the floor, where it bursts.

## Time the burst stays before the node is gone.
const AFTERMATH := 1.4
## Height above the floor the burst reaches.
const BLAST_HEIGHT := 1.3

var _from: Vector3
var _to: Vector3
var _target: Player
var _age := 0.0
var _burst := false
var _ball := Node3D.new()
var _mark: MeshInstance3D
var _scrap: Material


## Adds a shell to `parent` leaving `from` to land on `to`.
static func lob(parent: Node, from: Vector3, to: Vector3, target: Player, scrap: Material) -> void:
	var shell := BulwarkShell.new()
	shell._from = from
	shell._to = to
	shell._target = target
	shell._scrap = scrap
	shell.top_level = true
	shell.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	parent.add_child(shell)


func _ready() -> void:
	var color: Color = ConfigService.enemy_palette["bulwark_accent"]
	add_child(_ball)
	Shapes.sphere(_ball, 0.17, Vector3.ZERO, CelMaterials.glow(color, 1.8))
	Shapes.sphere(_ball, 0.26, Vector3.ZERO, CelMaterials.beam(color, 0.2))
	_ball.global_position = _from
	_mark = Shapes.sphere(self, ConfigService.bulwark.shell_radius, Vector3.ZERO, CelMaterials.beam(ConfigService.enemy_palette["eye"], 0.2))
	_mark.global_position = _to
	_mark.scale = Vector3(1.0, 0.08, 0.6)


func _physics_process(delta: float) -> void:
	_age += delta
	var values := ConfigService.bulwark
	if _burst:
		if _age > AFTERMATH:
			queue_free()
		return
	var share := minf(_age / values.shell_flight, 1.0)
	_ball.global_position = _from.lerp(_to, share) + Vector3(0, values.shell_height * 4.0 * share * (1.0 - share), 0)
	# The mark beats faster as the shell comes down.
	_mark.visible = fposmod(share * share * 7.0, 1.0) < 0.7
	if share >= 1.0:
		_explode()


func _explode() -> void:
	var values := ConfigService.bulwark
	_burst = true
	_age = 0.0
	_ball.queue_free()
	_mark.queue_free()
	var effect := DeathEffect.new()
	add_child(effect)
	effect.global_position = _to
	effect.explode(Vector3(0, 0.3, 0), values.shell_radius, _scrap)
	effect.boom()
	var away := _target.global_position - _to
	if absf(away.x) < values.shell_radius + 0.25 and away.y < BLAST_HEIGHT and away.y > -1.5:
		_target.hurt(values.shell_damage, _to.x)
