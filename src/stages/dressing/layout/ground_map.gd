class_name GroundMap
extends RefCounted
## Where the ground is along a stage, from its route plan, to stand scenery on it.

## Level runs of ground: from, to, top.
var runs: Array[Vector3] = []
## Everything that can be walked on: from, to, top.
var _walk: Array[Vector3] = []
## Where nothing is stood on the ground: from, to.
var _taken: Array[Vector2] = []


static func make(plan: RoutePlan) -> GroundMap:
	var map := GroundMap.new()
	var level: Array[Vector3] = []
	for row in plan.blocks:
		var from: float = row["x"]
		var to: float = from + row["width"]
		if row["kind"] == "ramp":
			map._walk.append(Vector3(from, to, maxf(row["y"], row["y"] + row["height"])))
			map._walk.append(Vector3(from, to, minf(row["y"], row["y"] + row["height"])))
			continue
		map._walk.append(Vector3(from, to, row["y"]))
		# The floor of a gallery is walked on, but nothing of the surface is stood on it.
		var id: String = row["id"]
		if not id.begins_with("ledge") and not id.begins_with("gallery"):
			level.append(Vector3(from, to, row["y"]))
	level.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.z < b.z if not is_equal_approx(a.z, b.z) else a.x < b.x)
	for piece in level:
		var last := map.runs.size() - 1
		if last >= 0 and is_equal_approx(map.runs[last].z, piece.z) and piece.x <= map.runs[last].y + 0.01:
			map.runs[last].y = maxf(map.runs[last].y, piece.y)
		else:
			map.runs.append(piece)
	for rect in plan.platforms:
		map._walk.append(Vector3(rect.position.x, rect.end.x, rect.position.y))
	for wall in plan.walls:
		var rect: Rect2 = wall["rect"]
		if not wall["sealed"]:
			map._walk.append(Vector3(rect.position.x, rect.end.x, rect.position.y))
		map._taken.append(Vector2(rect.position.x, rect.end.x))
	for mound in plan.mounds:
		map._walk.append(Vector3(mound["from"], mound["to"], mound["base"] + mound["height"]))
		map._taken.append(Vector2(mound["from"], mound["to"]))
	return map


## The height of level, unbroken ground from `from` to `to`, or NAN.
func level(from: float, to: float) -> float:
	for span in _taken:
		if from < span.y and to > span.x:
			return NAN
	var result := NAN
	# The highest run that holds it: a passage floor lies under the deck.
	for run in runs:
		if from >= run.x - 0.01 and to <= run.y + 0.01 and (is_nan(result) or run.z > result):
			result = run.z
	return result


## The top of the ground at `x`, or of the closest there is.
func near(x: float) -> float:
	var result := 0.0
	var best := INF
	for run in runs:
		var away := maxf(maxf(run.x - x, x - run.y), 0.0)
		if away < best - 0.01 or (away <= best + 0.01 and run.z > result):
			best = away
			result = run.z
	return result


## The highest and the lowest walking surface between two X.
func highest(from: float, to: float) -> float:
	var result := -INF
	for span in _walk:
		if span.x < to and span.y > from:
			result = maxf(result, span.z)
	return result if result > -INF else near((from + to) / 2.0)


func lowest(from: float, to: float) -> float:
	var result := INF
	for span in _walk:
		if span.x < to and span.y > from:
			result = minf(result, span.z)
	return result if result < INF else near((from + to) / 2.0)
