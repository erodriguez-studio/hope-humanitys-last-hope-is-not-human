extends "res://src/bosses/relay/relay.gd"
## One of the small spiders RELAY lets out of its hatch: it runs the floor to the far wall, climbs it
## and vanishes against the roof, hurting Hope if it meets her. Her shots fly through it. What it does not share is
## in gamedata/bosses/relay/brood/.

const BroodVisual := preload("relay_brood_visual.gd")

var _heading := 1.0


func _create_visual() -> EnemyVisual:
	return BroodVisual.new()


func _warm_up() -> void:
	pass


## Out of the hatch of its mother, from her `surface`, down to `spot` and on toward `heading` (-1 or 1).
func hatch(surface: Vector3, spot: Vector3, heading: float) -> void:
	_heading = heading
	(visual as RelayVisual).mount(surface)
	_go(spot)


func _think(delta: float) -> void:
	if _travelling:
		_travel_on(delta)
		return
	_crawl(_heading, v("walk_speed") * delta)
	# Flat against the roof.
	if _surface().y < -0.99:
		take_damage(health)


## Hope's shots go on to its mother instead of breaking on it.
func stops_shots() -> bool:
	return false


## On the floor the Hyperbeam still reaches something this low: its box is `hit_height` tall.
func _fit_hitbox() -> void:
	super()
	if _surface().y < 0.7:
		return
	var box := _collision.shape as BoxShape3D
	box.size.y = maxf(box.size.y, v("hit_height"))
	_collision.position = Vector3(0, box.size.y / 2.0, 0)


## Unlike a boss, once destroyed it is taken away.
func _remains() -> bool:
	return false


## It goes where it was destroyed, without dropping to the floor.
func _fall_apart(delta: float) -> void:
	floor_y = position.y
	super(delta)


func _die() -> void:
	var held := _surface()
	super()
	(visual as RelayVisual).mount(held)
