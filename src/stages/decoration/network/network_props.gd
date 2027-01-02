class_name NetworkProps
## Stage 10, the central network: the shaft, the server galleries, the conduit bridge, the cooling
## system and the energy plaza.

const VIOLET := Color(0.62, 0.45, 1.0)
const COOLANT := Color(0.4, 0.85, 1.0)


static func layers() -> Dictionary:
	return {
		"near": [["junction", 2.4], ["coolant_tank", 1.8], ["energy_cell", 2.0], ["cabinet", 1.4], ["cable_reel", 1.6], ["node_post", 1.2]],
		"indoor": [["junction", 2.4], ["coolant_tank", 1.8], ["console", 1.9], ["node_post", 1.2], ["server_single", 1.4]],
		"wall": [["node_wall", 3.4], ["node_wall", 3.4], ["coolant_pipes", 3.6], ["server_wall", 3.6], ["screen", 2.4]],
		"hang": ["trunk", "trunk", "cables"],
		"edge": "rail",
		"lamp": "post_lamp",
	}


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"junction":
			NetworkMachineProps.junction(k)
		"coolant_tank":
			NetworkMachineProps.coolant_tank(k)
		"energy_cell":
			NetworkMachineProps.energy_cell(k)
		"node_post":
			NetworkMachineProps.node_post(k)
		"node_wall":
			NetworkConduitProps.node_wall(k)
		"coolant_pipes":
			NetworkConduitProps.coolant_pipes(k)
		"trunk":
			NetworkConduitProps.trunk(k)
		"server_single":
			DatacenterRoomProps.server_single(k)
		"server_wall":
			DatacenterRoomProps.server_wall(k)
		_:
			CommonProps.build(kind, k)
