class_name DamageSigns
extends Node3D
## What a damaged machine shows, Hope included: arcs and then smoke, by the share of health left
## (`damage_smoke.csv`).

## Body height the smoke is authored for; other sizes scale the whole column.
const SMOKE_BODY_HEIGHT := 1.7

var smoke: SmokePlume
var circuit := ShortCircuit.new()
var stage_id := ""
var _body: Vector3


## `body` is the size of what it wraps.
func _init(body: Vector3) -> void:
	_body = body
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	circuit.reach = Vector2(body.x, body.y) * 0.25
	add_child(circuit)


## `share` of health left, 0 to 1. Nothing is left showing at zero.
func report(share: float) -> void:
	var reached := {}
	# Listed from the lightest to the worst.
	for stage in ConfigService.damage_smoke:
		if share > 0.0 and share <= stage["health"]:
			reached = stage
	var id: String = reached.get("id", "")
	if id == stage_id:
		return
	stage_id = id
	if smoke != null:
		# What is already in the air fades on its own.
		smoke.emitting = false
		smoke = null
	if reached.is_empty():
		circuit.configure(0, 0.0)
		return
	circuit.configure(int(reached["arcs"]), reached["arc_interval"])
	smoke = SmokePlume.create(self, int(reached["amount"]), reached["size"], Color.html(reached["color"]))
	smoke.scale = Vector3.ONE * _body.y / SMOKE_BODY_HEIGHT
	# In the plume's own units, so its scale does not shrink the body it wraps.
	smoke.radius = Vector2(_body.x * 0.4, _body.z * 0.45) / smoke.scale.x


## Keeps the smoke on the body's `center` and pushes the arcs toward the lens, so they stay on the
## silhouette even at the edges of the screen.
func follow(center: Vector3) -> void:
	if smoke == null:
		return
	var camera := get_viewport().get_camera_3d()
	var toward := center.direction_to(camera.global_position) if camera else Vector3.BACK
	circuit.global_position = center + toward * (_body.z * 0.5)
	smoke.global_position = center + Vector3.UP * circuit.reach.y * 0.5
