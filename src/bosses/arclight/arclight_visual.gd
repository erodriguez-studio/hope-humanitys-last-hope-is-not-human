class_name ArclightVisual
extends BossVisual
## ARCLIGHT: a slim blue and grey maintenance mecha with a lit core in its chest, two Tesla coils on its
## back and three fingered hands that arc between their tips.

const ArclightSound := preload("audio/arclight_sound.gd")
## The size of a ball about to be let go, and how far over its coils the one between them floats.
const BALL := 1.25
const CROWN := 0.34
## Half the floor it lights in the model viewer, where no fight does.
const SHOWN := 2.2

var ceramic: ShaderMaterial
## How far through a leap it is, 0 to 1; below 0 it is not in one.
var leap := -1.0
## How far through its waking it is, 0 (unplugged, on its knees) to 1; below 0 it is awake.
var waking := -1.0
## The side it falls to as it dies, -1 or 1.
var topple := 1.0
## Whether balls it let go are still out.
var balls_out := false
## The current climbing each of its coils.
var currents: Array[CoilCurrent] = []
var _animator := ArclightAnimator.new()
var _crackle: ArclightCrackle
var _burnout: ArclightBurnout
var _balls: Array[DynamoOrb] = []
var _sound: ArclightSound
## Its lights and how bright each is.
var _lights: Dictionary[ShaderMaterial, float] = {}
var _heard := State.IDLE
## The sounds of the attack under way still to come, as [second, sound].
var _cues_left: Array = []
var _footfall := 0
## Time passed this frame; 0 for a model posed without a clock.
var _beat := 0.0


func _ready() -> void:
	super()
	_sound = ArclightSound.new()
	add_child(_sound)


func kind() -> String:
	return "arclight"


func attack_names() -> Array[String]:
	return ["Floor", "Orbs", "Coils"]


## The coils of the roof have no length of their own: each round is its warning and its lightning, the next
## follows `coils_rest` later and the attack ends with the last one.
func timing(what: String) -> float:
	if attack == Arclight.Attack.COILS:
		var fired := v("coils_warn") + v("coils_active")
		match what:
			"interval":
				return fired + v("coils_rest")
			"length":
				return v("coils_windup") + fired + v("coils_recover")
	return super(what)


func blast_at() -> float:
	return ArclightAnimator.FALLEN


func portrait_point() -> Vector3:
	return j["head"].global_position


func portrait_framing() -> float:
	return super() * v("size")


func viewer_framing() -> Vector2:
	return Vector2(2.4, 12.5) * v("size")


## Keeps hold of its lights, to put them out as it dies.
func shine(id: String, energy: float = 1.6) -> ShaderMaterial:
	var light := super(id, energy)
	_lights[light] = energy
	return light


## All of its lights at `share` of their brightness.
func dim(share: float) -> void:
	for light in _lights:
		light.set_shader_parameter("energy", _lights[light] * share)
	palette.set_power(share)


func advance(delta: float) -> void:
	_beat = delta
	super(delta)


## Unplugged, on its knees: `waking` carries the pose from here.
func sleep() -> void:
	waking = 0.0
	_animator.restart()


func wake() -> void:
	waking = -1.0
	dim(1.0)


func asleep() -> bool:
	return waking >= 0.0 and waking < ArclightWaking.RISES.x


## What is left of its current jolts it.
func stir() -> void:
	_animator.jolt()
	_sound.play("shock")
	ArclightSparks.burst(self, core_at(), tone("energy"), 14, 4.5, Vector3.UP, 120.0)


func sound(id: String) -> void:
	_sound.play(id)


## It springs off: `leap` carries the pose from here.
func take_off() -> void:
	leap = 0.0
	_sound.play("leap")


func land() -> void:
	leap = -1.0
	_animator.land()
	_sound.play("land")
	ArclightSparks.dust(self, global_position, 0.8)


## Hope ran into it: the current goes through her.
func shock(hope: Player) -> void:
	add_child(ArclightShock.new(self, hope))
	_sound.play("shock")


## How charged it is, 0 to 1.
func charge() -> float:
	if waking >= 0.0:
		var raised := smoothstep(ArclightWaking.RAISES.x, ArclightWaking.LIGHTS.x, waking)
		return lerpf(ArclightCrackle.RESTING, 1.0, raised * (1.0 - smoothstep(ArclightWaking.SURGE, 0.95, waking)))
	if state != State.ATTACK:
		return ArclightCrackle.RESTING
	var full := smoothstep(0.0, windup() * 0.7, time)
	match attack:
		Arclight.Attack.ORBS:
			return lerpf(ArclightCrackle.RESTING, 1.0, full * (1.0 - smoothstep(windup(), windup() + 0.3, time)))
		Arclight.Attack.FLOOR:
			full *= 1.0 - smoothstep(0.0, 0.2, time - windup() - v("floor_warn") - v("floor_active"))
		Arclight.Attack.COILS:
			full *= 1.0 - smoothstep(0.25, 0.5, time - strike_times()[-1] - v("coils_warn"))
	return lerpf(ArclightCrackle.RESTING, 1.0, full)


## The orb of a coil of its back, in world coordinates.
func coil_tip(index: int) -> Vector3:
	return j["coil%d" % index].global_transform * ArclightCoil.TIP


## The fingertips of a hand.
func fist(index: int) -> Vector3:
	return j["elbow%d" % index].global_transform * Vector3(0, -1.12, 0)


