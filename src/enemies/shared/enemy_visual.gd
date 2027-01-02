class_name EnemyVisual
extends Node3D
## What behavior code drives: `play` a state, then `advance` it every frame. `struck` fires on the
## frame an attack lands or a shot leaves. ATTACK and HURT return to IDLE; DEATH holds its last pose,
## with its effects in `effect`.

signal struck

enum State { IDLE, MOVE, ATTACK, HURT, DEATH }

## -1 (left) to 1 (right).
var facing := 1.0
## `facing` as the model shows it: it swings round through the front instead of flipping. Poses use it;
## behavior, hazards and effects use `facing`.
var heading := 1.0
## -1 to 1, how far the swing has got; NAN until the first frame, which starts already turned.
var _swing := NAN
## Direction of the target on the play plane, +Y up.
var aim := Vector2.RIGHT
var state := State.IDLE
## Seconds since the state started.
var time := 0.0
var palette: EnemyPalette
var definition: EnemyDefinition
## Only while in DEATH.
var effect: DeathEffect
var _flash := HitFlash.new()
var _lit := false
## Seconds left of the white blink.
var _flash_left := 0.0


func play(next: State) -> void:
	state = next
	time = 0.0
	if next == State.HURT:
		blink()


func advance(delta: float) -> void:
	var before := time
	_flash_left -= delta
	time += delta
	if state == State.ATTACK:
		for at in strike_times():
			if before < at and time >= at:
				_strike()
				struck.emit()
	if (state == State.ATTACK and time >= attack_time()) or (state == State.HURT and time >= definition.hurt_time):
		play(State.IDLE)
	if state == State.DEATH and effect == null:
		effect = DeathEffect.new()
		add_child(effect)
		_start_death()
	elif state != State.DEATH and effect != null:
		effect.free()
		effect = null
		_end_death()
	_turn(delta)
	_pose(delta)
	_blink()


## Blinks white at once, without interrupting what it is doing.
func blink() -> void:
	_flash_left = HitFlash.TIME
	_blink()


## Turns to `facing` at once, for one that was out of sight or is posed without a clock.
func snap_heading() -> void:
	_swing = facing
	heading = facing


## Seconds a swing from one side to the other takes.
func turn_time() -> float:
	return ConfigService.enemy_turn_time


## Seconds into ATTACK at which each hit or shot happens.
func strike_times() -> PackedFloat32Array:
	return PackedFloat32Array()


func attack_time() -> float:
	return 0.0


## 0 to 1 through HURT, peaking at once and fading.
func flinch() -> float:
	return 1.0 - time / definition.hurt_time if state == State.HURT else 0.0


## 0 to 1 through DEATH.
func collapse() -> float:
	return clampf(time / definition.death_time, 0.0, 1.0) if state == State.DEATH else 0.0


## Keeps the white on while a blink lasts.
func _blink() -> void:
	var lit := _flash_left > 0.0
	if lit == _lit:
		return
	_lit = lit
	if lit:
		_flash.cover(self)
	else:
		_flash.uncover()


## Eases `heading` toward `facing`: slow out of one side, quick through the front, slow into the other.
func _turn(delta: float) -> void:
	if is_nan(_swing):
		snap_heading()
	elif state != State.DEATH:
		_swing = move_toward(_swing, facing, 2.0 * delta / turn_time())
		heading = sin(_swing * PI / 2.0)


func _pose(_delta: float) -> void:
	pass


func _strike() -> void:
	pass


func _start_death() -> void:
	pass


## Undoes what dying changed, for when the same model is shown alive again.
func _end_death() -> void:
	pass
