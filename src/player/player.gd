class_name Player
extends CharacterBody3D
## Side-view movement locked to the Z = 0 plane: run, variable jump, dash and wall jump. Shooting is in weapon/.

signal health_changed(health: int)
signal lives_changed(lives: int)
signal died

const GROUP := &"player"
## Bodies in this group cannot be wall slid or wall jumped.
const NO_WALL_JUMP_GROUP := &"no_wall_jump"

var definition: PlayerDefinition
var visual: HopeVisual
var facing: float = 1.0
var health: int = ConfigService.max_health
var lives: int = ConfigService.start_lives
## Tests of the route switch damage off.
var invulnerable := false
var _safe_left: float
var _coyote: float
var _buffer: float
var _dash_left: float
var _wall_lock: float
var _air_dash_used: bool
## Keeps the dash speed through a jump started while dashing.
var _boosted: bool
var _cannon := ArmCannon.new()
var _dust := DustEffect.new()
var _footsteps := FootstepSound.new()
var _dash_sound := DashSound.new()
## Hope is a machine too: she shows damage as enemies do.
var _signs := DamageSigns.new(Vector3(0.7, 1.7, 0.7))


func _ready() -> void:
	definition = ConfigService.player
	add_to_group(GROUP)
	axis_lock_linear_z = true
	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.7
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)
	visual = HopeVisual.new()
	add_child(visual)
	_cannon.shooter = self
	_cannon.visual = visual
	add_child(_cannon)
	add_child(_dust)
	add_child(_footsteps)
	add_child(_dash_sound)
	add_child(_signs)
	health_changed.connect(func(value: int) -> void: _signs.report(float(value) / ConfigService.max_health))
	visual.stepped.connect(func() -> void:
		_dust.step(facing)
		_footsteps.step())


func _physics_process(delta: float) -> void:
	var input := signf(Input.get_axis("move_left", "move_right"))
	var grounded := is_on_floor()
	var wall := 0.0
	if not grounded and is_on_wall() and input != 0.0 and signf(get_wall_normal().x) == -input and not _wall_blocks_jump():
		wall = input
	_coyote = definition.coyote_time if grounded else _coyote - delta
	_buffer = definition.jump_buffer if Input.is_action_just_pressed("jump") else _buffer - delta
	_wall_lock -= delta
	_dash_left -= delta
	_safe_left -= delta
	# Blinks while it cannot be hurt again.
	visual.visible = _safe_left <= 0.0 or int(_safe_left * 16.0) % 2 == 0
	if grounded or wall != 0.0:
		_air_dash_used = false
		if _dash_left <= 0.0:
			_boosted = false

	if _wall_lock <= 0.0 and input != 0.0:
		facing = input
	if Input.is_action_just_pressed("dash") and wall == 0.0 and (grounded or not _air_dash_used):
		_dash_left = definition.dash_duration
		_air_dash_used = not grounded
		_boosted = true
		_dash_sound.burst()
	if _dash_left > 0.0 and (Input.is_action_just_released("dash") or is_on_wall()):
		_dash_left = 0.0

	if _buffer > 0.0 and wall != 0.0:
		velocity = Vector3(-wall * definition.wall_jump_push, definition.jump_velocity(), 0.0)
		facing = -wall
		_wall_lock = definition.wall_jump_lock
		_buffer = 0.0
		_dash_left = 0.0
		_boosted = Input.is_action_pressed("dash")
	elif _buffer > 0.0 and _coyote > 0.0:
		velocity.y = definition.jump_velocity()
		_buffer = 0.0
		_coyote = 0.0
		_dash_left = 0.0

	if Input.is_action_just_released("jump") and velocity.y > 0.0:
		velocity.y *= 0.45

	var dashing := _dash_left > 0.0
	if dashing:
		velocity.x = facing * definition.dash_speed
		velocity.y = 0.0
	else:
		if _wall_lock <= 0.0:
			velocity.x = input * (definition.dash_speed if _boosted and not grounded else definition.run_speed)
		var gravity := definition.gravity() * (definition.fall_gravity_scale if velocity.y < 0.0 else 1.0)
		var limit := definition.wall_slide_speed if wall != 0.0 else definition.max_fall_speed
		velocity.y = maxf(velocity.y - gravity * delta, -limit)
	move_and_slide()

	var state := HopeVisual.State.IDLE
	if dashing:
		state = HopeVisual.State.DASH
	elif wall != 0.0:
		state = HopeVisual.State.WALL
	elif not is_on_floor():
		state = HopeVisual.State.AIR
	elif input != 0.0:
		state = HopeVisual.State.RUN
	# Against a wall the cannon points away from it.
	_cannon.update(-wall if wall != 0.0 else facing, delta)
	visual.animate(state, facing, delta)
	_cannon.after_pose(delta)
	if Input.is_action_just_pressed("dash") and dashing and is_on_floor():
		_dust.dash(facing)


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
	position.x = move_toward(position.x, x, definition.run_speed * delta)
	visual.animate(HopeVisual.State.IDLE if there else HopeVisual.State.RUN, facing, delta)
	return there


## Carried along at `speed` by something heavier: it overrides her input for a moment.
func shove(speed: float) -> void:
	velocity.x = speed
	_wall_lock = 0.1
	_dash_left = 0.0


## Held by something that moves her with `carry`: no input or physics until `release`.
func seize() -> void:
	set_physics_process(false)
	velocity = Vector3.ZERO
	_dash_left = 0.0
	_boosted = false
	visual.visible = true


func carry(at: Vector3, delta: float) -> void:
	position = at
	visual.animate(HopeVisual.State.AIR, facing, delta)


func release(throw: Vector3) -> void:
	set_physics_process(true)
	velocity = throw
	_wall_lock = 0.3


## Takes damage from something at `from_x`, knocking Hope away from it.
func hurt(amount: float, from_x: float) -> void:
	if invulnerable or _safe_left > 0.0 or health == 0:
		return
	health = maxi(health - int(ceil(amount)), 0)
	_safe_left = ConfigService.invulnerable_time
	velocity = Vector3(5.0 if position.x >= from_x else -5.0, 4.0, 0.0)
	_wall_lock = 0.18
	_dash_left = 0.0
	_boosted = false
	health_changed.emit(health)
	if health == 0:
		died.emit()


func heal_full() -> void:
	health = ConfigService.max_health
	health_changed.emit(health)


## Restores up to `amount` segments. False if health was already full.
func heal(amount: int) -> bool:
	if health >= ConfigService.max_health:
		return false
	health = mini(health + amount, ConfigService.max_health)
	health_changed.emit(health)
	return true


## False if she already carries the most lives.
func add_life() -> bool:
	if lives >= ConfigService.max_lives:
		return false
	lives += 1
	lives_changed.emit(lives)
	return true


## False when that was the last one.
func lose_life() -> bool:
	lives = maxi(lives - 1, 0)
	lives_changed.emit(lives)
	return lives > 0


func respawn(at: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_dash_left = 0.0
	_wall_lock = 0.0
	_cannon.reset()
	reset_physics_interpolation()
