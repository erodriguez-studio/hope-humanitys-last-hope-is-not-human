class_name DespairVisual
extends BossVisual
## DESPAIR: another unit of Hope's own model that the network infected. It is her in-game model painted
## dark, with her cannon and shots in fuchsia and veins of the virus on its left side.

## Its attacks, in the order of `attack`. The first two are shots: her plain one and her full charged one.
enum Attack { BUSTER, FULL, FIST, DASH_PUNCH }

## Times each attack strikes outside a fight, which sets its own.
const STRIKES: Array[int] = [3, 1, 1, 1]
## Seconds its arm takes to shoot out straight.
const PUNCH := 0.09
## Hope's shot level of each shot attack, and the key of its speed.
const LEVEL: Array[int] = [0, 2]
const SPEED: PackedStringArray = ["shot_speed", "full_speed"]

## Hope's own visual, repainted.
var hope: HopeVisual
## Off the floor; the fight sets it.
var airborne := false
var vein_material: ShaderMaterial
## The parts of her open hand, and the fist that stands in for them to punch.
var open_hand: Array[MeshInstance3D] = []
var fist: Node3D
var thrusters := ThrusterEffect.new()
## Where it was a frame ago and whether it was going up, to light the flames of a jump.
var last_height := 0.0
var rising := false
## Seconds of this frame, before a hold stops its clock: Hope's animator runs on through it.
var step := 0.0
## Seconds since its arm shot out; below 0 while it is still chambered.
var punched := -1.0
## Dashing behind its fist; the fight sets it.
var lunging := false
var _hit := false
var _dash_sound := DashSound.new()
var _shots: Array[ShotDefinition] = []
var _sound := ShotSound.new()


## Whether the attack under way is thrown with its fist.
func punching() -> bool:
	return state == State.ATTACK and attack >= Attack.FIST


func kind() -> String:
	return "despair"


func attack_names() -> Array[String]:
	return ["Buster", "Big shot", "Fist strike", "Dash punch"]


func play(next: State) -> void:
	punched = -1.0
	lunging = false
	_hit = false
	if next == State.ATTACK and not fighting:
		strikes = STRIKES[attack]
	super(next)


func advance(delta: float) -> void:
	step = delta
	if punched >= 0.0:
		punched += delta
	super(delta)
	if punching() and not fighting:
		_rehearse()


## Its free hand: clenched to punch, or open as Hope's.
func clench(on: bool) -> void:
	fist.visible = on
	for part in open_hand:
		part.visible = not on


func punch() -> void:
	if punched < 0.0:
		punched = 0.0


## Whether the fist is leading the dash, where it can land.
func fist_out() -> bool:
	return lunging and punched >= PUNCH * 0.5


func dash_burst() -> void:
	_dash_sound.burst()


## The fist lands: its sound.
func impact() -> void:
	_hit = true
	ShotSound.impact((get_parent().get_parent() if fighting else get_parent()) as Node3D)


## Outside a fight the punches land on nobody: the standing one at full stretch, and the dash, shown on
## the spot, in the middle of it.
func _rehearse() -> void:
	if attack == Attack.FIST:
		if punched >= PUNCH and not _hit:
			impact()
		return
	var since := time - windup()
	lunging = since >= 0.0 and since < 0.45
	if since >= 0.0:
		punch()
	if since >= 0.22 and not _hit:
		impact()


## The shot of a shot attack: hers, in its color.
func shot(which: int) -> ShotDefinition:
	return _shots[which]


## The mouth of its cannon, on the play plane.
func muzzle_at() -> Vector3:
	var at := hope.muzzle.global_position
	return Vector3(at.x, at.y, global_position.z)


## When it comes apart, every piece of it.
func blast_at() -> float:
	return v("break_time")


func _blast() -> void:
	effect.puff(Vector3(0, 0.6, 0), 1.2)
	# A fight sounds the blast itself.
	if not fighting:
		effect.boom()


func portrait_point() -> Vector3:
	return hope.rig().head.global_position + Vector3(0, 0.08, 0)


func portrait_framing() -> float:
	return 0.55


func viewer_framing() -> Vector2:
	return Vector2(1.15, 7.0)


func _build() -> void:
	DespairModel.build(self)
	thrusters.attach(hope.feet, tone("energy"))
	add_child(_sound)
	add_child(_dash_sound)
	for which in SPEED.size():
		var copy := ConfigService.shots[LEVEL[which]].scaled(1.0, 1.0)
		copy.color = tone("energy")
		copy.speed = v(SPEED[which])
		# One past her last level, so her Damage chip does not turn it red.
		if which == Attack.FULL:
			copy.level += 1
		_shots.append(copy)


func _animate(_delta: float) -> void:
	DespairAnimator.pose(self)


## A shot leaves: the cannon kicks. Outside a fight it flies too, harming no one.
func _strike() -> void:
	if attack == Attack.FIST:
		punch()
	if attack >= Attack.FIST:
		return
	hope.shoot(facing, 0.3, 0.36 + LEVEL[attack] * 0.32)
	_sound.fire(_shots[attack].id)
	if not fighting:
		DespairShot.fire(self, muzzle_at(), _shots[attack], facing, 0.0)
