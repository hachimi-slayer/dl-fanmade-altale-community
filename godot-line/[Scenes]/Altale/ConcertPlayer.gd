extends Player

func _play_music(startTime: float) -> void:
	if not SoundTrack:
		return
	SoundTrack.volume_db = linear_to_db(maxf(musicVolume,.001))-3.
	var lead := AudioServer.get_output_latency()+AudioServer.get_time_to_next_mix()
	SoundTrack.play(maxf(0.,startTime+lead))
