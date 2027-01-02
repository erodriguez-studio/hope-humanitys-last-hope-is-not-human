extends BossHazard
## The live ball of web RELAY spits (`WebPod`): it swells as it flies straight on, tumbling. On Hope it
## breaks, hurting and slowing her; on a wall or the floor it stays stuck for a while (`WebSplat`), harmless.

signal burst
## It broke on Hope, who is slowed.
signal caught

const WebPod := preload("web_pod.gd")
const WebSplat := preload("web_splat.gd")
## Seconds it takes to swell, and how small it starts.
const OPENING := 0.3
const FOLDED := 0.3
const LASTING := 4.0
## Seconds its pieces take to be gone once it breaks.
const BURST := 0.5

var velocity: Vector3
var radius: float
var slow: float
var slow_time: float
## Seconds it stays stuck where it lands.
var stay: float
var _from: Vector3
var _pod: WebPod
## Seconds since it broke; below 0 it still flies.
var _broken := -1.0
var _splat: WebSplat


func _init(boss: RelayVisual, from: Vector3, aim: Vector3, speed: float, reach: float, amount: float, share: float,
		seconds: float, stuck: float, hope: Player) -> void:
	super()
	_from = from
	velocity = aim.normalized() * speed
	radius = reach
	damage = amount
	slow = share
	slow_time = seconds
	stay = stuck
	target = hope
	_pod = WebPod.new(boss, reach)


func _ready() -> void:
	global_position = _from
	add_child(_pod)
	_pose()


func _physics_process(delta: float) -> void:
	_age += delta
	if _splat != null:
		if not _splat.pose(_age):
			queue_free()
		return
	if _broken >= 0.0:
		_broken += delta
		if _broken >= BURST:
			queue_free()
			return
		_pod.shatter(_broken, BURST)
		return
	var from := global_position
	var to := from + velocity * delta
	var feet := target.global_position
	var closest := Geometry3D.get_closest_points_between_segments(from, to,
		feet + Vector3(0, 0.3, 0), feet + Vector3(0, target.body_height() - 0.3, 0))
	if closest[0].distance_to(closest[1]) < radius + HOPE_HALF:
		if target.hurt(damage, from.x):
			target.slow(slow, slow_time)
			caught.emit()
		_break()
		return
	var landing := EnemyShot.landing(self, from, to)
	if not landing.is_empty():
		_stick(landing["position"], landing["normal"])
	elif _age > LASTING:
		queue_free()
	else:
		global_position = to
		_pose()


## Its silk stays on the surface it met; nothing of the ball is left to fly apart.
func _stick(at: Vector3, normal: Vector3) -> void:
	_pod.queue_free()
	global_position = at
	_age = 0.0
	_splat = WebSplat.new(normal, stay)
	add_child(_splat)
	burst.emit()


func _break() -> void:
	_broken = 0.0
	burst.emit()


func _pose() -> void:
	_pod.fly(velocity, _age, lerpf(FOLDED, 1.0, smoothstep(0.0, OPENING, _age)))
