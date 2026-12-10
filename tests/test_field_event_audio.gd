extends SceneTree
const FieldAudio := preload("res://scripts/field_event_audio.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, description: String) -> void:
	if not ok:
		failures += 1
		push_error(description)

func run() -> void:
	var audio := FieldAudio.new()
	root.add_child(audio)
	check(audio.streams.size() == 10,"All ten audition cues must import")
	check(audio.voices.size() == 2,"Field cues have exactly two audio voices")
	for key in audio.CLIPS:
		check(not audio.cue(key,false),"Muted/suspended event must be refused: "+key)
		check(audio.cue(key),"Expected a playable cue: "+key)
		check(not audio.cue(key),"Repeated event must obey local cooldown: "+key)
		if audio.streams.has(key):
			var stream: AudioStreamOggVorbis = audio.streams[key]
			check(not stream.loop and stream.get_length() <= 2.6,"Cue must be bounded and nonlooping: "+key)
		audio.silence()
	check(audio.cue("killconfirmed"),"Normal cue starts")
	check(not audio.cue("turbo"),"Normal cue respects shared spacing")
	check(audio.cue("powerdown"),"Defeat/breach priority bypasses ordinary spacing")
	audio.silence()
	for voice in audio.voices:
		check(not voice.playing,"Silence must stop in-flight cues")
	for voice in audio.voices:
		voice.stream = null
	await create_timer(0.35).timeout
	audio.queue_free()
	await process_frame
	print("Field event sound checks complete: %d failures." % failures)
	quit(1 if failures else 0)
