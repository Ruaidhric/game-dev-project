extends Node

func play(stream: AudioStream, volume_db := 0.0, pitch_variation := 0.0) -> void:
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
