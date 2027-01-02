class_name Relay
extends BossFight
## RELAY's fight: it crawls over the floor, within reach of her shots, and only climbs to get past Hope
## over the roof when she corners it. From where it stands it spits a live web at
## her, and if it catches her it charges or sweeps at once. It charges low and fast along the floor to the wall behind
## her; from the end of the floor across from her its hatch lets small spiders out; and from high on that
## wall a red beam leaves its eye and runs the floor toward it.

const RelayTrack := preload("crawl/relay_track.gd")
const RelayWeb := preload("web/relay_web.gd")
const RelaySweep := preload("sweep/relay_sweep.gd")
## Loaded when used: the brood extends this script.
const BROOD := "res://src/bosses/relay/brood/relay_brood.gd"
const BROOD_VISUAL := "res://src/bosses/relay/brood/relay_brood_visual.gd"
## Where they land from the hatch: ahead of it, and toward the view so they run clear of her legs.
const HATCH_DROP := Vector2(0.35, 0.75)

enum Attack { WEB, BROOD, SWEEP, CHARGE }

## From here up, the normal of what it holds is the floor's, clear of the rounded corners.
const LEVEL := 0.99
## How far its body stands off the surface it holds.
const STAND := 0.95
## How far up and down its head can point, in radians.
const AIM_UP := 1.25
const AIM_DOWN := 0.35
## How far up it spits at most, so its web always leaves ahead of it.
const WEB_UP := 0.6
## Off the wall it comes down from to charge, clear of the rounded corner.
const FOOT := 0.6
## Slowest it still slides as it digs in, as a share of its speed.
const CREEP := 0.2
## How far behind the door it sets out, and how far past it it is back on the play plane.
const PASSAGE := 2.6
const THROUGH := 2.4

## The surface it turns toward on the way somewhere, as an angle from the floor's.
var _from_angle := 0.0
var _to_angle := 0.0
var _brood: Array[Node] = []
## The way round the arena, its place on it and which way it goes: 1 is to the right along the floor.
var _track: RelayTrack
var _run := 0.0
var _way := 1.0
var _crawling := false
## On its way over the roof to the other side of Hope, and whether it has reached the roof.
var _crossing := false
var _roofed := false
## The sweep under way, which stays on its eye.
var _beam: RelaySweep
## Where the charge under way ends, and how fast it goes.
var _to_x := 0.0
var _speed := 0.0
## Its web has just caught Hope: it charges or sweeps next.
var _caught := false
## The line of its web is set: its head no longer follows Hope.
var _marked := false


func _ready() -> void:
	super()
	_warm_up()


## Builds one of its brood and one web ahead of the fight, so the first ones come out without a hitch.
func _warm_up() -> void:
	var one: Node = (load(BROOD_VISUAL) as GDScript).new()
	add_child(one)
	one.free()
	RelayWeb.WebPod.new(look() as RelayVisual, v("web_radius")).free()
	RelayWeb.WebSplat.new(Vector3.UP, 0.0).free()


func _create_visual() -> EnemyVisual:
	return RelayVisual.new()


func _surface() -> Vector3:
	return (visual as RelayVisual).surface


func _body_size() -> Vector3:
	var box := Vector2(2.4, 1.9) if absf(_surface().y) > 0.5 else Vector2(1.9, 2.6)
	box *= v("size")
	return Vector3(box.x, box.y, 1.0)


func _hitbox_center() -> Vector3:
	return super() if _rushing else _surface() * STAND * v("size")


## By its surface, and low as it charges, so it can be jumped.
func _hitbox_size() -> Vector3:
	var size := _body_size()
	if _rushing:
		size.y = minf(size.y, v("charge_height"))
	return size


