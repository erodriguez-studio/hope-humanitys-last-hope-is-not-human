class_name Player
extends CharacterBody3D
## Side-view movement locked to the Z = 0 plane: run, variable jump, dash and wall jump. Shooting is in weapon/.

signal health_changed(health: int)
signal died
## The Hyperbeam's charge, 0 to 1; below 0 without the chip.
signal power_changed(share: float)

const Thrown := preload("hit/thrown/thrown.gd")
const Slowed := preload("hit/slowed/slowed.gd")
const GROUP := &"player"
## Bodies in this group cannot be wall slid or wall jumped.
const NO_WALL_JUMP_GROUP := &"no_wall_jump"
const HEIGHT := 1.7

var definition: PlayerDefinition
var visual: HopeVisual
var facing: float = 1.0
var health: int = ChipLoadout.max_health()
var lives: int = ConfigService.lives
## Tests of the route switch damage off.
var invulnerable := false
var _safe_left: float
var _owed: float
## While the Defense chip's barrier shows, Hope does not blink, or it would blink with her.
var _guard_left: float
var _coyote: float
var _buffer: float
var _dash_left: float
var _wall_lock: float
var _air_dash_used: bool
## Keeps the dash speed through a jump started while dashing.
var _boosted: bool
var _cannon := ArmCannon.new()
var _dust := DustEffect.new()
var _thrusters := ThrusterEffect.new()
var _footsteps := FootstepSound.new()
var _dash_sound := DashSound.new()
## Hope is a machine too: she shows damage as enemies do.
var _signs := DamageSigns.new(Vector3(0.7, 1.7, 0.7))
var _shield := EnergyShield.new()
var _regeneration := Regeneration.new()
var _beam := Hyperbeam.new()
var _phase := PhaseDash.new()
var _sentinel := SentinelDrone.new()
var _victory := Victory.new()
var _thrown := Thrown.new()
var _slowed := Slowed.new()
var _power := -1.0


func _ready() -> void:
	definition = ConfigService.player
	add_to_group(GROUP)
	axis_lock_linear_z = true
	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = HEIGHT
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)
	visual = HopeVisual.new()
	add_child(visual)
	_thrusters.attach(visual.feet)
	_cannon.shooter = self
	_cannon.visual = visual
	add_child(_cannon)
	add_child(_dust)
	add_child(_footsteps)
	add_child(_dash_sound)
	add_child(_signs)
	add_child(_victory)
	_slowed.visual = visual
	add_child(_slowed)
	_beam.visual = visual
	_regeneration.visual = visual
	_beam.shooter = self
	_sentinel.player = self
	for chip: Node in [_shield, _regeneration, _beam, _phase, _sentinel]:
		add_child(chip)
	health_changed.connect(func(value: int) -> void: _signs.report(float(value) / ChipLoadout.max_health()))
	visual.stepped.connect(func() -> void:
		_dust.step(facing)
		_footsteps.step())


