class_name RoutePlan
extends RefCounted
## What a stage's detours make of its blocks: ground carved for passages, walls that bar the way,
## platforms and rewards. Geometry only, so it can be checked without building anything.

## Ground left over a passage. Under Floor.LEDGE, so it is drawn as thin as it is.
const DECK := 0.95
const PLATFORM := 0.28
## Width of the openings down into a passage and back out of it.
const HOLE := 3.2
## Wall of an `under`: not to be jumped from anywhere.
const SEAL_HEIGHT := 8.0
## Length of each ramp of a `rise`.
const RAMP := 7.0
## Stairs before the wall of an `over`.
const STAIRS := 6.4

## The stage's blocks, carved. Same keys as the rows of gamedata/stages/blocks/.
var blocks: Array[Dictionary] = []
## One-way platforms: left, top, width, thickness.
var platforms: Array[Rect2] = []
## The detour each platform belongs to, by platform.
var platform_routes: Array[RouteDefinition] = []
## Walls across the route: {rect: left, top, width, height; sealed}.
var walls: Array[Dictionary] = []
## {from, to, ground, floor, sealed}
var passages: Array[Dictionary] = []
## {from, to, base, height}
var mounds: Array[Dictionary] = []
## {at: Vector3, kind: String}
var rewards: Array[Dictionary] = []


static func make(rows: Array[Dictionary], routes: Array[RouteDefinition]) -> RoutePlan:
	var plan := RoutePlan.new()
	for row in rows:
		plan.blocks.append(row.duplicate())
	for route in routes:
		var ground := plan.ground_at(route.x + 0.5)
		if is_nan(ground):
			push_error("Route %s: no flat ground at X %s." % [route.id, route.x])
			continue
		match route.kind:
			"high": plan._high(route, ground)
			"over": plan._over(route, ground)
			"low", "under": plan._passage(route, ground)
			"rise": plan.mounds.append({"from": route.x, "to": route.x + route.width, "base": ground, "height": route.height})
	return plan


## The top of the level ground at `x`, or NAN over a pit or a ramp. Ledges do not count.
func ground_at(x: float) -> float:
	var result := NAN
	for row in blocks:
		var id: String = row["id"]
		if row["kind"] == "block" and not id.begins_with("ledge") and x >= row["x"] and x < row["x"] + row["width"]:
			if is_nan(result) or row["y"] > result:
				result = row["y"]
	return result


func _platform(route: RouteDefinition, left: float, top: float, width: float) -> void:
	platforms.append(Rect2(left, top, width, PLATFORM))
	platform_routes.append(route)


## A step up and a long walk above the route, broken by jumps.
func _high(route: RouteDefinition, ground: float) -> void:
	var top := ground + route.height
	_platform(route, route.x, ground + route.height / 2.0, 2.4)
	var from := route.x + 3.2
	var length := route.x + route.width - from
	var pieces := maxi(1, int((length + 2.4) / 11.0))
	var each := (length - 2.4 * (pieces - 1)) / pieces
	for index in pieces:
		_platform(route, from + index * (each + 2.4), top, each)
	_reward(route, Vector3(route.x + route.width - each / 2.0, top, 0))


## Stairs up to the top of a wall across the route, and a drop past it.
func _over(route: RouteDefinition, ground: float) -> void:
	_platform(route, route.x, ground + route.height * 0.37, 2.4)
	_platform(route, route.x + 3.0, ground + route.height * 0.73, 2.6)
	var wall := Rect2(route.x + STAIRS, ground + route.height, route.width - STAIRS, route.height)
	walls.append({"rect": wall, "sealed": false})
	_reward(route, Vector3(wall.position.x + wall.size.x / 2.0, wall.position.y, 0))


## A way under the route: an opening down, a gallery and stairs back up through a second opening.
func _passage(route: RouteDefinition, ground: float) -> void:
	var from := route.x
	var to := route.x + route.width
	var floor_y := ground - route.height
	var sealed := route.kind == "under"
	_carve(from, to, ground, route.height + 1.5)
	_block("deck_" + route.id, from + HOLE, ground, route.width - HOLE * 2.0, DECK)
	_block("gallery_" + route.id, from, floor_y, route.width, 5.0)
	_platform(route, to - HOLE, floor_y + route.height / 3.0, 1.7)
	_platform(route, to - 1.6, floor_y + route.height * 2.0 / 3.0, 1.6)
	if sealed:
		# It covers the deck from one opening to the other, so no part of it is a dead end.
		walls.append({"rect": Rect2(from + HOLE, ground + SEAL_HEIGHT, route.width - HOLE * 2.0, SEAL_HEIGHT), "sealed": true})
	passages.append({"from": from, "to": to, "ground": ground, "floor": floor_y, "sealed": sealed})
	_reward(route, Vector3(from + route.width * 0.45, floor_y, 0))


## Takes the ground between two X out of the blocks at `ground`; what stays beside it reaches at
## least `deep`, to close the ends of the passage.
func _carve(from: float, to: float, ground: float, deep: float) -> void:
	var result: Array[Dictionary] = []
	for row in blocks:
		var left: float = row["x"]
		var right: float = left + row["width"]
		var id: String = row["id"]
		if row["kind"] != "block" or id.begins_with("ledge") or not is_equal_approx(row["y"], ground) or right <= from - 0.01 or left >= to + 0.01:
			result.append(row)
			continue
		var height := maxf(row["height"], deep)
		if from - left > 0.01:
			var before := row.duplicate()
			before["width"] = from - left
			before["height"] = height
			result.append(before)
		if right - to > 0.01:
			var after := row.duplicate()
			after["id"] = id + "_after"
			after["x"] = to
			after["width"] = right - to
			after["height"] = height
			result.append(after)
	blocks = result


func _block(id: String, x: float, y: float, width: float, height: float) -> void:
	blocks.append({"id": id, "kind": "block", "x": x, "y": y, "width": width, "height": height})


func _reward(route: RouteDefinition, at: Vector3) -> void:
	if route.reward != "none":
		rewards.append({"at": at, "kind": route.reward})
