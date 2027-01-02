class_name Boss
extends Enemy
## What every boss shares: it fights in an arena once the encounter sets `active`, never flinches, and
## ends its stage when it is destroyed instead of being removed.

## The killing blow landed; it still has to fall apart.
signal destroyed
## Gone for good: the encounter is won.
signal defeated
## Its weight hit the floor.
signal crashed

const FALL_SPEED := 14.0
## How far over the floor a boss drops in from.
const DROP_HEIGHT := 9.0

var active := false
var floor_y := 0.0
## Height of the arena's roof over its floor.
var ceiling := 6.0
## The X of the gate and of the far wall.
var arena_left := 0.0
var arena_right := 0.0
## Where its entrance ends.
var entry_x := 0.0
## Set by the lab: the only attack it uses (-1, its own choice).
var forced_attack := -1

var _blown := false
var _won := false


## Where it comes in from, over its floor; below 0 it rises out of it.
func entry_height() -> float:
	return DROP_HEIGHT


## Its entrance, `share` of the way from 0 to 1: it drops faster and faster unless it has one of its own.
func enter(share: float) -> void:
	position.y = floor_y + entry_height() * (1.0 - share * share)


## How much current the room has, for a boss that waits in it asleep (`asleep` in its file) and gives it as it
## wakes: 0 to 1, and a flash over it.
func power() -> float:
	return 1.0


## Whether it comes in by the door of the far wall, which opens for it.
func uses_door() -> bool:
	return false


## Its entrance ends.
func arrive() -> void:
	pass


func _physics_process(delta: float) -> void:
	if not active:
		visual.advance(delta)
		return
	if health <= 0.0:
		_fall_apart(delta)
	super(delta)


func take_damage(amount: float) -> void:
	if not active or health <= 0.0:
		return
	health -= amount
	_signs.report(maxf(health, 0.0) / visual.definition.health)
	_follow_damage()
	visual.blink()
	if health > 0.0:
		# It never flinches: an attack under way goes on.
		return
	health = 0.0
	_body.collision_layer = 0
	_die()
	visual.play(EnemyVisual.State.DEATH)
	destroyed.emit()


func _remains() -> bool:
	return true


## Share of `death_time` at which it blows up.
func _blow_share() -> float:
	return 1.0


## The moment it comes apart, `_blow_share` into its death.
func _blow_up() -> void:
	visual.effect.boom()


func _fall_apart(delta: float) -> void:
	# Killed in the air, it drops before it blows up.
	position.y = move_toward(position.y, floor_y, FALL_SPEED * delta)
	if visual.state != EnemyVisual.State.DEATH or visual.effect == null:
		return
	if not _blown and visual.time >= visual.definition.death_time * _blow_share():
		_blown = true
		_blow_up()
	if not _won and visual.time >= visual.definition.death_time:
		_won = true
		defeated.emit()
