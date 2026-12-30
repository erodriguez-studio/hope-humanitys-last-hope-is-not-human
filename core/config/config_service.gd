extends Node
## Autoload. Loads and validates the CSV configuration once during startup.

var player: PlayerDefinition
## Sorted by charge level.
var shots: Array[ShotDefinition] = []
## Color of the charge from empty to full, evenly spaced in file order.
var charge_colors := Gradient.new()
## Colors of Hope's model, by id.
var palette := {}
var animation: AnimationDefinition
var dust: DustDefinition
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
## In the order of the pause menu.
var chips: Array[ChipDefinition] = []
## In stage order.
var stage_00_checkpoints: Array[CheckpointDefinition] = []
## Colors of the enemy models, by id.
var enemy_palette := {}
var worker: WorkerDefinition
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
## Seconds H.O.P.E cannot be hurt again after a hit.
var invulnerable_time: float
## Lives H.O.P.E starts a stage with, and the most she can carry.
var start_lives: int = 1
var max_lives: int = 1
var item: ItemDefinition
## By id.
var health_capsules := {}
var extra_life: ExtraLifeDefinition
var stage_00_enemies: Array[EnemyPlacement] = []
var errors: PackedStringArray = []


func _ready() -> void:
	var rows := CsvTableLoader.load_table("res://gamedata/player/movement/movement.csv", PlayerDefinition.schema(), errors)
	if not rows.is_empty():
		player = PlayerDefinition.from_row(rows[0])
	for row in CsvTableLoader.load_table("res://gamedata/player/weapon/shots.csv", ShotDefinition.schema(), errors):
		shots.append(ShotDefinition.from_row(row))
	shots.sort_custom(func(a: ShotDefinition, b: ShotDefinition) -> bool: return a.level < b.level)
	_load_visual()
	_load_charge_colors()
	var dust_row := CsvTableLoader.load_values("res://gamedata/player/effects/dust.csv", DustDefinition.schema(), errors)
	if not dust_row.is_empty():
		dust = DustDefinition.from_row(dust_row)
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
	rows = CsvTableLoader.load_table("res://gamedata/stages/camera/camera.csv", CameraDefinition.schema(), errors)
	if not rows.is_empty():
		camera = CameraDefinition.from_row(rows[0])
	var free_row := CsvTableLoader.load_values("res://gamedata/debug/free_camera/free_camera.csv", FreeCameraDefinition.schema(), errors)
	if not free_row.is_empty():
		free_camera = FreeCameraDefinition.from_row(free_row)
	_load_decoration()
	_load_floor()
	_load_ceiling()
	_load_walls()
	var boss_row := CsvTableLoader.load_values("res://gamedata/stages/boss/stage_00.csv", BossDefinition.schema(), errors)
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
	for row in CsvTableLoader.load_table("res://gamedata/enemies/landcrusher/audio.csv", worker_sounds, errors):
		landcrusher_sound_db[row["id"]] = row["volume_db"]
	var smoke_columns: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.number("health"), ColumnSpec.number("amount"),
		ColumnSpec.number("size"), ColumnSpec.text("color"), ColumnSpec.number("arcs", 0.0), ColumnSpec.number("arc_interval", 0.0)]
	damage_smoke.assign(CsvTableLoader.load_table("res://gamedata/shared/damage/damage_smoke.csv", smoke_columns, errors))
	var title_music := CsvTableLoader.load_values("res://gamedata/menus/title/music.csv", [ColumnSpec.number("volume_db", -80.0)], errors)
	if not title_music.is_empty():
		title_music_db = title_music["volume_db"]
	var health: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.number("max_health", 1.0), ColumnSpec.number("invulnerable_time"),
		ColumnSpec.number("start_lives", 1.0), ColumnSpec.number("max_lives", 1.0)]
	for row in CsvTableLoader.load_table("res://gamedata/player/health/health.csv", health, errors):
		max_health = int(row["max_health"])
		invulnerable_time = row["invulnerable_time"]
		start_lives = int(row["start_lives"])
		max_lives = int(row["max_lives"])
	for row in CsvTableLoader.load_table("res://gamedata/stages/enemies/stage_00.csv", EnemyPlacement.schema(), errors):
		stage_00_enemies.append(EnemyPlacement.from_row(row))
	var roster: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.text("name"), ColumnSpec.text("role"),
		ColumnSpec.text("category")]
	viewer_models.assign(CsvTableLoader.load_table("res://gamedata/menus/model_viewer/models.csv", roster, errors))
	_load_enemies()
	_load_items()
	_load_pause()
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


func _load_enemies() -> void:
	_load_palette("res://gamedata/enemies/shared/palette.csv", EnemyPalette.IDS, enemy_palette)
	var row := CsvTableLoader.load_values("res://gamedata/enemies/worker/worker.csv", WorkerDefinition.schema(), errors)
	if not row.is_empty():
		worker = WorkerDefinition.from_row(row)
	row = CsvTableLoader.load_values("res://gamedata/enemies/watcher/watcher.csv", WatcherDefinition.schema(), errors)
	if not row.is_empty():
		watcher = WatcherDefinition.from_row(row)
	row = CsvTableLoader.load_values("res://gamedata/enemies/turret/turret.csv", TurretDefinition.schema(), errors)
	if not row.is_empty():
		turret = TurretDefinition.from_row(row)
	row = CsvTableLoader.load_values("res://gamedata/enemies/landcrusher/landcrusher.csv", LandcrusherDefinition.schema(), errors)
	if not row.is_empty():
		landcrusher = LandcrusherDefinition.from_row(row)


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


## First row of a table, or an empty dictionary when it has none.
func _load_row(file_path: String, schema: Array[ColumnSpec]) -> Dictionary:
	var rows := CsvTableLoader.load_table(file_path, schema, errors)
	return {} if rows.is_empty() else rows[0]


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
	var row := _load_row("res://gamedata/player/visual/animation.csv", AnimationDefinition.schema())
	if not row.is_empty():
		animation = AnimationDefinition.from_row(row)