func core_at() -> Vector3:
	return j["torso"].global_transform * Vector3(0, 0.57, 0.4)


## Where a ball grows: one on each coil and the third between them, higher up.
func ball_at(index: int) -> Vector3:
	if index < 2:
		return coil_tip(index)
	return (coil_tip(0) + coil_tip(1)) / 2.0 + Vector3(0, CROWN, 0)


func _build() -> void:
	scale = Vector3.ONE * v("size")
	ArclightMaterials.apply(self)
	ArclightModel.build(self)
	_crackle = ArclightCrackle.new(tone("energy"))
	add_child(_crackle)
	_burnout = ArclightBurnout.new(tone("energy"))
	add_child(_burnout)
	for index in 3:
		var ball := DynamoOrb.new(tone("energy"))
		ball.top_level = true
		ball.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(ball)
		_balls.append(ball)


func _animate(_delta: float) -> void:
	_animator.pose(self, _beat)
	_crackle.pose(self, _beat)
	_spark()
	_grow()
	if state == State.DEATH:
		_burnout.pose(self, _beat)
	if _sound != null and _beat > 0.0:
		_listen()


## Lightning between its fingers, jumping between its two shapes.
func _spark() -> void:
	var tick := int(time * 16.0)
	var charged := charge() > 0.5
	for index in 2:
		for shape in 2:
			var on := (tick + index) % 3 == shape or charged and (tick + shape) % 2 == 0
			j["spark%d%s" % [index, "ab"[shape]]].visible = on and not asleep() and (state != State.DEATH or time < ArclightAnimator.FAILS)


## The three balls, from nothing to what it lets go.
func _grow() -> void:
	var growing := state == State.ATTACK and attack == Arclight.Attack.ORBS and time < windup()
	for index in _balls.size():
		var grown := smoothstep(0.1 + index * 0.1, windup() * 0.92, time) if growing else 0.0
		if grown > 0.0:
			_balls[index].global_position = ball_at(index)
		_balls[index].update(BALL * grown, time + index)


func _pose(delta: float) -> void:
	super(delta)
	if state != State.DEATH or time < blast_at():
		return
	# In pieces, they go on burning.
	_burnout.pose(self, _beat)


## The white of a hit is for its body, not for its lightning.
func _blink() -> void:
	super()
	if _flash_left <= 0.0:
		return
	var clear: Array[Node] = [_crackle, _burnout]
	clear.append_array(currents)
	clear.append_array(_balls)
	for node in clear:
		for light: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			light.material_overlay = null


func _strike() -> void:
	if fighting or _beat <= 0.0 or attack != Arclight.Attack.FLOOR:
		return
	var area := Rect2(global_position.x - SHOWN, global_position.y, SHOWN * 2.0, 0.5)
	add_child(ArclightFloor.new(area, v("floor_warn"), v("floor_active"), 0.0, tone("energy"), null, global_position.x))


func _start_death() -> void:
	super()
	leap = -1.0
	waking = -1.0
	balls_out = false
	_burnout.start(self)
	for current in currents:
		current.update(0.0, -1.0)
	_hush()
	_heard = State.DEATH
	_sound.play("death")


func _end_death() -> void:
	super()
	_burnout.stop()
	dim(1.0)
	# Shown dying once more without coming back to life in between.
	if state == State.DEATH:
		_start_death()


## It hits the floor and comes apart: no fireball, it had already burnt out.
func _blast() -> void:
	_sound.play("collapse")
	var at := global_position + Vector3(topple * 0.8, 0, 0)
	ArclightSparks.dust(self, at, 1.25)
	ArclightSparks.burst(self, at + Vector3(0, 0.25, 0.2), ArclightBurnout.SPARK, 30, 7.5)
	effect.puff(to_local(at + Vector3(0, 0.3, 0)), 2.4)


## Its steps, the sounds of each attack in their moment and the hum of its balls.
func _listen() -> void:
	if state != _heard or (state == State.ATTACK and time <= _beat):
		_heard = state
		_hush()
		if state == State.ATTACK:
			_cues_left = _score()
	while state == State.ATTACK and not _cues_left.is_empty() and time >= _cues_left[0][0]:
		_sound.play(_cues_left.pop_front()[1])
	_sound.hold("orb", 1.0 if balls_out else 0.0)
	# A foot comes down twice in a stride.
	var footfall := floori(_animator.walked() * 2.0)
	if footfall != _footfall:
		_footfall = footfall
		_sound.play("step")


## When each sound of the attack under way comes; a charge ends as its blow lands.
func _score() -> Array:
	var blow := windup()
	match attack:
		Arclight.Attack.FLOOR:
			var burst := blow + v("floor_warn")
			return [[maxf(burst - ArclightSound.seconds("floor_charge"), 0.0), "floor_charge"], [blow, "land"], [burst, "floor_burn"]]
		Arclight.Attack.ORBS:
			return [[maxf(blow - ArclightSound.seconds("orbs_charge"), 0.0), "orbs_charge"], [blow, "orbs_throw"]]
	var cues := []
	for at in strike_times():
		cues.append([at, "coil_charge"])
		cues.append([at + v("coils_warn"), "coil_strike"])
	return cues


func _hush() -> void:
	_cues_left = []
	for id: String in ["floor_charge", "floor_burn", "orbs_charge", "coil_charge", "orb"]:
		_sound.stop(id)
