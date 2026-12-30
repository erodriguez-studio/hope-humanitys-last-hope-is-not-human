class_name ChargeEffect
extends Node3D
## The orb fills at the muzzle. A pair of light traces runs along the cannon arm.

const ORB_GAP := 0.13

var visual: HopeVisual
var play_sound := true
var _orb := ChargeOrb.new()
var _arm: Array[MeshInstance3D] = []
var _scan := ShaderMaterial.new()
var _light := OmniLight3D.new()
## The energy gathering: it builds until full, repeats there and stops on release.
var _hum := AudioStreamPlayer.new()
var _scanning := false


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_scan.shader = preload("res://src/player/weapon/effects/arm_scan.gdshader")
	_arm.assign(visual.shoulder.find_children("*", "MeshInstance3D", true, false))
	add_child(_orb)
	_light.omni_range = 2.2
	add_child(_light)
	var loop := preload("res://src/player/audio/charge/charge_loop.wav").duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_begin = int(ConfigService.charge_sound_rise_time * loop.mix_rate)
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	_hum.stream = loop
	# The build up ends as the charge fills, whatever its duration.
	_hum.pitch_scale = ConfigService.charge_sound_rise_time / (ConfigService.shots[2].charge_time - ConfigService.animation.charge_delay)
	add_child(_hum)
	reset()


func reset() -> void:
	_hum.stop()
	_set_scan(false)
	_orb.visible = false
	_light.visible = false
	visual.set_charge_glow(0.0)
	visual.set_tremor(0.0)


## Called after the arm has been posed, in gameplay and in the model viewer.
func animate(charge: float, delta: float) -> void:
	if charge < ConfigService.animation.charge_delay:
		return
	var full_time := ConfigService.shots[2].charge_time
	var grown := clampf(charge / full_time, 0.0, 1.0)
	var color := ConfigService.charge_colors.sample(grown)
	var swell := clampf(inverse_lerp(ConfigService.animation.charge_delay, full_time, charge), 0.0, 1.0)
	_hum.volume_db = ConfigService.charge_sound_db + lerpf(ConfigService.charge_sound_start_db, 0.0, swell)
	if not _hum.playing and play_sound and AudioServer.get_driver_name() != "Dummy":
		_hum.play()
	var muzzle := to_local(visual.muzzle.global_position)
	visual.set_charge_glow(grown * 3.0)
	# The orb is placed at the muzzle each tick, so it follows the shake.
	visual.set_tremor(grown)
	_orb.visible = true
	_orb.position = muzzle + Vector3(visual.aim_direction() * ORB_GAP, 0, 0)
	_orb.animate(grown, color, delta)
	_light.visible = true
	_light.light_color = color
	_light.position = _orb.position + Vector3.BACK * 0.3
	_light.light_energy = lerpf(0.4, 1.8, grown)
	_scan_arm(charge - ConfigService.shots[1].charge_time, color, grown)


func _scan_arm(elapsed: float, color: Color, grown: float) -> void:
	_set_scan(true)
	var shoulder := visual.shoulder.global_position
	var arm := visual.muzzle.global_position - shoulder
	var phase := fposmod(maxf(elapsed, 0.0) / ConfigService.animation.scan_period, 1.0)
	_scan.set_shader_parameter("wash", ConfigService.animation.arm_tint * grown)
	_scan.set_shader_parameter("tint", color)
	_scan.set_shader_parameter("shoulder", shoulder)
	_scan.set_shader_parameter("axis", arm.normalized())
	_scan.set_shader_parameter("front", lerpf(-0.14, arm.length() + 0.25, phase) if elapsed >= 0.0 else -1.0)


func _set_scan(shown: bool) -> void:
	if shown == _scanning:
		return
	_scanning = shown
	for mesh in _arm:
		mesh.material_overlay = _scan if shown else null
