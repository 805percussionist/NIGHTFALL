extends Node
## Finite user-selected field cues. Two voices, global spacing, per-event caps.
const VOICE_COUNT := 2
const CLIPS := {
	"powerdown":[-13.0, 2.0, 3],
	"shieldhit":[-21.0, 2.4, 1],
	"snaploop":[-16.5, 2.1, 2],
	"powerup":[-15.5, 0.75, 2],
	"deathboom":[-11.0, 10.0, 4],
	"teleport":[-15.0, 0.75, 2],
	"killconfirmed":[-20.0, 4.0, 1],
	"recharge":[-17.5, 0.85, 2],
	"turbo":[-23.0, 5.0, 1],
	"shieldloop":[-21.5, 4.0, 2],
}
var streams: Dictionary = {}
var voices: Array[AudioStreamPlayer] = []
var priority: Array[int] = [0,0]
var locks: Dictionary = {}
var global_wait := 0.0
var played := 0

func _ready() -> void:
	for key in CLIPS:
		var path := "res://assets/audio/field_events/%s.ogg" % key
		if ResourceLoader.exists(path):
			var stream := load(path) as AudioStreamOggVorbis
			if stream != null:
				stream.loop = false
				streams[key] = stream
	for i in range(VOICE_COUNT):
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)

func tick(delta: float) -> void:
	global_wait = maxf(0.0,global_wait-delta)
	for key in locks.keys():
		locks[key] = maxf(0.0,float(locks[key])-delta)

func cue(key: String, enabled: bool = true) -> bool:
	if not enabled or not streams.has(key) or float(locks.get(key,0.0)) > 0.0:
		return false
	var profile: Array = CLIPS[key]
	var rank := int(profile[2])
	if global_wait > 0.0 and rank < 3: return false
	var pick := -1
	for i in range(voices.size()):
		if not voices[i].playing:
			pick = i
			break
		if priority[i] < rank and (pick < 0 or priority[i] < priority[pick]):
			pick = i
	if pick < 0: return false
	voices[pick].stop()
	voices[pick].stream = streams[key]
	voices[pick].volume_db = float(profile[0])
	priority[pick] = rank
	voices[pick].play()
	global_wait = 0.27
	locks[key] = float(profile[1])
	played += 1
	return true

func silence() -> void:
	for voice in voices:
		voice.stop()
	locks.clear()
	global_wait = 0.0
