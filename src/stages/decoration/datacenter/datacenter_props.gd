class_name DatacenterProps
## Stage 07, the data center: the fenced access, the server corridors, the cooling roof, the deep
## archive and the antenna field.


static func layers() -> Dictionary:
	return {
		"near": [["ac_unit", 2.6], ["terminal", 1.6], ["cabinet", 1.4], ["cable_reel", 1.6], ["field_dish", 2.6], ["crates", 2.4]],
		"indoor": [["server_single", 1.4], ["terminal", 1.6], ["tape_cart", 2.0], ["archive_boxes", 2.2], ["server_single", 1.4]],
		"wall": [["server_wall", 3.6], ["server_wall", 3.6], ["server_wall", 3.6], ["screen", 2.4], ["vent", 1.7]],
		"hang": ["cable_loop", "cable_loop", "cables"],
		"edge": "rail",
		"lamp": "post_lamp",
	}


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"ac_unit":
			DatacenterFieldProps.ac_unit(k)
		"field_dish":
			DatacenterFieldProps.field_dish(k)
		"terminal":
			DatacenterRoomProps.terminal(k)
		"server_single":
			DatacenterRoomProps.server_single(k)
		"server_wall":
			DatacenterRoomProps.server_wall(k)
		"cable_loop":
			DatacenterRoomProps.cable_loop(k)
		"tape_cart":
			DatacenterArchiveProps.tape_cart(k)
		"archive_boxes":
			DatacenterArchiveProps.boxes(k)
		_:
			CommonProps.build(kind, k)
