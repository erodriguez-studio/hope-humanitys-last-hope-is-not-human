class_name ChorusFinalAttacks
## The poses of its seven attacks, each a windup that warns and the blow.

## Seconds of the ghost thrust's windup it takes to fade out and to come back.
const FADE_OUT := 0.28
const FADE_IN := 0.2


static func pose(boss: ChorusFinalVisual, frame: Dictionary) -> Dictionary:
	var t := boss.time
	var windup := boss.windup()
	var wind := boss.wind()
	var act := boss.act()
	var profile := ChorusFinalPoses.mix
	var attack: ChorusFinalVisual.Attack = boss.attack as ChorusFinalVisual.Attack
	if attack != ChorusFinalVisual.Attack.CANNON and attack != ChorusFinalVisual.Attack.ORBS:
		boss.yaw = lerpf(ChorusFinalVisual.YAW, ChorusFinalAnimator.PROFILE, wind)
	match attack:
		ChorusFinalVisual.Attack.SLASH:
			frame = profile.call(frame, ChorusFinalPoses.SLASH_BACK, wind)
			frame = profile.call(frame, ChorusFinalPoses.SLASH_DOWN, act)
		ChorusFinalVisual.Attack.LUNGE:
			frame = profile.call(frame, ChorusFinalPoses.LUNGE_COIL, wind)
			frame = profile.call(frame, ChorusFinalPoses.LUNGE_RUSH, act)
		ChorusFinalVisual.Attack.WAVE:
			frame = profile.call(frame, ChorusFinalPoses.WAVE_RAISE, wind)
			frame = profile.call(frame, ChorusFinalPoses.WAVE_STRIKE, act)
		ChorusFinalVisual.Attack.ORBS:
			frame = profile.call(frame, ChorusFinalPoses.COMMAND, wind)
		ChorusFinalVisual.Attack.BUSTER:
			frame = profile.call(frame, ChorusFinalPoses.AIM, wind)
			_aim(boss, frame, wind)
		ChorusFinalVisual.Attack.CANNON:
			boss.yaw = lerpf(ChorusFinalVisual.YAW, 0.0, wind)
			frame = profile.call(frame, ChorusFinalPoses.OPEN, wind)
			if boss.striking():
				frame["chest"] += Vector3(sin(t * 47.0) * 0.012, 0, sin(t * 39.0) * 0.008)
		ChorusFinalVisual.Attack.GHOST:
			# It is gone for most of the warning and comes back with the blade drawn.
			var out := smoothstep(0.0, FADE_OUT, t)
			var back := smoothstep(windup - FADE_IN - 0.25, windup - 0.25, t)
			boss.gone = out * (1.0 - back)
			frame = profile.call(frame, ChorusFinalPoses.THRUST_BACK, wind)
			frame = profile.call(frame, ChorusFinalPoses.THRUST, act)
	return frame


## The buster turned to where it aims, kicking with each shot.
static func _aim(boss: ChorusFinalVisual, frame: Dictionary, wind: float) -> void:
	var angle := atan2(boss.aim.y, absf(boss.aim.x))
	frame["arm0"] += Vector3(-angle * wind, 0, 0)
	var kick := 0.0
	for index in boss.strikes:
		var since := boss.time - boss.windup() - index * boss.timing("interval")
		kick = maxf(kick, smoothstep(0.0, 0.04, since) * (1.0 - smoothstep(0.04, 0.3, since)))
	frame["arm0"] += Vector3(-kick * 0.1, 0, 0)
	frame["elbow0"] += Vector3(-kick * 0.12, 0, 0)
	frame["chest"] += Vector3(-kick * 0.12, 0, 0)
	frame["root"] += Vector3(0, 0, -kick * 0.16)
