class_name StageDressing
extends Node3D
## The surroundings of a stage, laid out zone by zone from its route: what runs along the far edge of
## the ground, what stands beside the route, its lamps, its interiors and the
## signs that tell its story. No collision, and nothing in front of the play plane.

const EDGE_Z := -4.3
const EDGE_LENGTH := 4.0
## Room left clear around signs and the start.
const CLEAR := 2.4

var zones: Array[DressingZone] = []
var map: GroundMap
var landmarks: Array[LandmarkDefinition] = []
## The route's platforms.
var decks: Array[Rect2] = []
## The route's walls across it.
var walls: Array[Rect2] = []
## The thin steps of the route's climbs and drops.
var steps: Array[Rect2] = []
var start_x := -6.0
var end_x := 0.0
## Where the arena's room begins: it furnishes itself from here on.
var arena_from := INF
## The name over the door Hope comes from.
var origin := ""

var _library := PropLibrary.new()
var _random := RandomNumberGenerator.new()
var _keep: Array[Vector2] = []


func build() -> void:
	_random.seed = hash(name)
	_keep = [Vector2(start_x - 4.0, 3.5)]
	for mark in landmarks:
		_keep.append(Vector2(mark.x - CLEAR, mark.x + CLEAR))
	for zone in zones:
		if zone.indoor():
			var signs := PackedFloat32Array(landmarks.map(func(mark: LandmarkDefinition) -> float: return mark.x))
			InteriorShell.build(self, zone, map, _library, _random, signs, decks, walls)
		else:
			_retaining(zone)
			_edge(zone)
			_lamps(zone)
		_near(zone)
	_stand_landmarks()
	_library.clear()


## Retaining walls behind the long climbs and drops out of doors, as wide as their steps and up to the
## highest of them, so none hangs in the open.
func _retaining(zone: DressingZone) -> void:
	var x := zone.from_x
	var from := NAN
	var crest := -INF
	while x < zone.to_x:
		var next := minf(x + 8.0, zone.to_x)
		var here := steps.filter(func(step: Rect2) -> bool: return step.position.x < next and step.end.x > x)
		var steep := not here.is_empty() or map.highest(x, next) - map.lowest(x, next) > InteriorShell.SHAFT
		if steep:
			if is_nan(from):
				from = x
			crest = maxf(crest, map.highest(x, next))
			for step: Rect2 in here:
				crest = maxf(crest, step.position.y)
		if not is_nan(from) and (not steep or next >= zone.to_x):
			var to := next if steep else x
			# Piece by piece, so each takes the footing of its own stretch.
			var at := from
			while at < to - 0.1:
				InteriorShell.retaining(self, zone, map, _random, at, minf(at + 8.0, to), crest)
				at += 8.0
			from = NAN
			crest = -INF
		x = next


func _edge(zone: DressingZone) -> void:
	var kind: String = PropLibrary.layers(zone.theme)["edge"]
	for run in map.runs:
		var from := maxf(run.x, zone.from_x)
		var to := minf(run.y, minf(zone.to_x, arena_from))
		if to - from < EDGE_LENGTH:
			continue
		var x := from
		while x < to - 0.3:
			# The last one is pulled back, so the line reaches the end of the ground.
			var at := minf(x, to - EDGE_LENGTH)
			if not is_nan(map.level(at, at + EDGE_LENGTH)):
				_library.place(self, zone, kind, Vector3(at, run.z, EDGE_Z - absf(x - at) * 0.001), 0, 0.7, run.z)
			x += EDGE_LENGTH


func _near(zone: DressingZone) -> void:
	var layers := PropLibrary.layers(zone.theme)
	var kinds: Array = layers["indoor"] if zone.indoor() else layers["near"]
	var gap := Vector2(2.5, 6.0) if zone.indoor() else Vector2(1.0, 4.2)
	var x := zone.from_x + _random.randf_range(1.0, 3.0)
	var end := minf(zone.to_x, arena_from)
	var last := -1
	while x < end - 1.0:
		var index := _random.randi() % kinds.size()
		if index == last:
			index = (index + 1) % kinds.size()
		var width: float = kinds[index][1]
		var top := map.level(x - 0.2, x + width + 0.2)
		if is_nan(top) or x + width > end or _kept(x, x + width):
			x += 1.0
			continue
		last = index
		var depth := _random.randf_range(-3.4, -2.7)
		_library.place(self, zone, kinds[index][0], Vector3(x + width / 2.0, top, depth), _random.randi(), 1.0, top)
		x += width + _random.randf_range(gap.x, gap.y)


func _kept(from: float, to: float) -> bool:
	return _keep.any(func(span: Vector2) -> bool: return from < span.y and to > span.x)


func _lamps(zone: DressingZone) -> void:
	var kind: String = PropLibrary.layers(zone.theme)["lamp"]
	var x := zone.from_x + 6.0
	while x < minf(zone.to_x, arena_from) - 1.0:
		var top := map.level(x - 0.6, x + 1.4)
		if not is_nan(top) and not _kept(x - 0.4, x + 1.0):
			var depth := -2.1 if kind == "post_lamp" else -2.5
			_library.place(self, zone, kind, Vector3(x, top, depth), 0, 1.0, top)
			var centre := x + (0.66 if kind == "post_lamp" else 0.0)
			LightPool.add(self, Vector2(3.8, (Floor.FRONT - depth - 0.15) * 2.0), Vector3(centre, top, depth), zone.light, 0.11)
		x += _random.randf_range(11.0, 15.0)


func _stand_landmarks() -> void:
	for mark in landmarks:
		var zone := DressingZone.at(zones, mark.x)
		var ground := map.level(mark.x - 2.0, mark.x + 2.0)
		if is_nan(ground):
			push_warning("Landmark %s is not on level ground." % mark.id)
			ground = map.near(mark.x)
		var root := Node3D.new()
		root.position = Vector3(mark.x, ground, -3.7 if zone.indoor() else -2.8)
		add_child(root)
		Landmarks.build(root, mark, zone, _random, ground)
	var ground := map.near(0.0)
	var door := Node3D.new()
	door.position = Vector3(-1.4, ground, -3.8)
	add_child(door)
	ArrivalHatch.build(door, origin, zones[0], _random, ground)