func _physics_process(delta: float) -> void:
	if _victory.active:
		_victory.update(self, delta)
		_thrusters.update(false, false, is_on_floor(), false, delta)
		_phase.update(false, self, delta)
		_report_power()
		return
	_shield.update(delta)
	_beam.update(delta)
	# It lasts only while its button is held; nothing else she presses cuts it.
	if _beam.active and not Input.is_action_pressed("hyperbeam"):
		_beam.stop(true)
	# She holds her place while the Hyperbeam fires.
	var planted := _beam.active
	var helpless := _thrown.helpless()
	var input := 0.0 if planted or helpless else signf(Input.get_axis("move_left", "move_right"))
	var grounded := is_on_floor()
	var wall := 0.0
	if not grounded and is_on_wall() and input != 0.0 and signf(get_wall_normal().x) == -input and not _wall_blocks_jump():
		wall = input
	_coyote = definition.coyote_time if grounded else _coyote - delta
	_buffer = definition.jump_buffer if Input.is_action_just_pressed("jump") and not planted and not helpless else _buffer - delta
	# A web holds her legs: no jump until it tears.
	if _slowed.caught():
		_buffer = 0.0
	_wall_lock -= delta
	_dash_left -= delta
	_safe_left -= delta
	_guard_left -= delta
	# Blinks while it cannot be hurt again.
	visual.visible = _safe_left <= 0.0 or _guard_left > 0.0 or visual.flashing() or int(_safe_left * 16.0) % 2 == 0
	if grounded or wall != 0.0:
		_air_dash_used = false
		if _dash_left <= 0.0:
			_boosted = false

	if _wall_lock <= 0.0 and input != 0.0:
		facing = input
	var dash_speed := ChipLoadout.value("dash_speed", definition.dash_speed)
	# The Stability chip raises the jump and speeds it up alike: the time in the air stays the same.
	var spring := ChipLoadout.value("jump_height", definition.jump_height) / definition.jump_height
	if not planted and not helpless and Input.is_action_just_pressed("dash") and wall == 0.0 and (grounded or not _air_dash_used):
		_dash_left = definition.dash_duration
		_air_dash_used = not grounded
		_boosted = true
		_dash_sound.burst()
		_phase.begin()
	if _dash_left > 0.0 and (Input.is_action_just_released("dash") or is_on_wall()):
		_dash_left = 0.0

	if _buffer > 0.0 and wall != 0.0:
		velocity = Vector3(-wall * definition.wall_jump_push, definition.jump_velocity() * spring, 0.0)
		facing = -wall
		_wall_lock = definition.wall_jump_lock
		_buffer = 0.0
		_dash_left = 0.0
		_boosted = Input.is_action_pressed("dash")
		_thrusters.ignite()
	elif _buffer > 0.0 and _coyote > 0.0:
		velocity.y = definition.jump_velocity() * spring
		_buffer = 0.0
		_coyote = 0.0
		_dash_left = 0.0
		_thrusters.ignite()

	if Input.is_action_just_released("jump") and velocity.y > 0.0 and not helpless:
		velocity.y *= 0.45
	var dashing := _dash_left > 0.0
	if dashing:
		velocity.x = facing * dash_speed
		velocity.y = 0.0
	else:
		if planted:
			velocity.x = 0.0
			_boosted = false
		elif helpless:
			velocity.x = _thrown.drift(velocity.x, delta)
			# No chip changes how a throw carries her.
			spring = 1.0
		elif _wall_lock <= 0.0:
			var run_speed := ChipLoadout.value("run_speed", definition.run_speed) * _slowed.share
			velocity.x = input * (dash_speed if _boosted and not grounded else run_speed)
		var gravity := definition.gravity() * spring * (definition.fall_gravity_scale if velocity.y < 0.0 else 1.0)
		var limit := definition.wall_slide_speed if wall != 0.0 else definition.max_fall_speed
		velocity.y = maxf(velocity.y - gravity * delta, -limit)
		# The Hyperbeam holds her where she fired it, in the air too.
		if planted and not grounded:
			velocity.y = 0.0
	_slowed.update(delta)
	move_and_slide()
	if _thrown.update(is_on_floor(), delta):
		_dust.dash(facing)
		_footsteps.step()
	# Back in control, whatever she does gets her up at once.
	if not helpless and (input != 0.0 or dashing or velocity.y > 0.0):
		_thrown.stop()

	var state := HopeVisual.State.IDLE
	if _thrown.active:
		state = HopeVisual.State.THROWN
	elif dashing:
		state = HopeVisual.State.DASH
	elif wall != 0.0:
		state = HopeVisual.State.WALL
	elif not is_on_floor():
		state = HopeVisual.State.AIR
	elif input != 0.0:
		state = HopeVisual.State.RUN
	# Against a wall the cannon points away from it.
	var aim := -wall if wall != 0.0 else facing
	if not helpless and Input.is_action_just_pressed("hyperbeam") and _beam.fire(aim):
		_thrown.stop()
		_dash_left = 0.0
		_cannon.reset()
	if _beam.active:
		visual.shoot(_beam.aim, 0.05)
	elif not helpless:
		_cannon.update(aim, delta)
	# Hunched lower into a Phase dash.
	visual.set_hunch(float(ConfigService.chip_values["phase"]["dash_hunch"]) if ChipLoadout.has("phase") else 0.0)
	visual.set_airborne(not is_on_floor())
	visual.set_down(_thrown.down)
	visual.animate(state, facing, delta)
	_cannon.after_pose(delta)
	_beam.after_pose(delta)
	_slowed.after_pose(is_on_floor(), delta)
	_thrusters.update(velocity.y > 0.0, dashing, is_on_floor(), _beam.active and not is_on_floor(), delta)
	_phase.update(dashing, self, delta)
	_regenerate(delta)
	_report_power()
	if Input.is_action_just_pressed("dash") and dashing and is_on_floor():
		_dust.dash(facing)


