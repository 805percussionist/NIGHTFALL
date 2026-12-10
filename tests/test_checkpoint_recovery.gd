extends SceneTree
const MAIN = preload("res://scenes/homestead.tscn")
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var game := MAIN.instantiate()
	root.add_child(game)
	game.set_process(false)
	assert(game.apply_command("new_campaign"))
	game.post = 5
	game.survivor = Vector2(10,20)
	game.flash = 2
	game.shield_engaged = true
	game.notice = "old notice"
	game.visual_clock = 123
	game.hud.show_cinematic(true)
	game.reset_run({"tiers":[-9,99,2],"jobs":{"99":{"duration":8,"left":3},"2":{"duration":8,"left":99}},"report":"invalid"})
	assert(game.post == 1 and game.survivor == game.POSTS[1])
	assert(game.flash == 0 and not game.shield_engaged and game.notice.is_empty())
	assert(game.visual_clock == 0 and not game.hud.cinematic)
	assert(game.tiers == [0,5,2,0,1])
	assert(game.jobs.size() == 1 and game.jobs[2].left == 8)
	assert(game.last_report.is_empty())
	game.reset_run({"tiers":"invalid","jobs":"invalid"})
	assert(game.tiers == [0,0,0,0,1] and game.jobs.is_empty())
	game.free()
	await process_frame
	print("Checkpoint recovery passed: fresh-run transient reset, clamped tiers, validated construction jobs, malformed report.")
	quit()
