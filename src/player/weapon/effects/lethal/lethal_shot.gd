extends RefCounted
## What the Damage chip does to the last charge level: the shot turns red with energy round it, and so does
## the ball that charges it. The color and the reach of the energy are in gamedata/player/weapon/lethal/.

const AURA := preload("res://src/player/weapon/effects/lethal/lethal_aura.gdshader")
const SOLID_ORB := preload("res://src/player/weapon/effects/lethal/lethal_orb.gdshader")
## The energy is longer than it is tall, like the shot it wraps.
const STRETCH := 1.5


static func applies(shot: ShotDefinition) -> bool:
	return shot.level == ConfigService.shots.back().level and ChipLoadout.has("damage")


## What `shot` is drawn with; it keeps flying and hitting with its own definition.
static func look(shot: ShotDefinition) -> ShotDefinition:
	if not applies(shot):
		return shot
	var red := ShotDefinition.new()
	red.id = shot.id
	red.level = shot.level
	red.max_alive = shot.max_alive
	for column in ShotDefinition.NUMBERS:
		red.set(column, shot.get(column))
	red.color = ConfigService.lethal_color
	return red


## The color of the charge as it fills: it turns red on reaching the last level.
static func charge_color(color: Color, grown: float) -> Color:
	if not ChipLoadout.has("damage"):
		return color
	return color.lerp(ConfigService.lethal_color, smoothstep(0.92, 1.0, grown))


## The shader of the ball's core: solid once the charge is full under the chip.
static func orb_core(grown: float) -> Shader:
	return SOLID_ORB if ChipLoadout.has("damage") and grown >= 1.0 else ChargeOrb.CORE


## The energy that travels with the shot, as a child of it.
static func surround(parent: Node3D, shot: ShotDefinition, direction: float) -> void:
	if not applies(shot):
		return
	var reach := shot.radius * ConfigService.lethal_aura
	var half := Vector2(reach * STRETCH, reach)
	var material := ShaderMaterial.new()
	material.shader = AURA
	material.set_shader_parameter("tint", ConfigService.lethal_color)
	material.set_shader_parameter("half_size", half)
	material.render_priority = 1
	var quad := QuadMesh.new()
	quad.size = half * 2.8
	var aura := Shapes.add(parent, quad, Vector3(-direction * shot.radius * 0.6, 0.0, 0.05), material)
	aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if direction < 0.0:
		aura.rotation.y = PI
	# It bursts open as the shot leaves, instead of covering the player at the muzzle.
	aura.scale = Vector3.ONE * 0.35
	aura.create_tween().tween_property(aura, "scale", Vector3.ONE, 0.12)
