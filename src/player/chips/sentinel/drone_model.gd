class_name DroneModel
extends Node3D
## The Sentinel drone: a faceted shell with an eye on each flank, a cannon under its chin, two blades
## floating behind it and a thruster. It wears Hope's own armor materials, so it reads as her ally.
## Built facing +X; SentinelDrone turns it.

const MUZZLE := Vector3(0.205, -0.125, 0)

## Where its shots leave from.
var muzzle := Node3D.new()

## Everything but the drone's own turn, so the recoil can push it back.
var _body := Node3D.new()
var _blades: Array[Node3D] = []
var _flame: MeshInstance3D
var _beacon: MeshInstance3D
var _charge := Node3D.new()
var _light := OmniLight3D.new()
var _time: float
var _flash: float
var _recoil: float


func _ready() -> void:
	var palette := HopePalette.new()
	add_child(_body)
	_shell(palette)
	_wings(palette)

	_beacon = Shapes.sphere(_body, 0.018, Vector3(-0.135, 0.232, 0), palette.core_light)
	var cone := CylinderMesh.new()
	cone.bottom_radius = 0.036
	cone.top_radius = 0.0
	cone.height = 0.15
	_flame = Shapes.add(_body, cone, Vector3.ZERO, ChipMaterials.energy(Color(ConfigService.palette["light"], 0.8)))
	_flame.rotation.z = PI / 2.0
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	muzzle.position = MUZZLE
	_body.add_child(muzzle)
	# The energy of the green shot builds at the mouth of the cannon.
	var green: Color = ConfigService.shots[1].color
	muzzle.add_child(_charge)
	Shapes.sphere(_charge, 0.045, Vector3.ZERO, CelMaterials.glow(green, 2.6))
	ChipMaterials.ring(_charge, green, 0.1, 0.014)

	_light.omni_range = 1.3
	_light.position = Vector3(0.1, -0.05, 0.3)
	_body.add_child(_light)
	set_flash(0.0)
	animate(0.0)


## 0 at rest, up to 1 as it gathers energy for its green shot: the blades spread and the cannon lights up.
func set_flash(amount: float) -> void:
	_flash = amount
	_charge.visible = amount > 0.0
	_charge.scale = Vector3.ONE * (0.3 + amount * 0.9)
	_light.light_color = (ConfigService.palette["light"] as Color).lerp(ConfigService.shots[1].color, amount)
	_light.light_energy = 0.5 + amount * 2.2


## A shot just left.
func kick() -> void:
	_recoil = 1.0


func animate(delta: float) -> void:
	_time += delta
	_recoil = move_toward(_recoil, 0.0, delta * 7.0)
	_body.position.x = -0.07 * _recoil
	for index in _blades.size():
		var side := -1.0 if index == 0 else 1.0
		_blades[index].rotation.z = -side * (0.06 + sin(_time * 4.0 + index) * 0.07 + _flash * 0.5)
	var length := 0.85 + sin(_time * 37.0) * 0.12 + sin(_time * 23.0) * 0.1 + _flash * 0.5
	_flame.scale = Vector3(1.0, length, 1.0)
	_flame.position = Vector3(-0.2 - 0.075 * length, 0, 0)
	_beacon.scale = Vector3.ONE * (1.25 if fmod(_time, 1.4) < 0.16 else 0.8)


