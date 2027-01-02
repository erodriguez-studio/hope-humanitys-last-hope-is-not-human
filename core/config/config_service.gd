extends Node
## Autoload. Loads and validates the CSV configuration once during startup.

const ThrownDefinition := preload("res://src/player/hit/thrown/thrown_definition.gd")

var player: PlayerDefinition
## Sorted by charge level.
var shots: Array[ShotDefinition] = []
## Color of the charge from empty to full, evenly spaced in file order.
var charge_colors := Gradient.new()
## Colors of Hope's model, by id.
var palette := {}
var animation: AnimationDefinition
var dust: DustDefinition
var thrusters: ThrusterDefinition
var victory: VictoryDefinition
## How she takes a throw.
var thrown := ThrownDefinition.new()
var footsteps: FootstepDefinition
var dash_sound_db: float
var charge_sound_db: float
## By shot id.
var shot_sound_db := {}
## Volume of the charge sound as it starts; it swells until the charge is full.
var charge_sound_start_db: float
## Seconds of the file that build up before the part that repeats.
var charge_sound_rise_time: float
var camera: CameraDefinition
var free_camera: FreeCameraDefinition
## Decorations of Stage 00.
var stage_00_props: Array[PropDefinition] = []
var stage_00_scenery: SceneryLook
## Posters by id: billboards by their decoration id, plus the ones on the metro wall.
var stage_00_posters := {}
## In stage order.
var stage_00_floor: Array[FloorDefinition] = []
var stage_00_ceiling: Array[CeilingDefinition] = []
var stage_00_walls: Array[WallDefinition] = []
var stage_00_boss: BossDefinition
var stage_00_atmosphere: AtmosphereDefinition
## Levels and fade times of the stage and boss tracks, by key.
var stage_00_music := {}
var title_music_db: float
## In stage order.
var stage_00_backgrounds: Array[BackgroundDefinition] = []
var stage_00_intro: IntroDefinition
var stage_00_pause: PauseStageDefinition
## Seconds of the way out of a cleared stage: `delay` and `fade_time`.
var stage_00_exit := {}
## In the order of the stage select.
var missions: Array[MissionDefinition] = []
## Scenes the debug menu can switch to: id, name and scene.
var debug_stages: Array[Dictionary] = []
## In the order of the pause menu.
var chips: Array[ChipDefinition] = []
## In stage order.
var stage_00_checkpoints: Array[CheckpointDefinition] = []
## Colors of the enemy models, by id.
var enemy_palette := {}
## How far above Hope's feet enemies and bosses aim: her upper chest.
var enemy_aim_height: float
## Seconds an enemy and a boss take to swing round to their other side.
var enemy_turn_time: float
var boss_turn_time: float
## Surfaces of the lit materials by material kind, and their wear by family.
var finish_kinds := {}
var finish_families := {}
var worker: WorkerDefinition
var ripper: RipperDefinition
var blaster: BlasterDefinition
var mortar: MortarDefinition
var warden: WardenDefinition
var bulwark: BulwarkDefinition
var dynamo: DynamoDefinition
var spinner: SpinnerDefinition
## Volumes of the enemies that play through `EnemySound`, by kind and then by sound id.
var enemy_sound_db := {}
## By sound id.
var worker_sound_db := {}
var explosion_sound_db := 0.0
## Smoke of a damaged enemy, from the lightest stage to the worst.
var damage_smoke: Array[Dictionary] = []
var watcher_sound_db := {}
var turret_sound_db := {}
var landcrusher_sound_db := {}
var watcher: WatcherDefinition
var turret: TurretDefinition
var landcrusher: LandcrusherDefinition
## Roster of the model viewer: id, name, role and category.
var viewer_models: Array[Dictionary] = []
## Segments of H.O.P.E's health bar.
var max_health: int = 1
## The base values each Upgrade Chip replaces.
var chip_overrides: Array[Dictionary] = []
## Values of each chip with behavior of its own, by chip id, from gamedata/player/chips/<id>/.
var chip_values := {}
## The Damage chip's last charge level: its color and how far the energy round the shot reaches, in radii.
var lethal_color: Color
var lethal_aura: float = 1.0
## Seconds H.O.P.E cannot be hurt again after a hit.
var invulnerable_time: float
## A hit throws H.O.P.E away at this speed and up at this one, over her input for this long.
var knockback_push: float
var knockback_lift: float
var knockback_lock: float
## Lives H.O.P.E starts a stage with, and the most she can carry.
var lives: int = 1
## Share of an enemy's damage that reaches H.O.P.E.
var damage_taken: float
var item: ItemDefinition
## By id.
var health_capsules := {}
var extra_life: ExtraLifeDefinition
var stage_00_enemies: Array[EnemyPlacement] = []
var errors: PackedStringArray = []


