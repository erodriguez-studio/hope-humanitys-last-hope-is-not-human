extends MeshBuilder
## One shared mesh. The front (+Z) carries the service connections and markings.

var _frame: Material
var _armor: Material
var _steel: Material
var _rubber: Material
var _warning: Material


func _init(finish: Dictionary) -> void:
	var edge := CelMaterials.outline(ConfigService.enemy_palette["ink"])
	_frame = _paint("frame", finish, edge)
	_armor = _paint("armor", finish, edge)
	_steel = _paint("steel", finish, edge)
	_rubber = _paint("rubber", finish, edge, false)
	_warning = _paint("warning", finish, edge, false)
	_foot()
	_deck()
	_legs()
	_crossbar()


func _paint(key: String, finish: Dictionary, edge: Material, metal := true) -> ShaderMaterial:
	var colors := ConfigService.enemy_palette
	if not Color.html_is_valid(finish[key]):
		ConfigService.errors.append("Invalid turret stand finish for %s." % key)
		return CelMaterials.cel(colors["turret_frame"], colors["shadow"], colors["rim"], edge)
	var paint := CelMaterials.cel(Color.html(finish[key]), colors["shadow"], colors["rim"], edge, finish["wear"])
	if metal:
		paint.set_shader_parameter("metallic", finish["metallic"])
	return paint


func _foot() -> void:
	# Rubber isolation pad and stepped anchor plate with clipped corners.
	box(_rubber, Vector3(0.96, 0.046, 0.96), place(0, 0.023, 0))
	plate(_frame, outline([-0.50, 0.035, 0.50, 0.035, 0.50, 0.10, 0.47, 0.133,
		-0.47, 0.133, -0.50, 0.10]), 1.0, Transform3D.IDENTITY, 0.016)
	box(_rubber, Vector3(0.53, 0.023, 0.92), place(0, 0.134, 0))
	for rib in range(-3, 4):
		box(_frame, Vector3(0.055, 0.018, 0.83), place(rib * 0.071, 0.149, 0))
	for side: float in [-1.0, 1.0]:
		plate(_armor, outline([0.255, 0.057, 0.475, 0.057, 0.475, 0.134, 0.43, 0.204,
			0.326, 0.204, 0.29, 0.133], side), 0.18, place(0, 0, 0.41), 0.016)
		_pin(side * 0.38, 0.132, 0.497)
		for x: float in [0.10, 0.19]:
			box(_rubber, Vector3(0.042, 0.041, 0.01), place(side * x, 0.082, 0.502), 0.002)


func _deck() -> void:
	plate(_frame, outline([-0.46, 0.966, 0.46, 0.966, 0.46, 0.90, 0.39, 0.845,
		-0.39, 0.845, -0.46, 0.90]), 0.85, Transform3D.IDENTITY, 0.013)
	box(_steel, Vector3(0.915, 0.038, 0.87), place(0, 0.981, 0), 0.009)
	for side: float in [-1.0, 1.0]:
		plate(_armor, outline([0.18, 0.966, 0.435, 0.966, 0.435, 0.901, 0.36, 0.807,
			0.215, 0.807, 0.17, 0.87], side), 0.145, place(0, 0, 0.39), 0.017)
		_pin(side * 0.288, 0.886, 0.462)
		box(_warning, Vector3(0.048, 0.028, 0.012), place(side * 0.383, 0.921, 0.465))
	# Recessed cooling fins below the turret's swivel.
	box(_rubber, Vector3(0.31, 0.098, 0.05), place(0, 0.902, 0.426))
	for index in range(-3, 4):
		box(_frame, Vector3(0.019, 0.072, 0.038), place(index * 0.039, 0.902, 0.452), 0.004)


func _legs() -> void:
	for depth: float in [-0.315, 0.315]:
		plate(_frame, outline([-0.465, 0.108, -0.34, 0.108, -0.186, 0.89, -0.319, 0.89]),
			0.19, place(0, 0, depth), 0.014)
		plate(_frame, outline([0.317, 0.108, 0.482, 0.108, 0.35, 0.89, 0.192, 0.89]),
			0.19, place(0, 0, depth), 0.014)
		box(_frame, Vector3(0.68, 0.096, 0.105), place(0, 0.446, depth))
	# Exposed rod on the left, clamped at both ends.
	var strut := place(-0.329, 0.5, 0.409, 0, 0, -0.19)
	cylinder(_steel, 0.032, 0.68, strut)
	cylinder(_armor, 0.052, 0.278, strut * place(0, -0.172, 0))
	for y: float in [-0.266, -0.042, 0.279]:
		cylinder(_rubber, 0.055, 0.047, strut * place(0, y, 0))
		cylinder(_steel, 0.057, 0.018, strut * place(0, y + 0.023, 0))
	# Warning paint follows the right leg, inset within its beveled guard.
	var guard := place(0.334, 0.505, 0.417, 0, 0, 0.16)
	box(_armor, Vector3(0.162, 0.63, 0.067), guard, 0.014)
	box(_rubber, Vector3(0.119, 0.544, 0.016), guard * place(0, 0, 0.036))
	for index in range(-1, 2):
		plate(_warning, outline([-0.059, -0.084, 0.059, 0.005, 0.059, 0.084, -0.059, -0.005]),
			0.01, guard * place(0, index * 0.158, 0.046), 0.001)


func _crossbar() -> void:
	# A junction box is bolted to the front tie. Two lines run up to the deck.
	box(_steel, Vector3(0.536, 0.019, 0.028), place(0, 0.478, 0.37))
	for side: float in [-1.0, 1.0]:
		var socket := side * 0.068
		cylinder(_rubber, 0.023, 0.366, place(socket, 0.68, 0.28), 8)
		for y: float in [0.56, 0.81]:
			cylinder(_steel, 0.031, 0.062, place(socket, y, 0.28), 8)
	plate(_frame, outline([-0.138, 0.524, -0.105, 0.56, 0.105, 0.56, 0.138, 0.524,
		0.138, 0.391, 0.092, 0.346, -0.092, 0.346, -0.138, 0.391]), 0.20, place(0, 0, 0.337), 0.014)
	box(_armor, Vector3(0.204, 0.136, 0.026), place(0, 0.453, 0.444), 0.012)
	for slot in range(-1, 2):
		box(_rubber, Vector3(0.125, 0.019, 0.012), place(0, 0.453 + slot * 0.035, 0.459), 0.002)


func _pin(x: float, y: float, z: float) -> void:
	cylinder(_rubber, 0.048, 0.016, place(x, y, z, 0, PI / 2.0), 10)
	cylinder(_steel, 0.033, 0.025, place(x, y, z + 0.014, 0, PI / 2.0), 6)
	cylinder(_frame, 0.014, 0.006, place(x, y, z + 0.027, 0, PI / 2.0), 6)
