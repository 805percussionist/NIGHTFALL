extends SceneTree
# Repeatable, actual game ticks; no changes are made to live device saves.
const MAIN := preload("res://scenes/homestead.tscn")
const DT := 1.0/30.0
const SCENARIOS := [Vector3i(1,0,0),Vector3i(2,0,0),Vector3i(5,1,0),Vector3i(10,3,1),Vector3i(25,7,3),Vector3i(50,12,6)]

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var output: Array[Dictionary] = []
	for spec in SCENARIOS:
		var game = MAIN.instantiate()
		root.add_child(game)
		game.set_process(false)
		await process_frame
		assert(game.apply_command("new_campaign"))
		game.waves.wave = spec.x-1
		game.damage += spec.y*6
		game.armor = spec.z*0.08
		game.shot_interval = maxf(0.18,0.42*pow(0.83,spec.z))
		seed(568147+spec.x)
		assert(game.apply_command("deploy"))
		var peak := 0
		var quiet := 0.0
		var biggest_gap := 0.0
		var first_contact := -1.0
		var first_wall := -1.0
		var count := 0
		for step in range(14000):
			if not game.waves.active or game.health <= 0: break
			game._process(DT)
			count = step+1
			peak = maxi(peak,game.enemies.size())
			if game.stats.damage_dealt > 0 and first_contact < 0: first_contact = count*DT
			if game.wall < 99.99 and first_wall < 0: first_wall = count*DT
			if game.enemies.is_empty() and game.pending > 0:
				quiet += DT
				biggest_gap = maxf(biggest_gap,quiet)
			else:
				quiet = 0.0
		var result := {"wave":spec.x,"clear":not game.waves.active,"seconds":snappedf(count*DT,0.1),"first_shot":snappedf(first_contact,0.1),"first_wall":snappedf(first_wall,0.1),"peak":peak,"empty_gap":snappedf(biggest_gap,0.1),"wall":snappedf(game.wall,0.1),"health":snappedf(game.health,0.1),"kills":game.stats.kills,"rewards":game.stats.rewards}
		print("WAVE ",JSON.stringify(result))
		output.append(result)
		game.sound.silence()
		await create_timer(0.24).timeout
		game.queue_free()
		await process_frame
		await process_frame
	if "--assert-paced" in OS.get_cmdline_user_args():
		assert(output[0].clear and output[0].rewards == 35 and output[0].kills == 8 and output[0].seconds > 20.0 and output[0].seconds < 30.0)
		assert(output[1].clear and output[1].peak >= 3 and output[1].empty_gap < 6.0)
		assert(output[2].clear and output[2].peak >= 3)
		assert(output[3].peak >= 4)
		for result in output: assert(result.peak <= 24)
	quit()
