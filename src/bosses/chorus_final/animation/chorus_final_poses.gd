class_name ChorusFinalPoses
## The key poses of CHORUS's final form. Each is what differs from its stance. Arm and leg angles are in
## radians: -x swings forward, +z away from the body, on either side. Pair 0 is its right (buster), 1 its
## left (saber).

const STANCE := {
	"root": Vector3.ZERO, "lean": Vector3.ZERO,
	"hips": Vector3.ZERO, "spine": Vector3.ZERO, "chest": Vector3(-0.04, 0, 0), "neck": Vector3(0.04, 0, 0),
	"head": Vector3(0.08, 0, 0),
	"arm0": Vector3(-0.16, 0, 0.44), "elbow0": Vector3(-0.3, 0, 0.08),
	"arm1": Vector3(-0.08, 0, 0.32), "elbow1": Vector3(-0.22, 0, 0.14), "wrist1": Vector3.ZERO,
	"grip": Vector3(-0.28, 0, 0.12),
	"thigh0": Vector3(-0.02, 0, 0.14), "knee0": Vector3(0.03, 0, 0.07),
	"thigh1": Vector3(-0.02, 0, 0.14), "knee1": Vector3(0.03, 0, 0.07),
	# How far the skirt flies out, the length of the saber, whether the feet are on the floor (1) and,
	# off it, how high the hips ride over their rest.
	"flare": 0.0, "saber": 1.0, "plant": 1.0, "lift": 0.0,
}

## Gliding, toes down, the skirt trailing.
const GLIDE := {
	"lean": Vector3(0.07, 0, 0), "plant": 0.0, "lift": 0.16,
	"thigh0": Vector3(-0.16, 0, 0.08), "knee0": Vector3(0.42, 0, 0),
	"thigh1": Vector3(0.14, 0, 0.08), "knee1": Vector3(0.55, 0, 0),
	"arm0": Vector3(-0.22, 0, 0.42), "arm1": Vector3(0.34, 0, 0.42), "elbow1": Vector3(-0.1, 0, 0.1),
	"grip": Vector3(0.1, 0, 0.1), "flare": 0.16,
}

## Saber high behind its head.
const SLASH_BACK := {
	"spine": Vector3(-0.08, 0.2, 0), "chest": Vector3(-0.16, 0.38, 0), "head": Vector3(0.1, -0.4, 0),
	"arm1": Vector3(-2.75, 0, 0.35), "elbow1": Vector3(-0.75, 0, 0.1), "grip": Vector3(-0.35, 0, 0),
	"arm0": Vector3(-0.75, 0, 0.35), "elbow0": Vector3(-0.55, 0, 0),
	"thigh0": Vector3(-0.3, 0, 0.14), "knee0": Vector3(0.5, 0, 0.04),
	"thigh1": Vector3(0.22, 0, 0.14), "knee1": Vector3(0.4, 0, 0.04), "flare": 0.08,
}
## The cut, brought down across the front.
const SLASH_DOWN := {
	"root": Vector3(0, 0, 0.35), "spine": Vector3(0.24, -0.16, 0), "chest": Vector3(0.28, -0.42, 0),
	"head": Vector3(-0.2, 0.35, 0),
	"arm1": Vector3(-0.62, 0, -0.12), "elbow1": Vector3(-0.12, 0, 0), "grip": Vector3(-0.5, 0, 0),
	"arm0": Vector3(0.55, 0, 0.6), "elbow0": Vector3(-0.35, 0, 0),
	"thigh0": Vector3(0.5, 0, 0.12), "knee0": Vector3(0.3, 0, 0),
	"thigh1": Vector3(-0.82, 0, 0.1), "knee1": Vector3(0.95, 0, 0), "flare": 0.24,
}