## By the weight each has (`<attack>_weight`), never the same one three times running nor its brood twice. With
## Hope caught in its web it only charges or sweeps, which reach her before it tears.
func _choose() -> int:
	var weights := {}
	var total := 0.0
	for attack: int in [Attack.CHARGE, Attack.SWEEP] if _caught else Attack.values():
		if attack == _last and (_repeats >= 2 or attack == Attack.BROOD):
			continue
		weights[attack] = v("%s_weight" % (Attack.keys()[attack] as String).to_lower())
		total += weights[attack]
	var at := randf() * total
	for attack: int in weights:
		at -= weights[attack]
		if at <= 0.0:
			return attack
	return Attack.WEB


## Its web is on her: no wait before what follows. With an attack forced by the lab, it keeps to that one.
func _on_caught() -> void:
	if forced_attack >= 0 or (_attacking and look().attack != Attack.WEB) or _travelling:
		return
	_caught = true
	if not _attacking:
		_cooldown = 0.0


func _think(delta: float) -> void:
	# It finishes what it is climbing first: it picks its attacks with its feet on the floor.
	if not _attacking and not _travelling and (_crossing or _surface().y < LEVEL):
		_cooldown = maxf(_cooldown, delta + 0.01)
	super(delta)


## Back and forth over the floor between Hope and the wall. It climbs only to get past her when she has it
## cornered; left up a wall by its sweep, it comes straight down, or goes over if she waits below.
func _move(delta: float) -> void:
	if not _crawling:
		_hold_on()
		_way = _way_down() if absf(_surface().x) > 0.5 else -signf(_gap()) if _gap() != 0.0 else 1.0
	if _crossing:
		_cross(delta)
		return
	var step := v("walk_speed") * delta
	var next := _track.at(_run + _way * step)
	var cornered := absf(_gap()) < v("corner_distance")
	if _surface().y < LEVEL:
		if cornered:
			_way = -_way_down()
			_start_over()
	elif next[1].y < LEVEL:
		# The foot of a wall.
		if cornered:
			_start_over()
		else:
			_way = -_way
	elif signf(_gap()) == _way and absf(_gap()) < v("keep_distance"):
		_way = -_way
	_pace(v("walk_speed"))
	_crawl(_way, step)


func _start_over() -> void:
	_crossing = true
	_roofed = false


## Up, over the roof and down to the floor on the other side, without stopping or turning back.
func _cross(delta: float) -> void:
	_pace(v("roof_speed"))
	_crawl(_way, v("roof_speed") * delta)
	if _surface().y < -LEVEL:
		_roofed = true
	elif _roofed and _surface().y > LEVEL:
		_crossing = false


## The way along a wall that leads to the floor.
func _way_down() -> float:
	return signf(_surface().x)


func _pace(speed: float) -> void:
	(visual as RelayVisual).pace = speed


## Finds its place on the way round from wherever the last thing it did left it.
func _hold_on() -> void:
	if _track == null:
		var left := _wall(-1.0)
		_track = RelayTrack.new(Rect2(left, floor_y, _wall(1.0) - left, ceiling), v("crawl_corner"))
	_crawling = true
	_run = _track.run_at(position, _surface())


## One step along the way round, toward `way`.
func _crawl(way: float, step: float) -> void:
	if not _crawling:
		_hold_on()
	_run += way * step
	var next := _track.at(_run)
	# Gently onto it from where the last attack left it.
	position = position.move_toward(next[0], step * 1.5)
	(visual as RelayVisual).mount(next[1])
	_fit_hitbox()
	visual.facing = way
	_set_state(EnemyVisual.State.MOVE)


## Toward Hope along the surface it holds.
func _face() -> void:
	var along := _surface().rotated(Vector3.BACK, -PI / 2.0)
	visual.facing = 1.0 if (target.global_position - global_position).dot(along) >= 0.0 else -1.0


func _stand(attack: int) -> Vector3:
	_crawling = false
	_crossing = false
	# From wherever it is.
	if attack == Attack.WEB:
		return Vector3.INF
	if attack == Attack.CHARGE:
		return _foot()
	var side := -1.0 if _far_end(0.0).x < (arena_left + arena_right) / 2.0 else 1.0
	if attack == Attack.BROOD:
		return Vector3(_wall(side) - side * v("brood_inset"), floor_y, 0)
	return Vector3(_wall(side), floor_y + v("sweep_climb"), 0)