func _shell(palette: HopePalette) -> void:
	var b := MeshBuilder.new()
	# A loft stands along Y: turned to lie along the flight.
	var along := MeshBuilder.place(0, 0, 0, 0, 0, -PI / 2.0)
	b.loft(palette.armor, [
		Vector4(-0.15, 0.052, 0.056, 0), Vector4(-0.1, 0.1, 0.096, 0), Vector4(-0.01, 0.125, 0.118, 0),
		Vector4(0.08, 0.11, 0.104, 0), Vector4(0.14, 0.068, 0.07, 0), Vector4(0.168, 0.036, 0.04, 0)], 10, along)
	# The seam where its two halves meet, in her accent.
	b.loft(palette.orange, [Vector4(-0.052, 0.13, 0.123, 0), Vector4(-0.032, 0.131, 0.124, 0)], 10, along)
	b.loft(palette.frame, [Vector4(-0.205, 0.052, 0.052, 0), Vector4(-0.145, 0.04, 0.042, 0)], 10, along)
	# Like her helmet: a dark crown with a sand spine over it, and a dark jaw.
	b.plate(palette.frame, MeshBuilder.outline([-0.135, 0.07, -0.065, 0.152, 0.05, 0.145, 0.15, 0.055, 0.055, 0.1, -0.06, 0.104]),
		0.07, Transform3D.IDENTITY, 0.012)
	b.plate(palette.armor, MeshBuilder.outline([-0.105, 0.128, -0.062, 0.166, 0.048, 0.16, 0.115, 0.098, 0.045, 0.14, -0.055, 0.146]),
		0.034, Transform3D.IDENTITY, 0.006)
	b.plate(palette.frame, MeshBuilder.outline([-0.095, -0.08, 0.095, -0.08, 0.06, -0.142, -0.055, -0.142]),
		0.09, Transform3D.IDENTITY, 0.012)
	# Her arm cannon in small: a lit band behind a sand muzzle.
	b.rod(palette.frame, Vector3(0.03, -0.125, 0), Vector3(0.175, -0.125, 0), 0.026)
	b.rod(palette.light, Vector3(0.112, -0.125, 0), Vector3(0.13, -0.125, 0), 0.031)
	b.rod(palette.armor, Vector3(0.14, -0.125, 0), Vector3(0.198, -0.125, 0), 0.034)
	b.rod(palette.frame, Vector3(-0.075, 0.12, 0), Vector3(-0.135, 0.228, 0), 0.007, 6)
	var white := CelMaterials.glow(Color.WHITE, 1.3)
	for side: float in [-1.0, 1.0]:
		# An eye on each flank, so it has one toward the camera whichever way it faces.
		b.cylinder(palette.armor, 0.058, 0.024, MeshBuilder.place(0.058, 0.012, side * 0.104, 0, PI / 2.0))
		b.cylinder(palette.ink, 0.046, 0.03, MeshBuilder.place(0.058, 0.012, side * 0.11, 0, PI / 2.0))
		b.cylinder(palette.light, 0.03, 0.01, MeshBuilder.place(0.058, 0.012, side * 0.128, 0, PI / 2.0))
		b.ball(white, 0.009, MeshBuilder.place(0.069, 0.024, side * 0.133))
		b.plate(palette.frame, MeshBuilder.outline([-0.11, 0.04, -0.015, 0.075, 0.01, 0.052, -0.09, 0.012]),
			0.016, MeshBuilder.place(0, 0, side * 0.116), 0.005)
		# The orange slashes of her shoulder.
		for step in 2:
			b.box(palette.orange, Vector3(0.017, 0.058, 0.01), MeshBuilder.place(-0.098 + step * 0.036, -0.034, side * 0.11, 0, 0, -0.65), 0.003)
	b.build(_body)


## Two swept blades, one above and one below, hovering clear of the shell.
func _wings(palette: HopePalette) -> void:
	for side: float in [-1.0, 1.0]:
		var blade := Node3D.new()
		blade.position = Vector3(-0.12, side * 0.085, 0)
		_body.add_child(blade)
		_blades.append(blade)
		var b := MeshBuilder.new()
		b.plate(palette.armor, MeshBuilder.outline([0.02, side * 0.012, -0.045, side * 0.058, -0.17, side * 0.1,
			-0.13, side * 0.035, -0.04, side * -0.002]), 0.034, Transform3D.IDENTITY, 0.008)
		b.rod(palette.orange, Vector3(-0.045, side * 0.062, 0), Vector3(-0.162, side * 0.101, 0), 0.008, 6)
		b.build(blade)