func _ready() -> void:
	var player_row := CsvTableLoader.load_values("res://gamedata/player/movement/movement.csv", PlayerDefinition.schema(), errors)
	if not player_row.is_empty():
		player = PlayerDefinition.from_row(player_row)
	for row in CsvTableLoader.load_table("res://gamedata/player/weapon/shots.csv", ShotDefinition.schema(), errors):
		shots.append(ShotDefinition.from_row(row))
	shots.sort_custom(func(a: ShotDefinition, b: ShotDefinition) -> bool: return a.level < b.level)
	_load_visual()
	_load_charge_colors()
	var dust_row := CsvTableLoader.load_values("res://gamedata/player/effects/dust.csv", DustDefinition.schema(), errors)
	if not dust_row.is_empty():
		dust = DustDefinition.from_row(dust_row)
	var thruster_row := CsvTableLoader.load_values("res://gamedata/player/effects/thrusters.csv", ThrusterDefinition.schema(), errors)
	if not thruster_row.is_empty():
		thrusters = ThrusterDefinition.from_row(thruster_row)
	var victory_row := CsvTableLoader.load_values("res://gamedata/player/victory/victory.csv", VictoryDefinition.schema(), errors)
	if not victory_row.is_empty():
		victory = VictoryDefinition.from_row(victory_row)
	var step_row := CsvTableLoader.load_values("res://gamedata/player/audio/footsteps.csv", FootstepDefinition.schema(), errors)
	if not step_row.is_empty():
		footsteps = FootstepDefinition.from_row(step_row)
	var dash_row := CsvTableLoader.load_values("res://gamedata/player/audio/dash.csv", [ColumnSpec.number("volume_db", -80.0)], errors)
	if not dash_row.is_empty():
		dash_sound_db = dash_row["volume_db"]
	var charge_row := CsvTableLoader.load_values("res://gamedata/player/audio/charge.csv", [ColumnSpec.number("volume_db", -80.0),
		ColumnSpec.number("start_volume_db", -80.0), ColumnSpec.number("rise_time", 0.05)], errors)
	if not charge_row.is_empty():
		charge_sound_db = charge_row["volume_db"]
		charge_sound_start_db = charge_row["start_volume_db"]
		charge_sound_rise_time = charge_row["rise_time"]
	var shot_sounds: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.number("volume_db", -80.0)]
	for row in CsvTableLoader.load_table("res://gamedata/player/audio/shots.csv", shot_sounds, errors):
		shot_sound_db[row["id"]] = row["volume_db"]
	var camera_row := CsvTableLoader.load_values("res://gamedata/stages/camera/camera.csv", CameraDefinition.schema(), errors)
	if not camera_row.is_empty():
		camera = CameraDefinition.from_row(camera_row)
	var free_row := CsvTableLoader.load_values("res://gamedata/debug/free_camera/free_camera.csv", FreeCameraDefinition.schema(), errors)
	if not free_row.is_empty():
		free_camera = FreeCameraDefinition.from_row(free_row)
	_load_decoration()
	_load_floor()
	_load_ceiling()
	_load_walls()
	var boss_row := CsvTableLoader.load_values("res://gamedata/bosses/shared/encounter/stage_00.csv", BossDefinition.schema(), errors)
	if not boss_row.is_empty():
		stage_00_boss = BossDefinition.from_row(boss_row)
	for row in CsvTableLoader.load_table("res://gamedata/stages/backgrounds/stage_00.csv", BackgroundDefinition.schema(), errors):
		stage_00_backgrounds.append(BackgroundDefinition.from_row(row))
	for row in CsvTableLoader.load_table("res://gamedata/stages/checkpoints/stage_00.csv", CheckpointDefinition.schema(), errors):
		stage_00_checkpoints.append(CheckpointDefinition.from_row(row))
	var intro_row := CsvTableLoader.load_values("res://gamedata/stages/intro/stage_00.csv", IntroDefinition.schema(), errors)
	if not intro_row.is_empty():
		stage_00_intro = IntroDefinition.from_row(intro_row)
	var air_row := CsvTableLoader.load_values("res://gamedata/stages/atmosphere/stage_00.csv", AtmosphereDefinition.schema(), errors)
	if not air_row.is_empty():
		stage_00_atmosphere = AtmosphereDefinition.from_row(air_row)
	var music_columns: Array[ColumnSpec] = [ColumnSpec.number("volume_db", -80.0), ColumnSpec.number("boss_volume_db", -80.0),
		ColumnSpec.number("fade_out_time", 0.05), ColumnSpec.number("fade_in_time", 0.05)]
	stage_00_music = CsvTableLoader.load_values("res://gamedata/stages/music/stage_00.csv", music_columns, errors)
	var worker_sounds: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.number("volume_db", -80.0)]
	for row in CsvTableLoader.load_table("res://gamedata/enemies/worker/audio.csv", worker_sounds, errors):
		worker_sound_db[row["id"]] = row["volume_db"]
	for row in CsvTableLoader.load_table("res://gamedata/enemies/shared/audio.csv", worker_sounds, errors):
		if row["id"] == "explosion":
			explosion_sound_db = row["volume_db"]
	for row in CsvTableLoader.load_table("res://gamedata/enemies/watcher/audio.csv", worker_sounds, errors):
		watcher_sound_db[row["id"]] = row["volume_db"]
	for row in CsvTableLoader.load_table("res://gamedata/enemies/turret/audio.csv", worker_sounds, errors):
		turret_sound_db[row["id"]] = row["volume_db"]
	for row in CsvTableLoader.load_table("res://gamedata/bosses/landcrusher/audio.csv", worker_sounds, errors):
		landcrusher_sound_db[row["id"]] = row["volume_db"]
	var smoke_columns: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.number("health"), ColumnSpec.number("amount"),
		ColumnSpec.number("size"), ColumnSpec.text("color"), ColumnSpec.number("arcs", 0.0), ColumnSpec.number("arc_interval", 0.0)]
	damage_smoke.assign(CsvTableLoader.load_table("res://gamedata/shared/damage/damage_smoke.csv", smoke_columns, errors))
	var title_music := CsvTableLoader.load_values("res://gamedata/menus/title/music.csv", [ColumnSpec.number("volume_db", -80.0)], errors)
	if not title_music.is_empty():
		title_music_db = title_music["volume_db"]
	var health := CsvTableLoader.load_values("res://gamedata/player/health/health.csv",
		[ColumnSpec.number("max_health", 1.0), ColumnSpec.number("lives", 1.0)], errors)
	if not health.is_empty():
		max_health = int(health["max_health"])
		lives = int(health["lives"])
	var lethal := CsvTableLoader.load_values("res://gamedata/player/weapon/lethal/lethal.csv",
		[ColumnSpec.text("color"), ColumnSpec.number("aura_reach", 1.0)], errors)
	if not lethal.is_empty():
		lethal_color = Color.html(lethal["color"])
		lethal_aura = lethal["aura_reach"]
	chip_overrides.assign(CsvTableLoader.load_table("res://gamedata/player/chips/overrides.csv", ChipLoadout.schema(), errors))
	var hit := CsvTableLoader.load_values("res://gamedata/player/hit/hit.csv", [ColumnSpec.number("invulnerable_time"),
		ColumnSpec.number("knockback_push"), ColumnSpec.number("knockback_lift"), ColumnSpec.number("knockback_lock"),
		ColumnSpec.number("damage_taken")], errors)
	if not hit.is_empty():
		invulnerable_time = hit["invulnerable_time"]
		knockback_push = hit["knockback_push"]
		knockback_lift = hit["knockback_lift"]
		knockback_lock = hit["knockback_lock"]
		damage_taken = hit["damage_taken"]
	var thrown_row := CsvTableLoader.load_values("res://gamedata/player/hit/thrown/thrown.csv", ThrownDefinition.schema(), errors)
	if not thrown_row.is_empty():
		thrown.read(thrown_row)
	for row in CsvTableLoader.load_table("res://gamedata/stages/enemies/stage_00.csv", EnemyPlacement.schema(), errors):
		stage_00_enemies.append(EnemyPlacement.from_row(row))
	var roster: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.text("name"), ColumnSpec.text("role"),
		ColumnSpec.text("category")]
	viewer_models.assign(CsvTableLoader.load_table("res://gamedata/menus/model_viewer/models.csv", roster, errors))
	_load_finishes()
	_load_enemies()
	_load_items()
	_load_pause()
	_load_chips()
	_load_missions()
	_load_debug_stages()
	for message in errors:
		push_error("Configuration error: " + message)


