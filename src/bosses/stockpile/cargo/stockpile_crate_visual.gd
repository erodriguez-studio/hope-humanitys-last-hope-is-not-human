class_name StockpileCrateVisual
extends EnemyVisual
## A thrown container lying in the arena; it bursts when destroyed.

var scrap: EnemyPalette
var durability := 4.0
var _body: Node3D


func _ready() -> void:
	definition = EnemyDefinition.new()
	definition.health = durability
	definition.hurt_time = 0.1
	definition.death_time = 0.3
	definition.smoke_time = 1.2
	definition.detection_range = 0.0
	_body = StockpileCrateModel.build(scrap)
	add_child(_body)


func _start_death() -> void:
	_body.visible = false
	effect.explode(Vector3(0, 0.45, 0), 0.9, scrap.trim)
	effect.boom()


func _end_death() -> void:
	_body.visible = true