## The Life chip mends her while she stands still.
func _regenerate(delta: float) -> void:
	var most := ChipLoadout.max_health()
	var mending := (ChipLoadout.has("life") and health > 0 and health < most and is_on_floor()
			and absf(velocity.x) < 0.1)
	var mended := _regeneration.update(mending, most, delta)
	if mended > 0:
		heal(mended)


func _report_power() -> void:
	var share := _beam.share() if ChipLoadout.has("hyperbeam") else -1.0
	if share != _power:
		_power = share
		power_changed.emit(share)


## Every drawn frame, on the interpolated body, so the smoke does not jitter.
func _process(_delta: float) -> void:
	_signs.follow(get_global_transform_interpolated().origin + Vector3(0, 0.85, 0))


func _wall_blocks_jump() -> bool:
	for i in get_slide_collision_count():
		var body := get_slide_collision(i).get_collider() as Node
		if body != null and body.is_in_group(NO_WALL_JUMP_GROUP):
			return true
	return false


## Runs to `x` on its own, without physics or input, for a scripted moment. True once there.
func run_in(x: float, delta: float) -> bool:
	var there := is_equal_approx(position.x, x)
	_stop_effects()
	position.x = move_toward(position.x, x, definition.run_speed * delta)
	visual.animate(HopeVisual.State.IDLE if there else HopeVisual.State.RUN, facing, delta)
	return there


## Carried along at `speed` by something heavier: it overrides her input for a moment.
func shove(speed: float) -> void:
	# A Phase dash runs on through whatever pushes.
	if ChipLoadout.has("phase") and _dash_left > 0.0:
		return
	_beam.stop()
	_thrown.stop()
	velocity.x = speed
	_wall_lock = 0.1
	_dash_left = 0.0


## Held by something that moves her with `carry`: no input or physics until `release`.
func seize() -> void:
	set_physics_process(false)
	velocity = Vector3.ZERO
	_dash_left = 0.0
	_boosted = false
	_stop_effects()
	visual.calm()
	visual.visible = true


func carry(at: Vector3, delta: float) -> void:
	position = at
	visual.animate(HopeVisual.State.HELD, facing, delta)


func release(throw: Vector3) -> void:
	set_physics_process(true)
	velocity = throw
	_wall_lock = 0.3


## How tall she is to shots and beams: crouched while she dashes. Walls and floors still see her whole.
func body_height() -> float:
	return definition.dash_height if _dash_left > 0.0 else HEIGHT