## Where it charges from: where it stands, or the floor below if it is up a wall or in a corner.
func _foot() -> Vector3:
	if _surface().y > 0.99:
		return Vector3.INF
	var side := -1.0 if position.x < (arena_left + arena_right) / 2.0 else 1.0
	return Vector3(_wall(side) - side * (v("crawl_corner") + FOOT), floor_y, 0)


## The face of the gate's door (-1) or of the far wall (1).
func _wall(side: float) -> float:
	return arena_left + 0.25 if side < 0.0 else arena_right - 0.05


func _go(to: Vector3, then: int = -1) -> void:
	_from_angle = Vector3.UP.signed_angle_to(_surface(), Vector3.BACK)
	var normal := Vector3.UP
	if to.y >= floor_y + ceiling - 0.1:
		normal = Vector3.DOWN
	elif to.y > floor_y + 0.1:
		normal = Vector3.RIGHT if to.x < (arena_left + arena_right) / 2.0 else Vector3.LEFT
	_to_angle = Vector3.UP.signed_angle_to(normal, Vector3.BACK)
	(visual as RelayVisual).take_off()
	super(to, then)


func _travel_on(delta: float) -> void:
	# It rolls over onto the surface it leaps for.
	var share := minf((_travel + delta) / v("travel_time"), 1.0)
	(visual as RelayVisual).mount(Vector3.UP.rotated(Vector3.BACK, lerp_angle(_from_angle, _to_angle, share)))
	(visual as RelayVisual).leap = share
	super(delta)


func _arrive() -> void:
	var normal := Vector3.UP.rotated(Vector3.BACK, _to_angle)
	(visual as RelayVisual).mount(normal.snapped(Vector3.ONE))
	(visual as RelayVisual).land()
	_fit_hitbox()
	crashed.emit()


func _prepare(attack: int) -> void:
	_caught = false
	_marked = false
	_face()
	if attack != Attack.CHARGE:
		return
	(visual as RelayVisual).mount(Vector3.UP)
	_fit_hitbox()
	position.y = floor_y
	_to_x = _wall(visual.facing) - visual.facing * v("charge_room")
	_speed = v("walk_speed")
	_hold()


func uses_door() -> bool:
	return true


## On foot out of the passage behind the door, in its middle until it is through.
func enter(share: float) -> void:
	var from := arena_right + PASSAGE
	position.x = lerpf(from, entry_x, share)
	position.y = floor_y
	position.z = ArenaDoor.Z * smoothstep(arena_right - THROUGH, arena_right, position.x)
	visual.facing = -1.0
	_pace((from - entry_x) / v("arrival_time"))
	_set_state(EnemyVisual.State.MOVE if share < 1.0 else EnemyVisual.State.IDLE)


## It plants itself, ready to fight.
func arrive() -> void:
	(visual as RelayVisual).land()


## The opening of its mouth, on the play plane.
func _mouth() -> Vector3:
	return look().j["tip"].global_position * Vector3(1, 1, 0)


## The middle of its eye, on the play plane.
func _eye() -> Vector3:
	return look().j["eye"].global_position * Vector3(1, 1, 0)


func _drive(attack: int, delta: float) -> void:
	match attack:
		Attack.WEB:
			_mark()
		Attack.SWEEP:
			if is_instance_valid(_beam):
				_beam.from = _eye()
				_aim(_beam.foot())
			elif _struck == 0:
				_aim(Vector3(_sweep_start(), floor_y, 0))
		Attack.CHARGE:
			if _held():
				_charge(delta)


## Faster and faster along the floor to its other end, where it digs in and slides to a stop. Meeting Hope
## does `charge_damage`, not what touching it does.
func _charge(delta: float) -> void:
	var looks := visual as RelayVisual
	_speed = move_toward(_speed, v("charge_speed"), v("charge_boost") * delta)
	var room := clampf(absf(_to_x - position.x) / v("charge_brake"), 0.0, 1.0)
	looks.pace = _speed
	looks.skid = 1.0 - room
	if _rush(_to_x, _speed * maxf(sqrt(room), CREEP), delta, false):
		_release_hold()
		crashed.emit()


