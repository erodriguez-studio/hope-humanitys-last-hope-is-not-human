class_name ChorusFinalStandIns
extends Node3D
## What its body draws as it attacks: the arc of its cut, the streak of its thrust and the copies it
## leaves behind. Outside a fight, where no hazard shows them, also its wave, rays, rounds and cannon.

const ORB_LASTS := 0.22

var _arc: MeshInstance3D
var _streak: MeshInstance3D
var _wave: Node3D
var _rays: Array[MeshInstance3D] = []
var _bolt: Node3D
var _cannon: MeshInstance3D
## The shell that turns everything away while the cannon on its chest is out.
var _shield: MeshInstance3D
var _last := 0.0


func _init(color: Color) -> void:
	_arc = ChorusFinalShapes.crescent(color, 1.85, 0.42, -0.85, 1.75)
	add_child(_arc)
	_streak = ChorusFinalShapes.tube(self, color, 0.35)
	_wave = ChorusFinalShapes.wave(color)
	add_child(_wave)
	for index in ChorusFinalOrbs.COUNT:
		_rays.append(ChorusFinalShapes.tube(self, color, 0.35))
	_bolt = ChorusFinalShapes.bolt(color)
	add_child(_bolt)
	_cannon = ChorusFinalShapes.tube(self, color, 0.45)
	_shield = Shapes.sphere(self, 1.0, Vector3.ZERO, CelMaterials.hologram(color, 0.4))
	_shield.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func pose(boss: ChorusFinalVisual) -> void:
	# Everything is laid out along the stage, whichever way the body is turned.
	rotation.y = -boss.rotation.y
	var t := boss.time
	var before := _last if t >= _last else 0.0
	_last = t
	var attacking := boss.state == EnemyVisual.State.ATTACK
	var windup := boss.windup()
	var since := t - windup
	var attack := boss.attack if attacking else -1
	var facing := boss.facing
	_arc.visible = attack == ChorusFinalVisual.Attack.SLASH and since > -0.02 and since < 0.22
	if _arc.visible:
		var share := clampf((since + 0.02) / 0.1, 0.0, 1.0)
		_arc.position = Vector3(facing * 0.5, 1.65, 0.35)
		_arc.scale = Vector3(facing, 1.0, 1.0) * lerpf(0.85, 1.05, share)
		_arc.transparency = smoothstep(0.06, 0.22, since)
	_shield.visible = attack == ChorusFinalVisual.Attack.CANNON and t > 0.2 and t < boss.length() - 0.45
	if _shield.visible:
		_shield.position = Vector3(0, 1.85, 0)
		_shield.scale = Vector3(1.2, 2.0, 0.9) * (1.0 + sin(t * 9.0) * 0.02) * smoothstep(0.2, 0.55, t)
	_streak.visible = attack == ChorusFinalVisual.Attack.GHOST and since > -0.02 and since < 0.25
	if _streak.visible:
		var grip := to_local(boss.j["grip"].global_position)
		var reach := smoothstep(-0.02, 0.07, since)
		ChorusFinalShapes.lay(_streak, grip, grip + Vector3(facing * (0.5 + reach * 2.6), 0, 0), 0.16 * (1.0 - since / 0.25))
	_echo(boss, attack, before, t)
	var shown := attacking and not boss.fighting
	_wave.visible = shown and attack == ChorusFinalVisual.Attack.WAVE and since > 0.0 and since < 0.8
	if _wave.visible:
		var size := 0.7 + since * 1.8
		_wave.position = Vector3(facing * (1.4 + since * 5.0), 0, 0)
		_wave.scale = Vector3(facing * size, size, size)
	for index in _rays.size():
		var age := since - index * boss.timing("interval") if attack == ChorusFinalVisual.Attack.ORBS else -1.0
		_rays[index].visible = shown and age > -0.25 and age < ORB_LASTS
		if _rays[index].visible:
			var from := to_local(boss.j["orb%d" % index].global_position)
			var to := Vector3(facing * (3.4 + index * 0.3), 0.6 + index * 0.35, 0.2)
			# A thin line shows where it will go before it fires.
			ChorusFinalShapes.lay(_rays[index], from, to, 0.16 if age >= 0.0 else 0.02)
	var shot := attack == ChorusFinalVisual.Attack.BUSTER and since >= 0.0
	var age := fposmod(since, boss.timing("interval")) if shot else -1.0
	_bolt.visible = shown and shot and since < boss.strikes * boss.timing("interval") and age < 0.45
	if _bolt.visible:
		_bolt.position = to_local(boss.j["muzzle"].global_position) + Vector3(facing * (0.25 + age * 11.0), 0, 0)
		_bolt.scale = Vector3(facing, 1, 1)
	_cannon.visible = shown and attack == ChorusFinalVisual.Attack.CANNON and since > -0.35 and t < boss.length() - 0.6
	if _cannon.visible:
		var from := to_local(boss.j["gem"].global_position)
		# Straight up while it warns, then once round like the hand of a clock.
		var angle := PI / 2.0 - facing * TAU * clampf(since / maxf(boss.length() - 1.0 - windup, 0.1), 0.0, 1.0)
		var to := from + Vector3(cos(angle), sin(angle), 0) * 5.0
		ChorusFinalShapes.lay(_cannon, from, to, 0.24 if since >= 0.0 else 0.03)


## Copies left where it vanishes and along its rush.
func _echo(boss: ChorusFinalVisual, attack: int, before: float, now: float) -> void:
	var color := boss.tone("energy")
	if attack == ChorusFinalVisual.Attack.GHOST and before < 0.06 and now >= 0.06:
		boss.echoes.leave(boss.j["root"], color, 0.55)
	# A fight leaves them along its rush; shown standing still, they are set back so they do not cover it.
	if (attack == ChorusFinalVisual.Attack.LUNGE and not boss.fighting and now > boss.windup()
			and now < boss.length() - 0.45 and floorf(before / 0.07) != floorf(now / 0.07)):
		boss.echoes.leave(boss.j["root"], color, 0.22, Vector3(-boss.facing * 0.75, 0, 0))
