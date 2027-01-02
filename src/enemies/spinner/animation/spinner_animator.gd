class_name SpinnerAnimator
## Poses of the spinner: floating, spinning up, dashing, settling and falling.

## Turn of the blades, in radians per second. Faster than this they seem to stand still or run back.
const IDLE_SPIN := 10.0
const DASH_SPIN := 22.0
## How far it draws back while spinning up.
const DRAW_BACK := 0.22


static func pose(spinner: SpinnerVisual, delta: float) -> void:
	var values := ConfigService.spinner
	var t := spinner.time
	var charge := 0.0
	var dashing := false
	var recoil := 0.0
	var shake := 0.0
	# The wobble it is left with when the dash stops.
	var settle := 0.0
	if spinner.state == EnemyVisual.State.ATTACK:
		var rest := t - values.attack_windup - spinner.dash_time
		if t < values.attack_windup:
			charge = t / values.attack_windup
			recoil = sin(charge * PI * 0.5) * DRAW_BACK
			# Shudders as the blades come up to speed.
			shake = sin(t * 70.0) * 0.015 * charge
		elif rest < 0.0:
			charge = 1.0
			dashing = true
		else:
			charge = maxf(0.0, 1.0 - rest / values.attack_recover)
			settle = sin(rest * 26.0) * exp(-rest * 8.0) * 0.28
	var hit := spinner.flinch()
	var fall := spinner.collapse()
	var bob := 0.0 if dashing else sin(t * TAU * values.bob_frequency) * values.bob_amplitude * (1.0 - fall)
	var back := -spinner.aim.normalized() * recoil
	spinner.body.position = Vector3(back.x - spinner.heading * hit * 0.15 + shake,
		back.y + bob - spinner.drop * fall * fall, 0)
	var lean := -spinner.aim.angle_to(Vector2(spinner.facing, 0)) - spinner.heading * 0.2 if dashing else 0.0
	spinner.body.basis = Basis(Vector3.BACK, lean + settle * spinner.heading + sin(t * 40.0) * hit * 0.3 + fall * 3.0) \
		* Basis(Vector3.UP, spinner.heading * 0.35)
	# The wheel sways like a gyroscope and tips into the dash.
	var sway := (1.0 - fall) * (1.0 - charge)
	spinner.parts.mount.rotation = Vector3(SpinnerModel.TILT + sin(t * 2.3) * 0.05 * sway + charge * 0.1, 0.0,
		sin(t * 1.7) * 0.06 * sway - (spinner.heading * 0.14 if dashing else 0.0) + settle * 0.5)
	# The root brings the blades up early, so they are already fast while it aims.
	var speed := lerpf(IDLE_SPIN, DASH_SPIN, sqrt(charge)) * (1.0 - fall)
	spinner.parts.rotor.rotation.y = wrapf(spinner.parts.rotor.rotation.y - speed * delta, -PI, PI)
	spinner.charge = charge
	spinner.effects.update(spinner, charge)
	spinner.palette.set_alert(charge)
	spinner.palette.set_power(1.0 - fall if hit <= 0.0 else 0.3 + absf(sin(t * 50.0)))
