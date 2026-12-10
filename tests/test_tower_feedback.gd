extends SceneTree

const Feedback := preload("res://scripts/tower_feedback.gd")
const Cue := preload("res://scripts/tower_audio.gd")

func _initialize() -> void:
	call_deferred("run")

func require(ok: bool, message: String) -> bool:
	if not ok:
		push_error(message)
		quit(1)
	return ok

func run() -> void:
	var fx := Feedback.new()
	var forks: Array[Vector2] = [Vector2(56.0,42.0)]
	for i in range(20): fx.record(0,Vector2.ZERO,Vector2(i,25),forks,0.0,true)
	if not require(fx.active.size() == Feedback.LIMIT and fx.active[0].hit.x == 4,"FX queue budget"): return
	fx.record(1,Vector2.ZERO,Vector2.ONE,[],75.0,true)
	fx.record(2,Vector2.ZERO,Vector2.ONE,[],49.0,true)
	fx.tick(0.27)
	if not require(fx.active.size() == 2 and fx.active[0].radius == 75.0,"Distinct visual lifetimes and retained radius"): return
	fx.tick(0.2)
	if not require(fx.active.is_empty(),"FX must age out in prep too"): return
	var audio := Cue.new()
	root.add_child(audio)
	if not require(audio.base_cues.size() == 4 and audio.cap_cues.size() == 4,"Eight synthesis streams"): return
	for i in range(4):
		if not require(not audio.base_cues[i].data.is_empty() and audio.base_cues[i].data != audio.cap_cues[i].data,"Each capstone voice differs"): return
	if not require(not audio.cue(0,false,false) and audio.cue(0,false,true) and not audio.cue(1,true,true),"Respect mute and global gate"): return
	audio.regular.stop()
	audio.tick(Cue.GLOBAL_GAP+0.01)
	if not require(not audio.cue(0,false,true) and audio.cue(1,true,true),"Type cooldown and accent channel"): return
	audio.silence()
	if not require(not audio.accent.playing and not audio.regular.playing,"Silencing both channels"): return
	audio.regular.stream = null
	audio.accent.stream = null
	await create_timer(0.12).timeout
	audio.queue_free()
	print("Tower feedback passed: burst budget, expiry, eight original voices, mute, and rate limits.")
	quit()
