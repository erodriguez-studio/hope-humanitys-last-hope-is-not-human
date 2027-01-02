extends RefCounted
## Its legs, solved from where their feet stand: the body leans, drops and turns over pads that stay
## planted. Feet are in the space of its `body`, whose floor is the surface it holds.

## Share of a stride each foot spends on the surface, how far it reaches each way and how high it lifts.
const PLANTED := 0.5
const REACH := 0.42
const LIFT := 0.24

## Both bones and their angles as modeled, seen in the plane of the leg and outward.
static var _thigh := RelayLeg.KNEE.length()
static var _shin := (RelayLeg.ANKLE - RelayLeg.KNEE).length()
static var _thigh_rest := RelayLeg.KNEE.angle()
static var _shin_rest := (RelayLeg.ANKLE - RelayLeg.KNEE).angle()


static func side(index: int) -> float:
	return -1.0 if index % 2 == 0 else 1.0


## -1 for the back pair, 0 for the middle one and 1 for the front.
static func row(index: int) -> int:
	return index / 2 - 1


## Where a foot stands at rest, `spread` times as far out.
static func rest(index: int, spread: float = 1.0) -> Vector3:
	var fan := row(index) * RelayModel.SPLAY
	var out := RelayLeg.LIFT + RelayLeg.ANKLE.x
	return Vector3(side(index) * (RelayModel.HIP.x + cos(fan) * out * spread), 0,
		row(index) * RelayModel.HIP.z + sin(fan) * out * spread)


## Strides a second that keep the planted feet from sliding at `speed`, in its own units.
static func cadence(speed: float) -> float:
	return speed * PLANTED / (2.0 * REACH)


## How far foot `index` is from where it rests, `phase` strides into a walk toward `along`. Three feet
## move at a time.
static func stride(index: int, phase: float, along: Vector3) -> Vector3:
	var at := fposmod(phase + ((index / 2 + index) % 2) * 0.5 + row(index) * 0.05, 1.0)
	if at < PLANTED:
		return along * lerpf(REACH, -REACH, at / PLANTED)
	var share := (at - PLANTED) / (1.0 - PLANTED)
	return along * lerpf(-REACH, REACH, smoothstep(0.0, 1.0, share)) + Vector3.UP * sin(share * PI) * LIFT


## Bends leg `index` from the body, wherever it is, to a foot standing at `foot`.
static func stand(boss: RelayVisual, index: int, foot: Vector3) -> void:
	var hip := boss.j["hip%d" % index]
	var leg := boss.j["leg%d" % index]
	var knee := boss.j["knee%d" % index]
	var out := side(index)
	var core := boss.j["core"].transform
	var to := core.affine_inverse() * (foot + Vector3.UP * RelayLeg.SOLE) - hip.position
	hip.rotation = Vector3(0, atan2(-out * to.z, out * to.x), 0)
	var reach := Vector2(Vector2(to.x, to.z).length() - RelayLeg.LIFT, to.y)
	var span := clampf(reach.length(), _shin - _thigh + 0.05, _shin + _thigh - 0.02)
	var high := reach.angle() + acos(clampf((_thigh * _thigh + span * span - _shin * _shin) / (2.0 * _thigh * span), -1.0, 1.0))
	var low := (reach.normalized() * span - Vector2.from_angle(high) * _thigh).angle()
	leg.rotation = Vector3(0, 0, out * (high - _thigh_rest))
	knee.rotation = Vector3(0, 0, out * wrapf(low - _shin_rest - high + _thigh_rest, -PI, PI))
	# The pad lies flat on the surface however the body leans.
	var bent := core.basis * hip.basis * leg.basis * knee.basis
	boss.j["foot%d" % index].basis = bent.inverse() * Basis(Vector3.UP, hip.rotation.y)