## Its head follows Hope until `web_lock` before it spits, or until she gets past it: from then on its web
## goes where its mouth points, wherever she is.
func _mark() -> void:
	var passed := (_chest() - look().j["head"].global_position).dot(_ahead()) <= 0.0
	if passed or visual.time >= look().windup() - v("web_lock"):
		_marked = true
	if not _marked:
		_aim(_chest())
		(visual as RelayVisual).pitch = minf((visual as RelayVisual).pitch, WEB_UP)


## The way it faces along the surface it holds.
func _ahead() -> Vector3:
	return _surface().rotated(Vector3.BACK, -PI / 2.0) * visual.facing


## The way its head points.
func _line() -> Vector3:
	var pitch := (visual as RelayVisual).pitch
	return _ahead() * cos(pitch) + _surface() * sin(pitch)


## Points its head at `at`, as far as its neck turns.
func _aim(at: Vector3) -> void:
	var to := at - look().j["head"].global_position
	(visual as RelayVisual).pitch = clampf(atan2(to.dot(_surface()), to.dot(_ahead())), -AIM_DOWN, AIM_UP)


func _chest() -> Vector3:
	return target.global_position + Vector3(0, target.body_height() * 0.6, 0)


## Where the foot of the sweep sets out: the wall it is not on.
func _sweep_start() -> float:
	return arena_right - 0.3 if _surface().x > 0.0 else arena_left + 0.4


func _strikes(attack: int) -> int:
	match attack:
		Attack.BROOD:
			return int(v("brood_count"))
	return 1


func _strike_now(attack: int, _index: int) -> void:
	var inward := _surface().x
	match attack:
		Attack.WEB:
			var web := RelayWeb.new(look() as RelayVisual, _mouth(), _line(), v("web_speed"), v("web_radius"), v("web_damage"),
				v("web_slow"), v("web_slow_time"), v("web_stay"), target)
			web.burst.connect((visual as RelayVisual).splat)
			web.caught.connect(_on_caught)
			_hazard(web)
		Attack.BROOD:
			_hatch(1.0 if position.x < (arena_left + arena_right) / 2.0 else -1.0)
		Attack.SWEEP:
			_beam = RelaySweep.new(_eye(), Vector3(_sweep_start(), floor_y, 0),
				Vector3(position.x + inward * v("sweep_stop"), floor_y, 0), v("sweep_warn"), v("sweep_time"), 0.09,
				v("sweep_damage"), look().tone("sweep"), target)
			_beam.burns_below = floor_y + v("sweep_bite")
			_hazard(_beam)


## One more out of the hatch in sight, which runs to the other wall.
func _hatch(heading: float) -> void:
	var small: Boss = (load(BROOD) as GDScript).new()
	small.target = target
	small.passive = passive
	small.floor_y = floor_y
	small.ceiling = ceiling
	small.arena_left = arena_left
	small.arena_right = arena_right
	small.top_level = true
	small.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	small.position = look().j["exit0" if visual.facing > 0.0 else "exit1"].global_position + Vector3(0, 0, 0.3)
	add_child(small)
	small.active = true
	_brood = _brood.filter(func(one: Variant) -> bool: return is_instance_valid(one))
	_brood.append(small)
	var spot := Vector3(small.position.x + heading * HATCH_DROP.x, floor_y, HATCH_DROP.y)
	small.call("hatch", _surface(), spot, heading)


## It stays on the surface the attack left it on, and crawls on from there.
func _finish(_attack: int) -> void:
	if _caught:
		_cooldown = 0.0


func _die() -> void:
	super()
	(visual as RelayVisual).leap = -1.0
	# Its brood goes with it.
	for one: Variant in _brood:
		if is_instance_valid(one):
			(one as Enemy).take_damage((one as Enemy).health)
	(visual as RelayVisual).mount(Vector3.UP)
