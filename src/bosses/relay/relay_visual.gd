class_name RelayVisual
extends BossVisual
## RELAY: a heavy hexapod antenna spider that climbs any wall.

const RelaySound := preload("audio/relay_sound.gd")
const RelayGaze := preload("sweep/relay_gaze.gd")
const RelayChargeDust := preload("charge/relay_charge_dust.gd")
## Seconds the charge runs on the spot in the model viewer, where no fight drives it.
const SHOWN := 1.1
## Seconds it takes to get up after digging in.
const RISE := 0.4

## Normal of the surface it holds on to: up on the floor. Its origin stays on that surface.
var surface := Vector3.UP
## How far up from straight ahead its head points as it attacks, in radians.
var pitch := 0.0
## How fast it is crawling, which sets the pace of its legs.
var pace := 0.0
## How far through a leap it is, 0 to 1; below 0 it is not in one.
var leap := -1.0
## How hard it digs in at the end of a charge, 0 to 1.
var skid := 0.0
var _animator := RelayAnimator.new()
var _sound: EnemySound
var _gaze: RelayGaze
var _heard := State.IDLE
var _footfall := 0
var _dust: RelayChargeDust
## Time passed this frame: the clock of a held attack stands still, and its legs do not.
var _beat := 0.0
var _ran := false


func _ready() -> void:
	super()
	_sound = _create_sound()
	add_child(_sound)


func _create_sound() -> EnemySound:
	return RelaySound.new()


func kind() -> String:
	return "relay"


func attack_names() -> Array[String]:
	return ["Web", "Brood", "Sweep", "Charge"]


func length() -> float:
	return super() + (SHOWN if attack == Relay.Attack.CHARGE and not fighting else 0.0)


## Whether it is running in a charge: a fight holds the attack's clock for as long as it does.
func charging() -> bool:
	if state != State.ATTACK or attack != Relay.Attack.CHARGE:
		return false
	return hold_at >= 0.0 and time >= hold_at - 0.001 if fighting else time >= windup() and time < windup() + SHOWN


## How hard it digs in, 0 to 1: as the charge ends and until it is up again.
func braking() -> float:
	if state != State.ATTACK or attack != Relay.Attack.CHARGE or time < windup():
		return 0.0
	if charging():
		return skid
	var over := windup() + (0.05 if fighting else SHOWN)
	return 1.0 - smoothstep(0.0, RISE, time - over) if time >= over and (not fighting or hold_at < 0.0) else 0.0


func advance(delta: float) -> void:
	_beat = delta
	super(delta)


func climbs() -> bool:
	return true


## Puts its feet on a wall or a ceiling of the play plane, given by the normal of that surface.
func mount(normal: Vector3) -> void:
	surface = normal


## It springs off: `leap` carries the pose from here.
func take_off() -> void:
	leap = 0.0
	_sound.play("leap")


func land() -> void:
	leap = -1.0
	_animator.land()
	_sound.play("land")


## The web it spat breaks.
func splat() -> void:
	_sound.play("web_burst")


func blast_at() -> float:
	return 1.8


func portrait_point() -> Vector3:
	return j["head"].global_position + Vector3(0.28, -0.06, 0) * v("size")


func portrait_framing() -> float:
	return super() * 1.5 * v("size")


func viewer_framing() -> Vector2:
	return Vector2(1.1, 8.4) * v("size")


func _build() -> void:
	scale = Vector3.ONE * v("size")
	pace = v("walk_speed")
	RelayMaterials.apply(self)
	RelayModel.build(self)
	_gaze = RelayGaze.new(tone("sweep"))
	add_child(_gaze)
	_dust = RelayChargeDust.new()
	add_child(_dust)


func _animate(delta: float) -> void:
	_animator.pose(self, _beat)
	_gaze.pose(self, delta)
	_kick_up()
	if _sound != null:
		_listen()


## The dust and the sparks of a charge.
func _kick_up() -> void:
	if state != State.ATTACK or attack != Relay.Attack.CHARGE:
		_dust.settle()
		return
	var dug := braking()
	var scraping := wind() * (0.5 + 0.5 * sin(time * RelayAnimator.PAW)) if time < windup() else dug
	_dust.kick(global_position, facing, v("size"), 1.0 if charging() else dug * 0.6, scraping, dug > 0.1)


## The white of a hit is for its body, not for the light of its eye. Its brood has none.
func _blink() -> void:
	super()
	if _gaze != null and _flash_left > 0.0:
		for light in _gaze.lights():
			light.material_overlay = null


func _strike() -> void:
	if attack == Relay.Attack.WEB:
		_sound.stop("web_charge")
		_sound.play("web_shot")
	elif attack == Relay.Attack.SWEEP:
		_sound.stop("sweep_charge")


func _start_death() -> void:
	super()
	_dust.settle()
	_ran = false
	_hush()
	_sound.play("death")


## Its steps, the warning of each attack and the beam for as long as it is out.
func _listen() -> void:
	if state != _heard:
		_heard = state
		_hush()
		if state == State.ATTACK and attack != Relay.Attack.CHARGE:
			_sound.play(["web_charge", "hatch", "sweep_charge"][attack])
	var lit := time - windup() - v("sweep_warn")
	var burning := state == State.ATTACK and attack == Relay.Attack.SWEEP and lit >= 0.0 and lit < v("sweep_time")
	_sound.hold("sweep_loop", 1.0 if burning else 0.0)
	# It springs off into a charge and comes down hard out of it.
	if charging() != _ran:
		_ran = charging()
		_sound.play("leap" if _ran else "land")
	# A clank each time three of its feet come down.
	var footfall := floori(_animator.walked() * 2.0)
	if footfall != _footfall:
		_footfall = footfall
		_sound.play("step")


func _hush() -> void:
	for id: String in ["web_charge", "hatch", "sweep_charge", "sweep_loop"]:
		_sound.stop(id)