## Coiled, the saber drawn back level.
const LUNGE_COIL := {
	"spine": Vector3(0.22, 0.14, 0), "chest": Vector3(0.18, 0.3, 0), "head": Vector3(-0.28, -0.3, 0),
	"arm1": Vector3(0.75, 0, 0.3), "elbow1": Vector3(-1.5, 0, 0), "grip": Vector3(-0.85, 0, 0),
	"arm0": Vector3(-1.0, 0, 0.3), "elbow0": Vector3(-0.5, 0, 0),
	"thigh0": Vector3(-0.35, 0, 0.16), "knee0": Vector3(1.35, 0, 0),
	"thigh1": Vector3(-1.05, 0, 0.12), "knee1": Vector3(1.45, 0, 0), "flare": 0.12,
}
## Flying point first.
const LUNGE_RUSH := {
	"lean": Vector3(0.42, 0, 0), "plant": 0.0, "lift": -0.82,
	"spine": Vector3(0.08, 0.06, 0), "chest": Vector3(0.06, 0.12, 0), "head": Vector3(-0.42, -0.14, 0),
	"arm1": Vector3(-2.02, 0, -0.1), "elbow1": Vector3(-0.06, 0, 0), "grip": Vector3(0.02, 0, -0.1),
	"arm0": Vector3(0.85, 0, 0.45), "elbow0": Vector3(-0.2, 0, 0),
	"thigh0": Vector3(0.75, 0, 0.1), "knee0": Vector3(0.75, 0, 0),
	"thigh1": Vector3(-1.5, 0, 0.08), "knee1": Vector3(1.85, 0, 0), "flare": 0.6, "saber": 1.12,
}

## Saber raised over its head.
const WAVE_RAISE := {
	"spine": Vector3(-0.14, 0.1, 0), "chest": Vector3(-0.24, 0.24, 0), "head": Vector3(0.18, -0.2, 0),
	"arm1": Vector3(-3.05, 0, 0.16), "elbow1": Vector3(-0.28, 0, 0), "grip": Vector3(-0.12, 0, 0),
	"arm0": Vector3(-0.9, 0, 0.55), "elbow0": Vector3(-0.4, 0, 0),
	"thigh0": Vector3(-0.1, 0, 0.15), "knee0": Vector3(0.15, 0, 0), "flare": 0.1, "saber": 1.15,
}
## Its point driven into the floor, on one knee.
const WAVE_STRIKE := {
	"spine": Vector3(0.28, -0.05, 0), "chest": Vector3(0.34, -0.24, 0), "head": Vector3(-0.44, 0.18, 0),
	"arm1": Vector3(-0.9, 0, 0.02), "elbow1": Vector3(-0.15, 0, 0), "grip": Vector3(-0.68, 0, 0), "saber": 1.0,
	"arm0": Vector3(0.6, 0, 0.7), "elbow0": Vector3(-0.5, 0, 0),
	"thigh0": Vector3(-1.4, 0, 0.14), "knee0": Vector3(1.6, 0, 0),
	"thigh1": Vector3(0.12, 0, 0.1), "knee1": Vector3(1.55, 0, 0), "flare": 0.3,
}

## Floating, one arm held out to command its orbs.
const COMMAND := {
	"plant": 0.0, "lift": 0.32, "chest": Vector3(-0.14, 0.2, 0), "head": Vector3(-0.06, -0.14, 0),
	"arm1": Vector3(-1.25, 0, 0.85), "elbow1": Vector3(-0.75, 0, 0.1), "grip": Vector3(-0.9, 0, 0.3),
	"arm0": Vector3(0.12, 0, 0.62), "elbow0": Vector3(-0.25, 0, 0),
	"thigh0": Vector3(0.08, 0, 0.06), "knee0": Vector3(0.24, 0, 0),
	"thigh1": Vector3(-0.28, 0, 0.06), "knee1": Vector3(0.75, 0, 0), "flare": 0.34,
}

## Buster level, the body turned behind it.
const AIM := {
	"spine": Vector3(0.05, 0.05, 0), "chest": Vector3(0.04, 0.12, 0), "head": Vector3(-0.04, -0.12, 0),
	"arm0": Vector3(-1.66, 0, 0.0), "elbow0": Vector3.ZERO,
	"arm1": Vector3(0.45, 0, 0.5), "elbow1": Vector3(-0.35, 0, 0.1), "grip": Vector3(0.0, 0, 0.2),
	"thigh0": Vector3(0.34, 0, 0.14), "knee0": Vector3(0.26, 0, 0),
	"thigh1": Vector3(-0.48, 0, 0.12), "knee1": Vector3(0.58, 0, 0), "flare": 0.1,
}

