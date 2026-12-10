extends Node
# Day, sunset and night are mixed as separate layers. No external services at runtime.
const FOLDER := "res://assets/audio/"
const SILENT := -80.0
const Dawn := preload("res://scripts/dawn_timing.gd")
const LOCAL_DAWN := "user://licensed_dawn.ogg"
var dawn_elapsed := Dawn.FULL_DAY
var day: AudioStreamPlayer
var birds: AudioStreamPlayer
var fog: AudioStreamPlayer
var alarm: AudioStreamPlayer
var creature: AudioStreamPlayer
var effects: Array[AudioStream] = []
var bird_order: Array[AudioStream] = []
var bird_cursor := -1
var last_fx := -1
var next_fx := 0.0
var rng := RandomNumberGenerator.new()
var night := false
var suspended := false
var muted := false
var alarm_count := 0
var creature_count := 0

func _ready() -> void:
	rng.randomize()
	day = make_player("lantern_day", true)
	if OS.is_debug_build() and FileAccess.file_exists(LOCAL_DAWN):
		var licensed_cue := AudioStreamOggVorbis.load_from_file(LOCAL_DAWN)
		if licensed_cue != null:
			licensed_cue.loop = true
			day.stream = licensed_cue
	birds = make_player("", false)
	fog = make_player("fog_bed", true)
	alarm = make_player("shelter_alarm", false)
	creature = make_player("", false)
	for i in range(3):
		bird_order.append(open_stream("birds_%d" % i))
	bird_order.shuffle()
	for key in ["groan_0","groan_1","groan_2","groan_3","shriek_0","shriek_1"]:
		effects.append(open_stream(key))
	birds.finished.connect(next_bird)

func open_stream(key: String) -> AudioStream:
	return load(FOLDER+key+".ogg") as AudioStream

func make_player(key: String, loop: bool) -> AudioStreamPlayer:
	var out := AudioStreamPlayer.new()
	out.volume_db = SILENT
	add_child(out)
	if not key.is_empty():
		out.stream = open_stream(key)
		if loop and out.stream is AudioStreamOggVorbis:
			out.stream.loop = true
	return out

func next_bird() -> void:
	if night or suspended or muted or dawn_elapsed < Dawn.BIRDS_ENTER or bird_order.is_empty(): return
	var index := (bird_cursor+1)%bird_order.size()
	bird_cursor = index
	birds.stream = bird_order[index]
	birds.pitch_scale = rng.randf_range(0.98,1.02)
	birds.volume_db = Dawn.bird_db(dawn_elapsed)
	birds.play()

func start_day() -> void:
	night = false
	suspended = false
	day.stream_paused = false
	fog.stream_paused = false
	birds.stream_paused = false
	alarm.stream_paused = false
	creature.stream_paused = false
	alarm.stop()
	creature.stop()
	dawn_elapsed = 0.0
	birds.stop()
	birds.volume_db = SILENT
	if not muted:
		day.volume_db = Dawn.cue_db(dawn_elapsed)
		day.play()
		if not fog.playing: fog.play()

func start_siege() -> void:
	night = true
	birds.stop()
	birds.volume_db = SILENT
	next_fx = 2.7
	if not muted:
		if not fog.playing: fog.play()
		alarm.volume_db = -1.0
		alarm.play()
	alarm_count += 1

func set_suspended(on: bool) -> void:
	suspended = on
	for audio in [day,birds,fog,alarm,creature]:
		audio.stream_paused = on

func silence() -> void:
	for audio in [day,birds,fog,alarm,creature]:
		audio.stop()
		audio.volume_db = SILENT
	suspended = false

func update_mix(delta: float, darkness: float, crowd: int) -> void:
	if suspended: return
	if not night:
		dawn_elapsed = minf(Dawn.FULL_DAY,dawn_elapsed+delta)
		if muted: return
		day.volume_db = Dawn.cue_db(dawn_elapsed)
		if not birds.playing: next_bird()
		if birds.playing: birds.volume_db = Dawn.bird_db(dawn_elapsed)
		fog.volume_db = move_toward(fog.volume_db,Dawn.wind_db(dawn_elapsed),delta*16.0)
		if fog.volume_db <= SILENT and fog.playing: fog.stop()
		return
	if muted: return
	day.volume_db = move_toward(day.volume_db,SILENT,delta*(32+20*darkness))
	if day.volume_db <= SILENT and day.playing: day.stop()
	fog.volume_db = move_toward(fog.volume_db,lerpf(-28.0,-11.0,darkness),delta*29.0)
	next_fx -= delta
	if next_fx > 0 or creature.playing or effects.is_empty(): return
	if crowd <= 0:
		next_fx = 1.5
		return
	var pick := rng.randi_range(0,3)
	if darkness > 0.24 and rng.randf() < 0.22: pick = rng.randi_range(4,5)
	if pick == last_fx: pick = (pick+1)%effects.size()
	last_fx = pick
	creature.stream = effects[pick]
	creature.pitch_scale = rng.randf_range(0.83,1.11)
	creature.volume_db = (-9.0 if pick >= 4 else -12.0)+clampf(crowd*0.22,0.0,2.0)
	creature.play()
	creature_count += 1
	next_fx = rng.randf_range(2.6,6.3) if crowd >= 4 else rng.randf_range(4.2,8.6)
