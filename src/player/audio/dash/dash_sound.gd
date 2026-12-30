class_name DashSound
extends AudioStreamPlayer
## The thruster burst as a dash starts, on the ground or in the air.


func _ready() -> void:
	stream = preload("dash.wav")
	volume_db = ConfigService.dash_sound_db


func burst() -> void:
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy":
		play()
