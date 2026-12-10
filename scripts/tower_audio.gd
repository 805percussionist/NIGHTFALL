extends Node
## Original synthesized game cues. Bounded to two voices and spaced globally.
const RATE := 22050
const GLOBAL_GAP := 0.24
const TYPE_GAPS := [0.64,0.95,0.72,1.04]
const LEVELS := [-20.0,-17.0,-21.0,-21.5]
var regular: AudioStreamPlayer
var accent: AudioStreamPlayer
var base_cues: Array[AudioStreamWAV] = []
var cap_cues: Array[AudioStreamWAV] = []
var next_global := 0.0
var next_type := [0.0,0.0,0.0,0.0]
var played := 0

func _ready() -> void:
	regular = AudioStreamPlayer.new()
	accent = AudioStreamPlayer.new()
	add_child(regular)
	add_child(accent)
	for kind in range(TYPE_GAPS.size()):
		base_cues.append(synthesize(kind,false))
		cap_cues.append(synthesize(kind,true))

func tick(delta: float) -> void:
	next_global = maxf(0.0,next_global-delta)
	for i in range(TYPE_GAPS.size()):
		next_type[i] = maxf(0.0,next_type[i]-delta)

func cue(kind: int, cap: bool, enabled: bool) -> bool:
	if kind < 0 or kind >= TYPE_GAPS.size(): return false
	if not enabled or next_global > 0.0 or next_type[kind] > 0.0: return false
	if (cap and accent.playing) or (not cap and (regular.playing or accent.playing)): return false
	var voice := accent if cap else regular
	voice.stream = cap_cues[kind] if cap else base_cues[kind]
	voice.volume_db = LEVELS[kind]+(1.5 if cap else 0.0)
	voice.play()
	next_global = GLOBAL_GAP
	next_type[kind] = TYPE_GAPS[kind]
	played += 1
	return true

func silence() -> void:
	if regular != null: regular.stop()
	if accent != null: accent.stop()
	next_global = 0.0
	next_type = [0.0,0.0,0.0,0.0]

func synthesize(kind: int, cap: bool) -> AudioStreamWAV:
	var duration: float = [0.093,0.22,0.18,0.28][kind] + (0.05 if cap else 0.0)
	var samples := int(duration*RATE)
	var pcm := PackedByteArray()
	pcm.resize(samples*2)
	for i in range(samples):
		var t := float(i)/RATE
		var u: float = t/duration
		var noise := (float((i*7919+1013)%4093)/2046.5)-1.0
		var envelope := smoothstep(0.0,0.018,u)*pow(1.0-u,2.45)
		var sample: float
		match kind:
			0:
				# Dry double contact: brass tick with a muted tail.
				sample = sin(TAU*(460.0*t-980.0*t*t))*0.42+noise*exp(-t*110.0)*0.30
				if cap and t > 0.046:
					sample += sin(TAU*1180.0*t)*exp(-(t-0.046)*52.0)*0.42
			1:
				# Soft low wooden thud, no high cracking transient.
				sample = sin(TAU*(137.0*t-207.0*t*t))*0.53+noise*exp(-t*35.0)*0.13
				if cap and t > 0.075:
					sample += sin(TAU*83.0*t)*exp(-(t-0.075)*23.0)*0.27
			2:
				# Two lightly inharmonic glass notes.
				sample = sin(TAU*720.0*t)*0.36+sin(TAU*1058.0*t)*0.23+sin(TAU*1690.0*t)*0.08
				if cap and t > 0.063:
					sample += sin(TAU*1471.0*t)*exp(-(t-0.063)*24.0)*0.28
			_:
				sample = sin(TAU*(330.0*t+230.0*t*t))*0.30+sin(TAU*(492.0*t+105.0*t*t))*0.23
				if cap: sample += sin(TAU*(682.0*t+160.0*t*t))*0.12
		pcm.encode_s16(i*2,roundi(sample*envelope*26000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = pcm
	return stream
