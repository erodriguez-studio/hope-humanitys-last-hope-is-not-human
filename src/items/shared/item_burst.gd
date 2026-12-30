class_name ItemBurst
extends Node3D
## The energy set free when an item is picked up: a star glint, streaks shot outwards, tumbling metal
## shards that fall and healing crosses that float up. `show_at` poses it from 0 (start) to 1 (gone).

const STREAKS := 22
const SHARDS := 12
const CROSSES := 6

var _size: float
var _glint := Node3D.new()
var _streaks: Array[MeshInstance3D] = []
var _shards: Array[MeshInstance3D] = []
var _crosses: Array[Node3D] = []


func _init(color: Color, size: float) -> void:
	_size = size
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	# Soft light: hot white in the middle, fading into the color.
	var soft := CelMaterials.beam(color, 0.3)
	var pale := CelMaterials.beam(color.lightened(0.4), 0.55)
	add_child(_glint)
	for turn: float in [0.0, PI / 2.0]:
		var ray := Shapes.add(_glint, ball, Vector3.ZERO, pale)
		ray.scale = Vector3(0.09, 1.3, 0.09) * size
		ray.basis = Basis(Vector3.BACK, turn) * Basis.from_scale(ray.scale)
	Shapes.add(_glint, ball, Vector3.ZERO, soft).scale = Vector3.ONE * size * 0.6
	# Streaks in three neighbouring hues, so the burst is not one flat color.
	var tints: Array[ShaderMaterial] = [soft, pale, CelMaterials.beam(ItemMaterials.shift(color, 0.09, 1.3, 1.0), 0.3)]
	for index in STREAKS:
		_streaks.append(Shapes.add(self, ball, Vector3.ZERO, tints[index % 3]))
	var metal := ItemMaterials.metal(color.darkened(0.3), color, CelMaterials.outline(ConfigService.palette["ink"]))
	for index in SHARDS:
		var b := MeshBuilder.new()
		var piece := size * (0.05 + 0.05 * _random(index, 1))
		b.plate(metal, MeshBuilder.outline([-piece, -piece * 0.4, piece * 0.2, piece, piece, -piece * 0.6]), piece * 0.4, Transform3D.IDENTITY, piece * 0.15)
		_shards.append(b.build(self))
	var light := CelMaterials.glow(color.lightened(0.55), 1.5)
	for index in CROSSES:
		var cross := Node3D.new()
		add_child(cross)
		var arm := size * (0.11 + 0.07 * _random(index, 2))
		Shapes.box(cross, Vector3(arm, arm * 0.32, arm * 0.1), Vector3.ZERO, light)
		Shapes.box(cross, Vector3(arm * 0.32, arm, arm * 0.1), Vector3.ZERO, light)
		_crosses.append(cross)
	visible = false


func show_at(amount: float) -> void:
	visible = amount > 0.0 and amount < 1.0
	if not visible:
		return
	var glint := clampf(amount / 0.3, 0.0, 1.0)
	_glint.visible = glint < 1.0
	_glint.scale = Vector3.ONE * maxf(sin(glint * PI), 0.01)
	_glint.rotation.z = glint * 0.8
	for index in STREAKS:
		# Each leaves at its own moment, stretched along its path and thinning as it slows.
		var t := clampf((amount - 0.15 * _random(index, 3)) / (0.45 + 0.3 * _random(index, 4)), 0.0, 1.0)
		var angle := TAU * (index + 0.7 * _random(index, 5)) / STREAKS
		var direction := Vector3(cos(angle), sin(angle), (_random(index, 6) - 0.5) * 0.8).normalized()
		var reach := _size * (0.8 + 0.9 * _random(index, 7))
		var streak := _streaks[index]
		streak.visible = t > 0.0 and t < 1.0
		var length := _size * (0.04 + 0.3 * (1.0 - t))
		var width := _size * 0.045 * (1.0 - t * 0.7)
		var side := direction.cross(Vector3.BACK).normalized()
		streak.basis = Basis(side * width, direction * length, side.cross(direction) * width)
		streak.position = direction * reach * (1.0 - pow(1.0 - t, 3.0))
	for index in SHARDS:
		var angle := TAU * (index + _random(index, 8)) / SHARDS
		var speed := _size * (0.8 + 1.2 * _random(index, 9))
		var shard := _shards[index]
		shard.position = Vector3(cos(angle) * speed * amount, (sin(angle) + 0.8) * speed * amount - _size * 3.0 * amount * amount,
			(_random(index, 10) - 0.5) * _size * amount * 2.0)
		shard.rotation = Vector3(angle, amount * 9.0 * _random(index, 11), amount * 12.0)
		shard.scale = Vector3.ONE * clampf((1.0 - amount) * 2.5, 0.01, 1.0)
	for index in CROSSES:
		var t := clampf((amount - 0.15 - 0.07 * index) / 0.45, 0.0, 1.0)
		var cross := _crosses[index]
		cross.visible = t > 0.0 and t < 1.0
		cross.position = Vector3((_random(index, 12) - 0.5) * _size * 1.5, _size * (-0.3 + 1.3 * t + 0.4 * _random(index, 13)), _size * 0.3)
		cross.scale = Vector3.ONE * maxf(sin(t * PI), 0.01)


## A fixed 0 to 1 value per piece, so the effect looks the same every time.
func _random(index: int, channel: int) -> float:
	return fposmod(sin(index * 12.9898 + channel * 78.233) * 43758.5453, 1.0)
