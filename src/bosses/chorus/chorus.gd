class_name Chorus
extends BossFight
## CHORUS's fight. It never moves: it casts the holograms of the eight stage bosses across the room, one
## at a time, each on its own path.
## Destroying it brings out its final form (src/bosses/chorus_final/), in the core the room turns into
## (src/stages/arena/core/).


func _create_visual() -> EnemyVisual:
	return ChorusVisual.new()


func _ready() -> void:
	super()
	# Behind the play plane, like the machine it is set into; the holograms come out to meet Hope.
	visual.position.z = -v("set_back")
	_holograms().depth = v("set_back")


func _holograms() -> ChorusHolograms:
	return (visual as ChorusVisual).holograms


## It rises out of the floor.
func entry_height() -> float:
	return -v("rise_from")


func _body_size() -> Vector3:
	return Vector3(3.0, 4.0, 1.0)


func _move(_delta: float) -> void:
	_set_state(EnemyVisual.State.IDLE)


func _prepare(_attack: int) -> void:
	var holograms := _holograms()
	var wall := arena_left if visual.facing < 0.0 else arena_right
	holograms.span = absf(position.x - wall) - 0.8
	holograms.mark = clampf((target.global_position.x - position.x) * visual.facing, 2.5, holograms.span)


func _drive(_attack: int, _delta: float) -> void:
	var area := _holograms().hurts
	if not area.has_area():
		return
	var feet := target.global_position
	if area.intersects(Rect2(feet.x - BossHazard.HOPE_HALF, feet.y, BossHazard.HOPE_HALF * 2.0, target.body_height())):
		target.hurt(v("hologram_damage"), area.get_center().x)


func _die() -> void:
	super()
	_holograms().hurts = Rect2()
