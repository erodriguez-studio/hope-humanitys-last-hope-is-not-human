class_name SpinnerSound
## The spinner's rotor, which winds up to attack, and the screech and slash laid over it, which echo.

const STREAMS := {
	"hum": preload("hum.wav"),
	"windup": preload("windup.wav"),
	"dash": preload("dash.wav"),
}
const BUS := &"Spinner"


static func create() -> EnemySound:
	_bus()
	var sound := EnemySound.new(STREAMS, ConfigService.enemy_sound_db.get("spinner", {}), ["hum"])
	sound.send("windup", BUS)
	sound.send("dash", BUS)
	return sound


## The bus with the echo, made the first time a spinner needs it.
static func _bus() -> void:
	if AudioServer.get_bus_index(BUS) >= 0:
		return
	AudioServer.add_bus()
	var bus := AudioServer.bus_count - 1
	AudioServer.set_bus_name(bus, BUS)
	# Two repeats and no feedback.
	var values := ConfigService.spinner
	var echo := AudioEffectDelay.new()
	echo.tap1_delay_ms = values.echo_delay * 1000.0
	echo.tap1_level_db = -values.echo_fade_db
	echo.tap2_delay_ms = values.echo_delay * 2000.0
	echo.tap2_level_db = -values.echo_fade_db * 2.0
	echo.feedback_active = false
	AudioServer.add_bus_effect(bus, echo)
