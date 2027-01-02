extends Node3D
## Plays every boss fight of stages 01-11 without a player at the controls: forces each attack
## with Hope standing still, fires shots from the floor at each boss and destroys it. Fails
## on a shot that cannot reach a boss, an attack that never ends or never threatens Hope, or a boss that
## does not go down. A unit id after `--` runs only that one.

const WIDTH := 20.0
const ROOF := 6.0
## Longest an attack may take, in physics frames.
const LIMIT := 900
## Where Hope stands for each attack, along the arena; and once more right by the boss, for what only
## reaches up close.
const STANDS: Array[float] = [6.0, 13.0]
const NEAR := 2.2

var _failures: PackedStringArray = []
var _player: Player
var _boss: Boss


func _ready() -> void:
	_add_solid(Rect2(-1, 0, WIDTH + 2.0, 2.0))
	_add_solid(Rect2(-2, 30, 2, 30))
	_add_solid(Rect2(WIDTH, 30, 2, 30))
	# Framed as a stage frames its arena on a 16:9 screen, so a round leaves it where it would in play.
	# The headless viewport is square: the width is what is held.
	var camera := Camera3D.new()
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(ConfigService.camera.fov) / 2.0) * 16.0 / 9.0))
	add_child(camera)
	camera.make_current()
	_player = Player.new()
	add_child(_player)
	var only := OS.get_cmdline_user_args()
	for stage in range(1, 12):
		var unit: String = BossCatalog.unit_of("%02d" % stage)["unit"]
		# BULWARK has its own fight and tests.
		if unit == "bulwark" or (not only.is_empty() and unit != only[0]):
			continue
		await _fight(unit)
	for failure in _failures:
		print("FAIL: ", failure)
	print("boss fights: %s" % ("OK" if _failures.is_empty() else "%d failures" % _failures.size()))
	get_tree().quit(1 if _failures.size() > 0 else 0)


func _fight(unit: String) -> void:
	await _spawn(unit)
	var fight := _boss as BossFight
	var names := fight.look().attack_names()
	var report: PackedStringArray = []
	for attack in names.size():
		var harm := 0
		var frames := 0
		for stand: float in STANDS + [INF]:
			var result := await _play(fight, attack, stand)
			harm += result.x
			frames = maxi(frames, result.y)
		report.append("%s %d/%.1fs" % [names[attack], harm, frames / 60.0])
		# CHORUS's holograms each keep to their own path: some are meant to pass by.
		if harm == 0 and unit != "chorus":
			_failures.append("%s: %s never touched Hope standing still" % [unit, names[attack]])
	var hits := await _shoot(fight)
	if hits <= 0.0:
		_failures.append("%s: shots from the floor do no damage" % unit)
	var down := [false]
	fight.defeated.connect(func() -> void: down[0] = true)
	fight.take_damage(10000.0)
	await _frames(int(fight.visual.definition.death_time * 60.0) + 60)
	if not down[0]:
		_failures.append("%s: never defeated" % unit)
	print("%-11s shot %.0f | %s" % [unit, hits, " | ".join(report)])
	_boss.queue_free()
	await _frames(2)


func _spawn(unit: String) -> void:
	var values := BossStats.load_for(unit).values
	var rise: float = values.get("arena_camera_rise", 0.0)
	var framing := ConfigService.camera
	get_viewport().get_camera_3d().position = Vector3(WIDTH / 2.0, framing.height_offset + rise,
		framing.arena_distance(WIDTH, CameraDefinition.ARENA_ASPECT, values.get("arena_camera_distance", 0.0)))
	_player.respawn(Vector3(4, 0, 0))
	_player.heal_full()
	_boss = BossCatalog.create(unit)
	_boss.target = _player
	_boss.arena_left = 0.0
	_boss.arena_right = WIDTH
	_boss.ceiling = ROOF
	_boss.position = Vector3(WIDTH - 4.0, 0, 0)
	add_child(_boss)
	_boss.visual.facing = -1.0
	_boss.active = true
	(_boss as BossFight)._cooldown = 1000.0
	await _frames(5)


## Runs one attack with Hope put at `stand`: the health it took from her and the frames it lasted.
func _play(fight: BossFight, attack: int, stand: float) -> Vector2i:
	# Whatever the last one left behind goes first.
	for node: Variant in fight._hazards:
		if is_instance_valid(node):
			node.queue_free()
	fight._hazards.clear()
	if not is_finite(stand):
		stand = fight.position.x - NEAR if fight.position.x > WIDTH / 2.0 else fight.position.x + NEAR
	_player.respawn(Vector3(stand, 0.05, 0))
	_player.heal_full()
	_player._safe_left = 0.0
	_player._owed = 0.0
	await _frames(10)
	var before := _player.health
	var taken := 0
	var frames := 0
	fight._cooldown = 1000.0
	var spot := fight._stand(attack)
	if spot != Vector3.INF and spot.distance_to(fight.position) > 0.6:
		fight._go(spot, attack)
	else:
		fight._begin(attack)
	var settle := 0
	while frames < LIMIT:
		await get_tree().physics_frame
		frames += 1
		# Only the attack asked for; it would pick the next one by itself.
		fight._cooldown = 1000.0
		if _player.health < before:
			taken += before - _player.health
			_player.heal_full()
		before = _player.health
		if not fight._attacking and not fight._travelling:
			settle += 1
			# What it left in the arena finishes its work.
			if settle > 150:
				break
	if frames >= LIMIT:
		_failures.append("%s: attack %d never ended" % [fight.look().kind(), attack])
	fight._cooldown = 1000.0
	return Vector2i(taken, frames - settle)


## Fires normal and charged shots along the floor at the resting boss; the health they took.
func _shoot(fight: BossFight) -> float:
	for node: Variant in fight._hazards:
		if is_instance_valid(node):
			node.queue_free()
	fight._hazards.clear()
	fight.health = fight.visual.definition.health
	fight.position = Vector3(WIDTH - 5.0, 0, 0)
	_player.invulnerable = true
	_player.respawn(Vector3(6.0, 0.05, 0))
	_player.facing = 1.0
	await _frames(30)
	var before := fight.health
	# A tap, then a held charge let go.
	for held: int in [2, 2, 170]:
		Input.action_press("move_right")
		await _frames(1)
		Input.action_release("move_right")
		_player.respawn(Vector3(6.0, 0.05, 0))
		Input.action_press("shoot")
		await _frames(held)
		Input.action_release("shoot")
		await _frames(60)
		fight.position = Vector3(WIDTH - 5.0, 0, 0)
	_player.invulnerable = false
	return before - fight.health


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


## `rect` by its top left corner, as the stage blocks are.
func _add_solid(rect: Rect2) -> void:
	var body := StaticBody3D.new()
	body.position = Vector3(rect.position.x + rect.size.x / 2.0, rect.position.y - rect.size.y / 2.0, 0.0)
	var shape := BoxShape3D.new()
	shape.size = Vector3(rect.size.x, rect.size.y, 3.0)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
