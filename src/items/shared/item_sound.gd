class_name ItemSound
## Placeholder pickup sound: a short rising arpeggio synthesized here.

const RATE := 22050
const NOTE := 0.07


static func play(parent: Node, pitches: PackedFloat32Array) -> void:
	var data := PackedByteArray()
	var length := int(RATE * NOTE)
	for pitch in pitches:
		for index in length:
			var fade := 1.0 - index / float(length)
			var sample := int(sin(TAU * pitch * index / RATE) * fade * 9000.0)
			data.append(sample & 0xff)
			data.append((sample >> 8) & 0xff)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.finished.connect(player.queue_free)
	parent.add_child(player)
	player.play()
