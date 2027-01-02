class_name BeamSound
extends Node
## The Hyperbeam's sounds: a full shot's discharge as it opens, and a hum that rises with the beam, on a
## bus of its own that softens its highs and echoes it briefly. A low tone under the hum gives it its body.

const HUM := preload("res://src/player/audio/charge/charge_loop.wav")
const BUS := &"Hyperbeam"

var _player := AudioStreamPlayer.new()
var _shot := ShotSound.new()
var _sub := AudioStreamPlayer.new()


func _ready() -> void:
	_bus()
	var loop := HUM.duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_begin = int(ConfigService.charge_sound_rise_time * loop.mix_rate)
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	_player.stream = loop
	_player.bus = BUS
	add_child(_player)
	add_child(_shot)
	_sub.stream = _tone(ConfigService.chip_values["hyperbeam"]["sub_hz"])
	add_child(_sub)


## From the beam's weakest.
func start() -> void:
	swell(0.0)
	_shot.fire("full")
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy":
		# Past the charge's soft rise, so the hum is heard from the first moment.
		_player.play(ConfigService.charge_sound_rise_time)
		_sub.play()


## `power`, 0 to 1, is the beam's strength.
func swell(power: float) -> void:
	var values: Dictionary = ConfigService.chip_values["hyperbeam"]
	_player.pitch_scale = lerpf(1.2, 2.0, power)
	_player.volume_db = ConfigService.charge_sound_db
	var level := lerpf(values["start_volume_db"], values["volume_db"], pow(power, values["volume_curve"]))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS), level)
	# The sub follows the hum's curve, `sub_db` at the top. It skips the bus: echoes would cancel it.
	_sub.volume_db = float(values["sub_db"]) + level - float(values["volume_db"])
	_sub.pitch_scale = lerpf(1.0, 1.5, power)


func stop() -> void:
	_player.stop()
	_sub.stop()


## The index of the beam's bus, made the first time it is asked for.
func _bus() -> int:
	var bus := AudioServer.get_bus_index(BUS)
	if bus >= 0:
		return bus
	AudioServer.add_bus()
	bus = AudioServer.bus_count - 1
	AudioServer.set_bus_name(bus, BUS)
	var muffle := AudioEffectLowPassFilter.new()
	muffle.cutoff_hz = ConfigService.chip_values["hyperbeam"]["cutoff_hz"]
	muffle.db = AudioEffectFilter.FILTER_24DB
	AudioServer.add_bus_effect(bus, muffle)
	# Two quick repeats and no feedback: a short tail.
	var values: Dictionary = ConfigService.chip_values["hyperbeam"]
	var echo := AudioEffectDelay.new()
	echo.tap1_delay_ms = values["delay_ms"]
	echo.tap1_level_db = values["delay_db"]
	echo.tap2_delay_ms = float(values["delay_ms"]) * 2.0
	echo.tap2_level_db = float(values["delay_db"]) - 6.0
	echo.feedback_active = false
	AudioServer.add_bus_effect(bus, echo)
	return bus


## A looping second of a pure tone at `hz`, in whole cycles so the seam does not click.
func _tone(hz: float) -> AudioStreamWAV:
	var rate := 22050
	var data := PackedByteArray()
	data.resize(rate * 2)
	for index in rate:
		data.encode_s16(index * 2, int(sin(TAU * roundf(hz) * index / rate) * 32767.0))
	var tone := AudioStreamWAV.new()
	tone.format = AudioStreamWAV.FORMAT_16_BITS
	tone.mix_rate = rate
	tone.data = data
	tone.loop_mode = AudioStreamWAV.LOOP_FORWARD
	tone.loop_end = rate
	return tone
