class_name EnemyVisual
extends Node3D
## What behavior code drives: `play` a state, then `advance` it every frame. `struck` fires on the
## frame an attack lands or a shot leaves. ATTACK and HURT return to IDLE; DEATH holds its last pose,
## with its effects in `effect`.

signal struck

const FLASH_STEP := 0.05

enum State { IDLE, MOVE, ATTACK, HURT, DEATH }

## -1 (left) to 1 (right).
var facing := 1.0
## Direction of the target on the play plane, +Y up.
var aim := Vector2.RIGHT
var state := State.IDLE
## Seconds since the state started.
var time := 0.0
var palette: EnemyPalette
var definition: EnemyDefinition
## Only while in DEATH.
var effect: DeathEffect
var _flash := StandardMaterial3D.new()
var _lit := false
## Seconds left of a blink that leaves the state alone.
var _flash_left := 0.0


func play(next: State) -> void:
	state = next
	time = 0.0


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
	_pose(delta)
	_blink()


## Blinks as when hurt, without interrupting what it is doing.
func blink() -> void:
	_flash_left = definition.hurt_time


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


## Blinks white while hurt.
func _blink() -> void:
	var lit := (state == State.HURT and int(time / FLASH_STEP) % 2 == 0
		or _flash_left > 0.0 and int(_flash_left / FLASH_STEP) % 2 == 0)
	if lit == _lit:
		return
	_lit = lit
	_flash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flash.albedo_color = Color.WHITE
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		mesh.material_overlay = _flash if lit else null


func _pose(_delta: float) -> void:
	pass


func _strike() -> void:
	pass


func _start_death() -> void:
	pass


## Undoes what dying changed, for when the same model is shown alive again.
func _end_death() -> void:
	pass
