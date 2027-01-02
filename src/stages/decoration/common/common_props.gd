class_name CommonProps
## Pieces any stage can take, painted in the colors of its zone. Near pieces stand at Y 0, wall
## pieces hang on a wall from the floor up, hanging ones drop from Y 0 and edge ones are 4 units long
## from X 0.


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"crates", "barrels", "rubble", "cable_reel", "pallet", "planter", "bench":
			CommonGroundProps.build(kind, k)
		"cabinet", "console":
			CommonStationProps.build(kind, k)
		"lockers", "pipes", "vent", "panel_box", "screen":
			CommonWallProps.build(kind, k)
		"cables", "pipe_hang", "chain_hook":
			CommonHangProps.build(kind, k)
		"rail", "chain", "low_wall", "wire":
			CommonEdgeProps.build(kind, k)
		"post_lamp", "flood_lamp":
			CommonLampProps.build(kind, k)
		_:
			push_error("Unknown scenery piece '%s'." % kind)
