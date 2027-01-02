class_name WatcherAnimator
## Poses of the watcher: floating, leaning in flight, charging and firing, recoil and falling.

## Yaw toward the side Hope is on: three quarters, so the eye stays readable.
const TURN := 0.85
## How fast it swings round to face her and to tilt its eye.
const TRACK_RATE := 9.0
## The end of the windup, when the charge is heard.
const FLARE_TIME := 0.18


static func pose(watcher: WatcherVisual, delta: float) -> void:
	var values := ConfigService.watcher
	var t := watcher.time
	var state := watcher.state
	var charge := 0.0
	var firing := false
	# The energy let go as the beam starts, from 1 to 0.
	var burst := 0.0
	if state == EnemyVisual.State.ATTACK:
		firing = t >= values.aim_windup and t < values.aim_windup + values.laser_time
		if firing:
			charge = 1.0
			burst = maxf(0.0, 1.0 - (t - values.aim_windup) / 0.12)
		elif t < values.aim_windup:
			# Lit from the start of the windup and brighter until the shot.
			charge = lerpf(0.45, 1.0, t / values.aim_windup)
	var hit := watcher.flinch()
	var fall := watcher.collapse()
	var bob := sin(t * TAU * values.bob_frequency) * values.bob_amplitude * (1.0 - fall)
	var lean := -watcher.heading * 0.25 if state == EnemyVisual.State.MOVE else 0.0
	var recoil := -watcher.aim.normalized() * (0.07 if firing else 0.0)

	var drop := (values.hover_height - WatcherModel.RADIUS) * fall * fall
	watcher.body.position = Vector3(recoil.x - watcher.heading * hit * 0.15, bob + recoil.y - drop, 0)
	var blend := 1.0 - exp(-TRACK_RATE * delta) if delta > 0.0 else 1.0
	watcher.yaw = lerp_angle(watcher.yaw, watcher.facing * TURN, blend)
	watcher.pitch = lerp_angle(watcher.pitch, -asin(clampf(watcher.aim.normalized().y, -1.0, 1.0)), blend)
	# Turned here, not on the whole visual, so its drift and fall stay on the play plane.
	watcher.body.basis = Basis(Vector3.BACK, lean + sin(t * 40.0) * hit * 0.3 + fall * 4.0) \
		* Basis(Vector3.UP, watcher.yaw) * Basis(Vector3.RIGHT, watcher.pitch)
	for index in watcher.arms.size():
		var side := -1.0 if index < 2 else 1.0
		var flutter := sin(t * (9.0 if state == EnemyVisual.State.MOVE else 3.0) + index) * 0.05
		watcher.arms[index].rotation.z = side * (flutter + charge * 0.3 + hit * 0.25 - fall * 0.6)
	watcher.laser.update(watcher.muzzle.global_position, watcher.aim, charge, firing, t, burst)
	watcher.palette.set_alert(charge)
	watcher.palette.set_power(1.0 - fall if hit <= 0.0 else 0.3 + absf(sin(t * 50.0)))