func _load_decoration() -> void:
	var look := CsvTableLoader.load_values("res://gamedata/stages/decoration/look/stage_00.csv", SceneryLook.schema(), errors)
	if not look.is_empty():
		if Color.html_is_valid(look["haze_color"]):
			stage_00_scenery = SceneryLook.from_row(look)
		else:
			errors.append("stage_00.csv: the scenery haze is not a color.")
	for row in CsvTableLoader.load_table("res://gamedata/stages/decoration/posters/stage_00.csv", PosterDefinition.schema(), errors):
		if Color.html_is_valid(row["paper"]):
			stage_00_posters[row["id"]] = PosterDefinition.from_row(row)
		else:
			errors.append("stage_00.csv: poster '%s' has a value that is not a color." % row["id"])
	for row in CsvTableLoader.load_table("res://gamedata/stages/decoration/stage_00.csv", PropDefinition.schema(), errors):
		if row["kind"] == "sign" and not stage_00_posters.has(row["id"]):
			errors.append("stage_00.csv: billboard '%s' has no poster." % row["id"])
		elif row["kind"] in CityProps.KINDS:
			stage_00_props.append(PropDefinition.from_row(row))
		else:
			errors.append("stage_00.csv: '%s' is not a decoration." % row["kind"])


func _load_floor() -> void:
	for row in CsvTableLoader.load_table("res://gamedata/stages/floor/stage_00.csv", FloorDefinition.schema(), errors):
		if row["kind"] not in Floor.KINDS:
			errors.append("stage_00.csv: '%s' is not a floor." % row["kind"])
		elif not (Color.html_is_valid(row["surface"]) and Color.html_is_valid(row["face"]) and Color.html_is_valid(row["accent"])):
			errors.append("stage_00.csv: floor '%s' has a value that is not a color." % row["id"])
		else:
			stage_00_floor.append(FloorDefinition.from_row(row))


