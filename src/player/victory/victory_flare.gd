extends Node3D
## The salute of a victory: a bright charge leaves the raised cannon, climbs and bursts.

const Pulse := preload("res://src/player/weapon/effects/pulse.gd")

var play_sound := true
var _sound := ShotSound.new()


func _ready() -> void:
	add_child(_sound)


func fire(from: Vector3) -> void:
	var values := ConfigService.victory
	var shot: ShotDefinition = ConfigService.shots.back()
	var spark := Node3D.new()
	add_child(spark)
	spark.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	spark.global_position = from
	Shapes.sphere(spark, 0.09, Vector3.ZERO, CelMaterials.beam(shot.color, 0.8))
	var light := OmniLight3D.new()
	light.light_color = shot.color
	light.light_energy = 1.8
	light.omni_range = 3.0
	light.position = Vector3(0, 0, 0.4)
	spark.add_child(light)
	Pulse.hit(self, from, shot)
	if play_sound:
		_sound.fire(shot.id)
	var tween := spark.create_tween()
	tween.tween_property(spark, "global_position", from + Vector3.UP * values.flare_height, values.flare_time) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(func() -> void:
		Pulse.hit(self, spark.global_position, shot)
		spark.queue_free())
