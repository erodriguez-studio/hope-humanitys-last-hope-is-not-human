class_name MagnetField
extends Node3D
## The Life chip's magnet: an item Hope can use, close enough, is drawn to her.

var _rings: Array[MeshInstance3D] = []
## Where the item stood before it was pulled.
var _home: Vector3
var _pulled := false
var _time: float


func _ready() -> void:
	position.y = ConfigService.item.hover_height
	for index in 2:
		_rings.append(ChipMaterials.ring(self, ChipLoadout.color("life"), 0.5, 0.025))
	visible = false


## Moves the parent item toward Hope, or back where it was once it is out of reach.
func pull(hope: Player, wanted: bool, delta: float) -> void:
	var item := get_parent() as Node3D
	var values: Dictionary = ConfigService.chip_values["life"]
	var chest := hope.global_position + Vector3(0, 0.85, 0)
	var heart := global_position
	var step: float = values["magnet_speed"] * delta
	visible = (ChipLoadout.has("life") and wanted and heart.distance_to(chest) <= values["magnet_radius"]
			and not EnemyShot.blocked(self, heart, chest))
	if not visible:
		if _pulled:
			item.position = item.position.move_toward(_home, step)
			_pulled = item.position != _home
		return
	if not _pulled:
		_home = item.position
		_pulled = true
	item.global_position += heart.direction_to(chest) * minf(step, heart.distance_to(chest))
	_time += delta
	for index in _rings.size():
		var wave := 1.0 - fposmod(_time * 2.5 + index * 0.5, 1.0)
		_rings[index].scale = Vector3.ONE * lerpf(0.4, 1.3, wave)
		(_rings[index].material_override as StandardMaterial3D).albedo_color.a = (1.0 - wave) * 0.8
