extends SceneTree
const Art := preload("res://scripts/infected_art.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	assert(Art.REUSE_ATLAS.get_size() == Vector2(1248,384))
	var baked: Image = Art.REUSE_ATLAS.get_image()
	assert(baked.get_pixel(0,0).a == 0.0)
	for skin in range(4):
		var reference: PackedByteArray
		for frame in range(13):
			var tile := baked.get_region(Rect2i(frame*96,skin*96,96,96))
			assert(tile.get_used_rect().size.y >= 12)
			if frame == 0: reference = tile.get_data()
			if frame == 3 or frame == 8 or frame == 12: assert(tile.get_data() != reference)
	for wave in range(1,51):
		for index in range(120):
			assert(Art.look_for(0,wave,index) in [Art.VisualSkin.LEGACY,Art.VisualSkin.WOMAN])
			assert(Art.look_for(1,wave,index) in [Art.VisualSkin.LEGACY,Art.VisualSkin.RUNNER])
			var boss := Art.look_for(2,wave,index)
			assert((boss == Art.VisualSkin.LEGACY) == (wave not in [20,30,40,50]))
	var game := preload("res://scenes/homestead.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.sound.muted = true
	assert(game.apply_command("new_campaign"))
	assert(game.apply_command("deploy"))
	# Drive the live final-spawn path for each existing boss round.
	for wave in [10,20,30,40,50]:
		game.enemies.clear()
		game.pending = 1
		game.spawn_clock = 0
		game.fire_clock = 2.0
		game.waves.wave = wave
		game.waves.active = true
		game.waves.remaining = 2
		game.tick_combat(0.016)
		assert(game.pending == 0 and game.enemies.size() == 1)
		var enemy: Dictionary = game.enemies.front()
		assert(enemy.kind == 2 and enemy.skin == Art.look_for(2,wave,0))
		assert(is_equal_approx(enemy.hp,(20.0+wave*2.0)*3.0))
		game._damage_infected(enemy,10000.0,Vector2.ZERO,false)
		assert(game.infected_falls[-1].skin == enemy.skin)
	game.free()
	await process_frame
	print("Uploaded infected verified: 52 transparent animated frames, unchanged melee archetypes, reserved boss slots and matching falls.")
	quit()
