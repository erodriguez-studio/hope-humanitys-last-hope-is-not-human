class_name WardenVisual
extends EnemyVisual
## The Warden: a slow combat mech with a rotary machine gun to keep its distance and a flamethrower
## for when Hope closes in. Faces +Z.

## Seconds between the hits of the flame.
const FLAME_TICK := 0.2

enum Attack { BURST, FLAME }

## Into DEATH, when its legs have given way and it blows apart.
const BLAST_AT := 2.4
## Smoke bursting out of it as it goes down: when, and where on the model.
const BURSTS: Array[Vector4] = [Vector4(0.05, 0.0, 1.8, 0.5), Vector4(0.9, -0.5, 0.6, 0.6), Vector4(1.7, 0.4, 1.3, 0.7),
	Vector4(2.1, -0.2, 1.6, 0.8)]

## Set before playing ATTACK.
var attack := Attack.BURST
var rig: WardenRig
## Holds the whole rig.
var body: Node3D
var effects: WardenEffects
var _wreck: EnemyWreck
var _sound := WardenSound.new()
var _heard := State.IDLE
var _footfall := 0
var _burst := 0


func _ready() -> void:
	definition = ConfigService.warden
	palette = EnemyPalette.new("warden")
	body = Node3D.new()
	add_child(body)
	rig = WardenRig.new(body)
	WardenModel.build(rig, palette)
	effects = WardenEffects.new(rig)
	add_child(_sound)
	_pose(0.0)


## Where the rounds leave from, in the world.
func gun_mouth() -> Vector3:
	return rig.arms[1].global_transform * WardenModel.GUN_MOUTH


## Where the jet of fire leaves from, in the world.
func nozzle() -> Vector3:
	return rig.arms[0].global_transform * WardenModel.FLAME_MOUTH


## A shot glancing off the armor.
func clang() -> void:
	_sound.play("ricochet")


func strike_times() -> PackedFloat32Array:
	var values := ConfigService.warden
	if attack == Attack.FLAME:
		var hits := PackedFloat32Array()
		for index in ceili(values.flame_time / FLAME_TICK):
			hits.append(values.flame_windup + index * FLAME_TICK)
		return hits
	var rounds := PackedFloat32Array()
	for index in int(values.burst_rounds):
		rounds.append(values.burst_windup + values.burst_time * index / values.burst_rounds)
	return rounds


func attack_time() -> float:
	var values := ConfigService.warden
	if attack == Attack.FLAME:
		return values.flame_windup + values.flame_time + values.flame_recover
	return values.burst_windup + values.burst_time + values.burst_recover


## The flame's strikes only hurt; each round of the burst is a shot.
func _strike() -> void:
	if attack != Attack.BURST:
		return
	var values := ConfigService.warden
	_sound.play("shot")
	EnemyShot.fire(get_parent(), gun_mouth(), aim, values.shot_speed, values.shot_radius, values.shot_damage,
		ConfigService.enemy_palette["warden_accent"], 0.55)


func _start_death() -> void:
	_sound.stop("flame")
	_sound.stop("spin")
	_sound.play("collapse")


func _end_death() -> void:
	_burst = 0
	if _wreck == null:
		return
	_wreck.restore()
	_wreck = null
	effects.attach()


func _pose(_delta: float) -> void:
	_listen()
	while state == State.DEATH and _burst < BURSTS.size() and time >= BURSTS[_burst].x:
		var at := BURSTS[_burst]
		effect.puff(Vector3(at.y, at.z, 0.3), at.w)
		_burst += 1
	if state == State.DEATH and time >= BLAST_AT and _wreck == null:
		effects.detach()
		_wreck = EnemyWreck.new(self, body)
		effect.explode(Vector3(0, 1.4, 0), 1.8, palette.armor)
		effect.boom()
	if _wreck == null:
		WardenAnimator.pose(self)
	else:
		_wreck.pose(time - BLAST_AT, definition.death_time + definition.smoke_time - BLAST_AT)
		palette.set_alert(0.0)
		palette.set_power(0.0)


## The barrels spinning up, the flame swelling with its windup, and each step.
func _listen() -> void:
	var values := ConfigService.warden
	if state != _heard:
		if state == State.ATTACK and attack == Attack.BURST:
			_sound.play("spin")
		elif _heard == State.ATTACK:
			_sound.stop("spin")
		_heard = state
		_footfall = 0
	var flame := 0.0
	if state == State.ATTACK and attack == Attack.FLAME:
		var burning := time - values.flame_windup
		if burning < 0.0:
			flame = 0.25 * time / values.flame_windup
		else:
			flame = 1.0 - smoothstep(values.flame_time, values.flame_time + 0.25, burning)
	_sound.hold("flame", flame)
	if state != State.MOVE:
		return
	# Matches the walk cycle of the animator: two steps each.
	var footfall := floori(time * values.move_speed * 1.2 + 0.2)
	if footfall != _footfall:
		_footfall = footfall
		_sound.play("step")


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and effects != null:
		effects.release()