## Floating with its chest thrown forward and its arms back, for the cannon of the gem.
const OPEN := {
	"plant": 0.0, "lift": 0.38, "spine": Vector3(-0.12, 0, 0), "chest": Vector3(-0.22, 0, 0),
	"neck": Vector3(0.12, 0, 0), "head": Vector3(0.2, 0, 0),
	"arm0": Vector3(0.5, 0, 1.15), "elbow0": Vector3(-0.35, 0, 0.2),
	"arm1": Vector3(0.5, 0, 1.15), "elbow1": Vector3(-0.35, 0, 0.2), "grip": Vector3(0.2, 0, 0.3),
	"thigh0": Vector3(0.1, 0, 0.04), "knee0": Vector3(0.16, 0, 0),
	"thigh1": Vector3(-0.06, 0, 0.04), "knee1": Vector3(0.44, 0, 0), "flare": 0.55,
}

## Hand back at its hip, the point forward, about to thrust.
const THRUST_BACK := {
	"spine": Vector3(0.1, 0.22, 0), "chest": Vector3(0.1, 0.46, 0), "head": Vector3(-0.1, -0.5, 0),
	"arm1": Vector3(0.7, 0, 0.22), "elbow1": Vector3(-1.75, 0, 0), "grip": Vector3(-0.52, 0, 0),
	"arm0": Vector3(-1.15, 0, 0.3), "elbow0": Vector3(-0.35, 0, 0),
	"thigh0": Vector3(-0.5, 0, 0.14), "knee0": Vector3(0.85, 0, 0),
	"thigh1": Vector3(0.25, 0, 0.14), "knee1": Vector3(0.55, 0, 0), "flare": 0.18,
}
const THRUST := {
	"root": Vector3(0, 0, 0.45), "spine": Vector3(0.18, 0.06, 0), "chest": Vector3(0.14, 0.12, 0),
	"head": Vector3(-0.28, -0.14, 0),
	"arm1": Vector3(-1.8, 0, -0.1), "elbow1": Vector3(-0.02, 0, 0), "grip": Vector3(0.02, 0, -0.1),
	"arm0": Vector3(0.75, 0, 0.55), "elbow0": Vector3(-0.3, 0, 0),
	"thigh0": Vector3(0.9, 0, 0.1), "knee0": Vector3(0.35, 0, 0),
	"thigh1": Vector3(-1.5, 0, 0.1), "knee1": Vector3(1.9, 0, 0), "flare": 0.4, "saber": 1.18,
}

## Struck to the core: thrown back.
const REEL := {
	"spine": Vector3(-0.3, 0.1, 0.08), "chest": Vector3(-0.38, 0.12, 0.1), "neck": Vector3(-0.2, 0, 0),
	"head": Vector3(-0.35, 0.2, 0.18),
	"arm0": Vector3(-0.5, 0, 0.8), "elbow0": Vector3(-0.9, 0, 0),
	"arm1": Vector3(-0.7, 0, 0.9), "elbow1": Vector3(-1.1, 0, 0), "grip": Vector3(0.4, 0, 0.5),
	"thigh0": Vector3(-0.42, 0, 0.12), "knee0": Vector3(0.8, 0, 0),
	"thigh1": Vector3(0.18, 0, 0.14), "knee1": Vector3(0.6, 0, 0), "flare": 0.2, "saber": 0.7,
}
## Lifted off the floor and arched by what is breaking out of it.
const RAPTURE := {
	"plant": 0.0, "lift": 0.75, "spine": Vector3(-0.28, 0, 0), "chest": Vector3(-0.42, 0, 0),
	"neck": Vector3(-0.22, 0, 0), "head": Vector3(-0.42, 0, 0),
	"arm0": Vector3(0.1, 0, 1.45), "elbow0": Vector3(-0.15, 0, 0.25),
	"arm1": Vector3(0.1, 0, 1.45), "elbow1": Vector3(-0.15, 0, 0.25), "grip": Vector3(0, 0, 0.35),
	"thigh0": Vector3(-0.1, 0, 0.1), "knee0": Vector3(0.65, 0, 0),
	"thigh1": Vector3(0.28, 0, 0.06), "knee1": Vector3(0.35, 0, 0), "flare": 0.75, "saber": 0.0,
}


static func stance() -> Dictionary:
	return STANCE.duplicate()


## `from` taken `weight` of the way to the key pose `to`.
static func mix(from: Dictionary, to: Dictionary, weight: float) -> Dictionary:
	if weight <= 0.0:
		return from
	var result := from.duplicate()
	for key: String in to:
		result[key] = lerp(from[key], to[key], weight)
	return result
