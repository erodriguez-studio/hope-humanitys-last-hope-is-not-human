class_name SpinnerVisual
extends EnemyVisual
## The spinner: a small drone over a flat wheel of blades. The origin is where it hovers; the eye faces +Z.

## From its origin down to the floor when it lies fallen.
const CLEARANCE := 0.28

var body: Node3D
var parts: SpinnerModel.Parts
var effects: SpinnerEffects
## Seconds the dash of the current attack lasts.
var dash_time := 0.0
## How far it falls when destroyed.
var drop := 0.0
## How fast the blades run, 0 at rest and 1 flat out.
var charge := 0.0
var _trail: CPUParticles3D
## The floor its pieces land on, and the pieces, once it has broken apart.
var _floor: Node3D
var _wreck: EnemyWreck
var _sound: EnemySound
var _heard := State.IDLE


func _ready() -> void:
	definition = ConfigService.spinner
	palette = EnemyPalette.new("spinner")
	# Until behavior aims it, as the model viewer shows it.
	dash_time = ConfigService.spinner.dash_range / ConfigService.spinner.dash_speed
	drop = ConfigService.spinner.hover_height - CLEARANCE
	body = Node3D.new()
	add_child(body)
	parts = SpinnerModel.build(body, palette)
	effects = SpinnerEffects.new(self, body, parts)
	_sound = SpinnerSound.create()
	add_child(_sound)
	_pose(0.0)


func strike_times() -> PackedFloat32Array:
	return PackedFloat32Array([ConfigService.spinner.attack_windup])


func attack_time() -> float:
	var values := ConfigService.spinner
	return values.attack_windup + dash_time + values.attack_recover


func _strike() -> void:
	_sound.stop("windup")
	_sound.play("dash")


func _start_death() -> void:
	_trail = effect.trail()
	_sound.stop("hum")
	_sound.stop("windup")


func _end_death() -> void:
	if _wreck == null:
		return
	_wreck.restore()
	_wreck = null
	_floor.free()


func _pose(delta: float) -> void:
	SpinnerAnimator.pose(self, delta)
	_listen()
	if effect == null:
		return
	if _wreck != null:
		_wreck.pose(time - definition.death_time, definition.smoke_time)
		palette.set_alert(0.0)
		palette.set_power(0.0)
		return
	# Smokes on the way down, then breaks apart.
	_trail.global_position = body.global_position
	if collapse() >= 1.0:
		_break_apart()


## The white of a hit is for its body, not for the light around it.
func _blink() -> void:
	super()
	for light in effects.lights():
		light.material_overlay = null


## It blows up and its blades and plates scatter over the floor.
func _break_apart() -> void:
	_trail.emitting = false
	effect.explode(body.position, 0.9, palette.armor)
	effect.boom()
	_floor = Node3D.new()
	_floor.position.y = -drop - CLEARANCE
	add_child(_floor)
	_wreck = EnemyWreck.new(_floor, body, true, true)


## The rotor while it flies, wound up with the blades to attack, and the screech as it starts to.
func _listen() -> void:
	if state != _heard:
		if state == State.ATTACK:
			_sound.play("windup")
		elif _heard == State.ATTACK:
			_sound.stop("windup")
		_heard = state
	if state != State.DEATH and is_inside_tree():
		var values := ConfigService.spinner
		_sound.follow("hum", global_position.x)
		_sound.rev("hum", lerpf(1.0, values.rev_pitch, charge), values.rev_db * charge)
