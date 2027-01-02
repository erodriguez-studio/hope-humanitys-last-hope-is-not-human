class_name Victory
extends Node
## What Hope does once a boss is destroyed: she takes no more input or harm, drops to the floor in her
## base pose and, when told to celebrate, turns to the camera and salutes.

const Flare := preload("victory_flare.gd")

## Set from the killing blow until she respawns.
var active := false
var _celebrating := false
var _time := 0.0
var _fired := false
var _flare := Flare.new()


func _ready() -> void:
	add_child(_flare)


func begin() -> void:
	active = true
	_celebrating = false
	_time = 0.0
	_fired = false


func celebrate() -> void:
	_celebrating = active


func reset() -> void:
	active = false
	_celebrating = false


## One physics tick in place of her own.
func update(player: Player, delta: float) -> void:
	player.velocity.x = 0.0
	player.velocity.y = maxf(player.velocity.y - player.definition.gravity() * delta, -player.definition.max_fall_speed)
	player.move_and_slide()
	var grounded := player.is_on_floor()
	var state := HopeVisual.State.IDLE if grounded else HopeVisual.State.AIR
	var facing := player.facing
	if _celebrating and grounded:
		state = HopeVisual.State.VICTORY
		# Square to the camera.
		facing = 0.0
		_time += delta
	player.visual.set_airborne(not grounded)
	player.visual.animate(state, facing, delta)
	if not _fired and _time >= ConfigService.victory.flare_at:
		_fired = true
		_flare.fire(player.visual.muzzle.global_position)