## Takes damage from something at `from_x`, knocking Hope away from it. True if the hit landed.
func hurt(amount: float, from_x: float) -> bool:
	if invulnerable or _victory.active or _safe_left > 0.0 or health == 0:
		return false
	var blow := amount * ChipLoadout.value("damage_taken", ConfigService.damage_taken)
	if _shield.ready_to_block():
		_guard_left = BarrierFlash.TIME
		blow = _shield.absorb(blow, self, visual, 1.0 if from_x > position.x else -1.0)
	# What is left of a hit under one segment is owed: two hits of half a segment take one.
	_owed += blow
	if blow > 0.0:
		visual.flash()
	var taken := int(_owed + 0.001)
	_owed = maxf(_owed - taken, 0.0)
	health = maxi(health - taken, 0)
	_thrown.stop()
	_safe_left = ConfigService.invulnerable_time
	_beam.stop()
	# The Phase chip keeps a dash going through a hit: she is hurt, not stopped.
	if not (ChipLoadout.has("phase") and _dash_left > 0.0 and health > 0):
		var away := 1.0 if position.x >= from_x else -1.0
		velocity = Vector3(away * ChipLoadout.value("knockback_push", ConfigService.knockback_push),
				ChipLoadout.value("knockback_lift", ConfigService.knockback_lift), 0.0)
		_wall_lock = ConfigService.knockback_lock
		_dash_left = 0.0
		_boosted = false
		_thrusters.stop()
	health_changed.emit(health)
	if health == 0:
		died.emit()
	return true


## Flung away from `from_x` by a blow with a push of its own, in place of the knockback of `hurt`: no
## chip changes it. She flies off at `speed`, facing what hit her, and slides to a stop on a knee and a hand.
func throw_back(from_x: float, speed: float, lift: float) -> void:
	if health == 0:
		return
	var away := 1.0 if position.x >= from_x else -1.0
	velocity = Vector3(away * speed, lift, 0.0)
	facing = -away
	_thrown.begin(speed)
	visual.calm()
	_wall_lock = 0.0
	_buffer = 0.0
	_dash_left = 0.0
	_boosted = false
	_thrusters.stop()


## Caught in a web: she runs at `share` of her speed and cannot jump for `seconds`.
func slow(share: float, seconds: float) -> void:
	if health > 0:
		_slowed.begin(share, seconds)


func heal_full() -> void:
	_owed = 0.0
	health = ChipLoadout.max_health()
	health_changed.emit(health)


## Restores up to `amount` segments. False if health was already full.
func heal(amount: int) -> bool:
	if health >= ChipLoadout.max_health():
		return false
	health = mini(health + amount, ChipLoadout.max_health())
	health_changed.emit(health)
	return true


## False if she already carries the most lives.
func add_life() -> bool:
	if lives >= ConfigService.lives:
		return false
	lives += 1
	return true


## For chips switched in the debug menu: health follows the new maximum.
func refresh_chips(previous_max: int) -> void:
	var most := ChipLoadout.max_health()
	health = clampi(health + most - previous_max, mini(health, 1), most)
	health_changed.emit(health)


## False when that was the last one.
func lose_life() -> bool:
	lives = maxi(lives - 1, 0)
	return lives > 0


func respawn(at: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_dash_left = 0.0
	_boosted = false
	_wall_lock = 0.0
	_slowed.stop()
	_thrown.stop()
	_cannon.clear()
	_shield.reset()
	_victory.reset()
	_beam.reset()
	_thrusters.stop()
	reset_physics_interpolation()
	_sentinel.snap()


## A boss is destroyed: everything under way is cut short, and from here input no longer moves her and
## nothing hurts her.
func win() -> void:
	_victory.begin()
	_cannon.clear()
	_stop_effects()
	_dash_left = 0.0
	_boosted = false
	_wall_lock = 0.0
	_buffer = 0.0
	_safe_left = 0.0
	_guard_left = 0.0
	velocity = Vector3(0.0, minf(velocity.y, 0.0), 0.0)
	visual.visible = true
	visual.calm()


## The boss has blown up: she salutes, as soon as she is on the floor.
func celebrate() -> void:
	_victory.celebrate()


## A stage's opening keeps the Sentinel away until READY shows.
func hold_sentinel(held: bool) -> void:
	_sentinel.held = held


## For moments in which something else moves her.
func _stop_effects() -> void:
	_slowed.stop()
	_thrown.stop()
	_beam.stop()
	_regeneration.stop()
	_thrusters.stop()
