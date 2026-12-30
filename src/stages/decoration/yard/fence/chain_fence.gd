class_name ChainFence
## A chain link boundary fence with barbed wire, torn open in one bay.

const POST := Color(0.13, 0.16, 0.27)
const WIRE := Color(0.14, 0.18, 0.3)
const BAY := 2.2
const MESH := 0.24


static func build(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	var fence := Sculpt.new(0.0)
	var bays := maxi(1, roundi(width / BAY))
	var bay := width / bays
	var torn := random.randi_range(0, bays - 1)
	for index in bays + 1:
		var x := -width / 2.0 + index * bay
		var lean := random.randf_range(-0.03, 0.03)
		fence.rod(POST, Vector3(x, 0, 0), Vector3(x + lean, height + 0.12, 0), 0.042, 7)
		fence.rod(POST, Vector3(x + lean, height + 0.1, 0), Vector3(x + lean + 0.02, height + 0.34, 0.16), 0.022)
		fence.box(POST.darkened(0.3), Vector3(0.22, 0.08, 0.22), Vector3(x, 0.04, 0))
	for index in bays:
		var left := -width / 2.0 + index * bay
		var sag := 0.2 if index == torn else 0.0
		fence.rod(POST, Vector3(left, height, 0), Vector3(left + bay, height - sag, 0), 0.026)
		for strand in 2:
			fence.rod(WIRE, Vector3(left, height + 0.2 + strand * 0.12, 0.08 + strand * 0.07), Vector3(left + bay, height + 0.2 + strand * 0.12 - sag, 0.08 + strand * 0.07), 0.008, 3)
		for slope: float in [-1.0, 1.0]:
			var x := -height if slope > 0.0 else 0.0
			while x < (bay if slope > 0.0 else bay + height):
				# The strand runs from the foot at `x` up and across; keep what falls inside the bay.
				var low := 0.0
				var high := height
				if slope > 0.0:
					low = maxf(low, -x)
					high = minf(high, bay - x)
				else:
					low = maxf(low, x - bay)
					high = minf(high, x)
				x += MESH
				if high - low < 0.05:
					continue
				var from := Vector3(left + x - MESH + slope * low, low, 0)
				var to := Vector3(left + x - MESH + slope * high, high, 0)
				# The torn bay keeps only the strands near its frame.
				if index == torn and absf((from.x + to.x) / 2.0 - left - bay * 0.55) < bay * 0.32 and (from.y + to.y) / 2.0 < height * 0.75:
					continue
				fence.rod(WIRE, from, to, 0.0065, 3)
	var x := -width / 2.0 + (torn + 0.3) * bay
	fence.path(WIRE, PackedVector3Array([Vector3(x, height * 0.7, 0), Vector3(x + 0.3, height * 0.45, 0.2), Vector3(x + 0.22, 0.05, 0.42)]), 0.009, 3)
	fence.commit(root, root.position.y)