func _load_ceiling() -> void:
	for row in CsvTableLoader.load_table("res://gamedata/stages/ceiling/stage_00.csv", CeilingDefinition.schema(), errors):
		if row["kind"] not in Ceiling.KINDS:
			errors.append("stage_00.csv: '%s' is not a ceiling." % row["kind"])
		elif not (Color.html_is_valid(row["surface"]) and Color.html_is_valid(row["face"]) and Color.html_is_valid(row["accent"])):
			errors.append("stage_00.csv: ceiling '%s' has a value that is not a color." % row["id"])
		else:
			stage_00_ceiling.append(CeilingDefinition.from_row(row))


func _load_walls() -> void:
	for row in CsvTableLoader.load_table("res://gamedata/stages/wall/stage_00.csv", WallDefinition.schema(), errors):
		if row["kind"] not in BackWall.KINDS:
			errors.append("stage_00.csv: '%s' is not a wall." % row["kind"])
		elif not (Color.html_is_valid(row["tile"]) and Color.html_is_valid(row["base"]) and Color.html_is_valid(row["accent"])):
			errors.append("stage_00.csv: wall '%s' has a value that is not a color." % row["id"])
		else:
			stage_00_walls.append(WallDefinition.from_row(row))


func _load_charge_colors() -> void:
	var schema: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.text("color")]
	var colors := PackedColorArray()
	for row in CsvTableLoader.load_table("res://gamedata/player/weapon/charge_colors.csv", schema, errors):
		if Color.html_is_valid(row["color"]):
			colors.append(Color.html(row["color"]))
		else:
			errors.append("charge_colors.csv: '%s' is not a color." % row["color"])
	if colors.size() < 2:
		errors.append("charge_colors.csv: at least two colors are needed.")
		return
	var offsets := PackedFloat32Array()
	for index in colors.size():
		offsets.append(index / float(colors.size() - 1))
	charge_colors.offsets = offsets
	charge_colors.colors = colors


func _load_finishes() -> void:
	_load_finish("res://gamedata/shared/rendering/finish/kinds.csv", Finish.kind_schema(), Finish.KINDS, finish_kinds)
	_load_finish("res://gamedata/shared/rendering/finish/families.csv", Finish.family_schema(), Finish.FAMILIES, finish_families)


