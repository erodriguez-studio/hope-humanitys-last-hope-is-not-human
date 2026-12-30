class_name CityProps
## Scenery behind the play plane, one builder per kind, from the decoration list. No collision.

const KINDS: Array[String] = [
	"building", "ruin", "lamp", "lamp_dead", "lamp_flicker", "sign", "antenna",
	"wreck", "barrier", "rubble", "traffic_light", "pillar", "train", "pipes", "metro_portal", "sewer_portal", "exit_portal",
	"sewer_outfall", "sewer_ladder", "sewer_valve", "sewer_overflow", "sewer_lamp", "sewer_sign", "sewer_pipes", "sewer_handrail",
	"station_dish", "divider", "mass", "parking", "track_end", "branch_road", "branch_road_in", "fence", "cargo", "utility_pole", "bench", "luggage",
]
static func build(parent: Node3D, prop: PropDefinition) -> void:
	var root := Node3D.new()
	root.position = prop.position
	parent.add_child(root)
	# Seeded by position, so every run looks the same.
	var random := RandomNumberGenerator.new()
	random.seed = hash(prop.position)
	match prop.kind:
		"building": Building.build(root, prop.width, prop.height, random)
		"ruin": Ruin.build(root, prop.width, prop.height, random)
		"lamp": StreetLamp.build(root, prop.height, "lit")
		"lamp_dead": StreetLamp.build(root, prop.height, "dead")
		"lamp_flicker": StreetLamp.build(root, prop.height, "flicker")
		"sign": Billboard.build(root, prop.width, prop.height, ConfigService.stage_00_posters[prop.id], random)
		"antenna": Antenna.build(root, prop.height, random)
		"wreck": Wreck.build(root, prop.width, prop.height, random)
		"barrier": RoadBarrier.build(root, prop.width, prop.height, random)
		"rubble": Rubble.build(root, prop.width, prop.height, random)
		"traffic_light": TrafficLight.build(root, prop.height, random)
		"pillar": MetroProps.pillar(root, prop.width, prop.height, random)
		"train": MetroProps.train(root, prop.width, prop.height, random)
		"pipes": MetroProps.pipes(root, prop.width, prop.height)
		"station_dish": StationProps.station_dish(root, prop.width, prop.height, random)
		"sewer_outfall": SewerProps.outfall(root, prop.width, prop.height, random)
		"sewer_ladder": SewerProps.ladder(root, prop.width, prop.height)
		"sewer_valve": SewerProps.valve(root, prop.width, prop.height, random)
		"sewer_overflow": SewerProps.overflow(root, prop.width, prop.height, random)
		"sewer_lamp": SewerProps.lamp(root, prop.width, prop.height)
		"sewer_sign": SewerProps.sign(root, prop.width, prop.height, ConfigService.stage_00_posters[prop.id])
		"sewer_pipes": SewerProps.pipes(root, prop.width, prop.height)
		"sewer_handrail": SewerProps.handrail(root, prop.width, prop.height)
		"metro_portal": PortalProps.entrance(root, prop.height)
		"sewer_portal": SewerArch.build(root, prop.width, prop.height, random)
		"exit_portal": PortalProps.way_out(root, prop.height)
		"fence": ChainFence.build(root, prop.width, prop.height, random)
		"cargo": Cargo.build(root, prop.width, prop.height, random)
		"utility_pole": UtilityPole.build(root, prop.width, prop.height, random)
		"bench": MetroProps.bench(root, prop.width, random)
		"luggage": MetroProps.luggage(root, prop.width, random)
		"parking": ParkingEntrance.build(root, prop.width, prop.height, random)
		"track_end": TrackEnd.build(root, prop.width, random)
		"branch_road": BranchRoad.build(root, prop.width, prop.height)
		"branch_road_in": BranchRoad.build(root, prop.width, prop.height, true)
		"divider": DividerProps.wall(root, prop.width, prop.height)
		"mass": Ceiling.wall(root, prop.width, prop.height, Ceiling.zone_of(ConfigService.stage_00_ceiling, prop.position.x))
