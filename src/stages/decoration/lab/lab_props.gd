class_name LabProps
## Stage 08, the research center: the overgrown garden, the laboratories, the walkways, the
## containment cells and the broken greenhouse.

const FLUID := Color(0.35, 0.9, 0.7)


static func layers() -> Dictionary:
	return {
		"near": [["planter", 2.2], ["tree", 2.6], ["sample_tank", 1.6], ["planter", 2.2], ["bench", 2.4], ["fern", 2.0], ["crates", 2.4]],
		"indoor": [["lab_bench", 2.8], ["sample_tank", 1.6], ["console", 1.9], ["med_cart", 1.8], ["fern", 2.0]],
		"wall": [["containment", 3.4], ["flask_shelves", 2.8], ["whiteboard", 2.8], ["screen", 2.4], ["banner", 1.6]],
		"hang": ["vines", "vines", "pipe_hang"],
		"edge": "low_wall",
		"lamp": "post_lamp",
	}


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"tree":
			LabGardenProps.tree(k)
		"fern":
			LabGardenProps.fern(k)
		"vines":
			LabGardenProps.vines(k)
		"sample_tank":
			LabContainmentProps.sample_tank(k)
		"containment":
			LabContainmentProps.containment(k)
		"lab_bench":
			LabRoomProps.lab_bench(k)
		"med_cart":
			LabRoomProps.med_cart(k)
		"flask_shelves":
			LabStudyProps.flask_shelves(k)
		"whiteboard":
			LabStudyProps.whiteboard(k)
		"banner":
			LabStudyProps.banner(k)
		_:
			CommonProps.build(kind, k)