func _load_finish(file_path: String, schema: Array[ColumnSpec], ids: PackedStringArray, target: Dictionary) -> void:
	for row in CsvTableLoader.load_table(file_path, schema, errors):
		target[row["id"]] = row
	for id in ids:
		if not target.has(id):
			errors.append("%s: missing row '%s'." % [file_path.get_file(), id])


func _load_enemies() -> void:
	_load_palette("res://gamedata/enemies/shared/palette.csv", EnemyPalette.IDS, enemy_palette)
	var aim := CsvTableLoader.load_values("res://gamedata/enemies/shared/aim.csv", [ColumnSpec.number("aim_height")], errors)
	enemy_aim_height = aim.get("aim_height", 0.0)
	enemy_turn_time = _load_turn_time("res://gamedata/enemies/shared/turn.csv")
	boss_turn_time = _load_turn_time("res://gamedata/bosses/shared/visual/turn.csv")
	var row := CsvTableLoader.load_values("res://gamedata/enemies/worker/worker.csv", WorkerDefinition.schema(), errors)
	if not row.is_empty():
		worker = WorkerDefinition.from_row(row)
	row = CsvTableLoader.load_values("res://gamedata/enemies/ripper/ripper.csv", RipperDefinition.schema(), errors)
	if not row.is_empty():
		ripper = RipperDefinition.from_row(row)
	row = CsvTableLoader.load_values("res://gamedata/enemies/blaster/blaster.csv", BlasterDefinition.schema(), errors)
	if not row.is_empty():
		blaster = BlasterDefinition.from_row(row)
	row = CsvTableLoader.load_values("res://gamedata/enemies/mortar/mortar.csv", MortarDefinition.schema(), errors)
	if not row.is_empty():
		mortar = MortarDefinition.from_row(row)
	row = CsvTableLoader.load_values("res://gamedata/enemies/warden/warden.csv", WardenDefinition.schema(), errors)
	if not row.is_empty():
		warden = WardenDefinition.from_row(row)
	row = CsvTableLoader.load_values("res://gamedata/bosses/bulwark/bulwark.csv", BulwarkDefinition.schema(), errors)
	if not row.is_empty():
		bulwark = BulwarkDefinition.from_row(row)
	row = CsvTableLoader.load_values("res://gamedata/enemies/dynamo/dynamo.csv", DynamoDefinition.schema(), errors)
	if not row.is_empty():
		dynamo = DynamoDefinition.from_row(row)
	row = CsvTableLoader.load_values("res://gamedata/enemies/spinner/spinner.csv", SpinnerDefinition.schema(), errors)
	if not row.is_empty():
		spinner = SpinnerDefinition.from_row(row)
	var sounds: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.number("volume_db", -80.0)]
	for kind: String in ["ripper", "blaster", "mortar", "warden", "dynamo", "spinner"]:
		var levels := {}
		for entry in CsvTableLoader.load_table("res://gamedata/enemies/%s/audio.csv" % kind, sounds, errors):
			levels[entry["id"]] = entry["volume_db"]
		enemy_sound_db[kind] = levels
	row = CsvTableLoader.load_values("res://gamedata/enemies/watcher/watcher.csv", WatcherDefinition.schema(), errors)
	if not row.is_empty():
		watcher = WatcherDefinition.from_row(row)
	row = CsvTableLoader.load_values("res://gamedata/enemies/turret/turret.csv", TurretDefinition.schema(), errors)
	if not row.is_empty():
		turret = TurretDefinition.from_row(row)
	row = CsvTableLoader.load_values("res://gamedata/bosses/landcrusher/landcrusher.csv", LandcrusherDefinition.schema(), errors)
	if not row.is_empty():
		landcrusher = LandcrusherDefinition.from_row(row)


func _load_turn_time(file_path: String) -> float:
	var row := CsvTableLoader.load_values(file_path, [ColumnSpec.number("turn_time", 0.01)], errors)
	return row.get("turn_time", 0.0)


func _load_items() -> void:
	var row := CsvTableLoader.load_values("res://gamedata/items/shared/items.csv", ItemDefinition.schema(), errors)
	if not row.is_empty():
		item = ItemDefinition.from_row(row)
	for entry in CsvTableLoader.load_table("res://gamedata/items/health_capsule/health_capsule.csv", HealthCapsuleDefinition.schema(), errors):
		if Color.html_is_valid(entry["color"]) and Color.html_is_valid(entry["ring_color"]):
			health_capsules[entry["id"]] = HealthCapsuleDefinition.from_row(entry)
		else:
			errors.append("health_capsule.csv: '%s' is not a color." % entry["color"])
	row = CsvTableLoader.load_values("res://gamedata/items/extra_life/extra_life.csv", ExtraLifeDefinition.schema(), errors)
	if not row.is_empty():
		extra_life = ExtraLifeDefinition.from_row(row)


