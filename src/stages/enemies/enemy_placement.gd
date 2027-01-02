class_name EnemyPlacement
extends RefCounted
## One enemy of a stage, from gamedata/stages/enemies/.

const KINDS: PackedStringArray = ["worker", "watcher", "turret", "ripper", "blaster", "mortar", "warden", "dynamo", "spinner"]
## A turret stands on a stand at the back of the ground, is fixed to a wall that faces left, or is fixed
## flat against the ceiling.
const MOUNTS: PackedStringArray = ["ground", "wall", "ceiling"]

var kind: String
## X and the ground under it; for a turret on a wall, the face of the wall and its height on it; for
## one on a ceiling, X and the height of the roof there.
var position: Vector2
var mount := "ground"


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.choice("kind", KINDS), ColumnSpec.number("x", -1000.0), ColumnSpec.number("y", -1000.0),
		ColumnSpec.choice("mount", MOUNTS),
	]


static func from_row(row: Dictionary) -> EnemyPlacement:
	var placement := EnemyPlacement.new()
	placement.kind = row["kind"]
	placement.position = Vector2(row["x"], row["y"])
	placement.mount = row["mount"]
	return placement


## `roof_rise` is how much the roof climbs per unit of X there, which tilts a turret fixed to it.
func spawn(parent: Node3D, target: Player, roof_rise := 0.0) -> Enemy:
	var enemy: Enemy
	var at := Vector3(position.x, position.y, 0)
	match kind:
		"worker":
			enemy = Worker.new()
		"watcher":
			enemy = Watcher.new()
			at.y += ConfigService.watcher.hover_height
		"ripper":
			enemy = Ripper.new()
		"blaster":
			enemy = Blaster.new()
		"mortar":
			enemy = Mortar.new()
		"warden":
			enemy = Warden.new()
		"dynamo":
			enemy = Dynamo.new()
		"spinner":
			enemy = Spinner.new()
			at.y += ConfigService.spinner.hover_height
		"turret":
			enemy = Turret.new()
			var width := ConfigService.turret.post_width
			var height := ConfigService.turret.post_height
			if mount == "wall":
				(enemy as Turret).normal = Vector2(-1, 0)
			elif mount == "ceiling":
				(enemy as Turret).normal = Vector2(roof_rise, -1).normalized()
			else:
				TurretSupport.stand(parent, at, width, height)
				at.y += height
	enemy.target = target
	enemy.position = at
	parent.add_child(enemy)
	# Seen at the back with its stand; what shots and Hope touch stays on the play plane.
	if kind == "turret" and mount != "wall":
		enemy.visual.position.z = TurretSupport.SETBACK
	return enemy