func _load_pause() -> void:
	var row := CsvTableLoader.load_values("res://gamedata/stages/pause/stage_00.csv", PauseStageDefinition.schema(), errors)
	if not row.is_empty():
		stage_00_pause = PauseStageDefinition.from_row(row)
	for entry in CsvTableLoader.load_table("res://gamedata/player/chips/chips.csv", ChipDefinition.schema(), errors):
		chips.append(ChipDefinition.from_row(entry))


func chip(id: String) -> ChipDefinition:
	for definition in chips:
		if definition.id == id:
			return definition
	return null


func _load_chips() -> void:
	var keys := {
		"defense": ["shield_absorb", "shield_cooldown"],
		"life": ["regen_share", "delay", "intensity", "magnet_radius", "magnet_speed", "pulse_time", "particles", "rise_speed", "particle_size"],
		"hyperbeam": ["duration", "tick", "damage_start", "damage_end", "ramp_step", "ramp_time", "cooldown", "early_cooldown", "length",
				"radius", "radius_start", "radius_end", "glow_start", "glow_end", "glow_curve", "wind_streaks", "dust_amount", "dust_size", "dust_reach", "body_light",
				"cutoff_hz", "delay_ms", "volume_curve", "sub_hz"],
		"phase": ["contact_damage", "immunity", "dash_hunch"],
		"sentinel": ["range", "interval", "power_every", "flash_time", "damage_share", "shot_size",
				"teleport_time"],
	}
	for id: String in keys:
		var schema: Array[ColumnSpec] = []
		for key: String in keys[id]:
			schema.append(ColumnSpec.number(key, 0.01))
		if id == "hyperbeam":
			schema.append(ColumnSpec.text("color"))
			for key: String in ["volume_db", "start_volume_db", "delay_db", "sub_db"]:
				schema.append(ColumnSpec.number(key, -80.0))
		elif id == "sentinel":
			schema.append(ColumnSpec.number("volume_db", -80.0))
		chip_values[id] = CsvTableLoader.load_values("res://gamedata/player/chips/%s/%s.csv" % [id, id], schema, errors)


func _load_missions() -> void:
	stage_00_exit = CsvTableLoader.load_values("res://gamedata/stages/exit/stage_00.csv",
		[ColumnSpec.number("delay"), ColumnSpec.number("fade_time", 0.05)], errors)
	for row in CsvTableLoader.load_table("res://gamedata/menus/mission_select/missions.csv", MissionDefinition.schema(), errors):
		if not Color.html_is_valid(row["color"]):
			errors.append("missions.csv: '%s' is not a color." % row["color"])
		elif row["scene"] != MissionDefinition.NOT_BUILT and not ResourceLoader.exists(row["scene"]):
			errors.append("missions.csv: scene '%s' does not exist." % row["scene"])
		else:
			missions.append(MissionDefinition.from_row(row))


func _load_debug_stages() -> void:
	var columns: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.text("name"), ColumnSpec.text("scene")]
	for row in CsvTableLoader.load_table("res://gamedata/debug/menu/stages.csv", columns, errors):
		if row["scene"] != MissionDefinition.NOT_BUILT and not ResourceLoader.exists(row["scene"]):
			errors.append("stages.csv: scene '%s' does not exist." % row["scene"])
		else:
			debug_stages.append(row)


func _load_palette(file_path: String, ids: PackedStringArray, target: Dictionary) -> void:
	var schema: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.text("color")]
	for row in CsvTableLoader.load_table(file_path, schema, errors):
		if Color.html_is_valid(row["color"]):
			target[row["id"]] = Color.html(row["color"])
		else:
			errors.append("%s: '%s' is not a color." % [file_path.get_file(), row["color"]])
	for id in ids:
		if not target.has(id):
			errors.append("%s: missing color '%s'." % [file_path.get_file(), id])


func _load_visual() -> void:
	_load_palette("res://gamedata/player/visual/palette.csv", HopePalette.IDS, palette)
	var row := CsvTableLoader.load_values("res://gamedata/player/visual/animation.csv", AnimationDefinition.schema(), errors)
	if not row.is_empty():
		animation = AnimationDefinition.from_row(row)
