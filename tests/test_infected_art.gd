extends SceneTree
const Art := preload("res://scripts/infected_art.gd")

class Showcase extends Node2D:
	var creatures: Array[Dictionary] = []
	var falls: Array[Dictionary] = []
	var draw_calls := 0
	func _draw() -> void:
		for e in creatures: Art.draw_enemy(self,e)
		for f in falls: Art.draw_fall(self,f)
		draw_calls += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	assert(Art.ATLAS.get_size() == Vector2(936,216))
	var preview := Showcase.new()
	root.add_child(preview)
	for kind in range(3):
		var enemy := Art.create(Vector2(120+kind*75,180),30,kind,0.0)
		var untouched_position: Vector2 = enemy.pos
		assert(Art.frame_for(enemy) == 1)
		Art.animate(enemy,Vector2(-4,2),true,0.14)
		assert(enemy.facing == -1.0)
		assert(enemy.gait > 0.0)
		assert(Art.frame_for(enemy) in range(1,7))
		Art.animate(enemy,Vector2(0,4),false,0.04)
		assert(enemy.facing == -1.0)
		assert(Art.frame_for(enemy) == 7)
		Art.strike(enemy,Vector2(5,0))
		assert(is_equal_approx(enemy.hit,Art.HIT_TIME))
		assert(enemy.kick == Vector2.RIGHT)
		assert(enemy.pos == untouched_position and enemy.hp == 30)
		preview.creatures.append(enemy)
		preview.falls.append({"pos":enemy.pos+Vector2(0,85),"kind":kind,"facing":1.0,"kick":Vector2.RIGHT,"age":0.34})
	preview.queue_redraw()
	await process_frame
	await process_frame
	assert(preview.draw_calls > 0)
	var game := preload("res://scenes/homestead.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.sound.muted = true
	assert(game.apply_command("new_campaign"))
	assert(game.apply_command("deploy"))
	# Use the same damage/fire/update path as the live scene.
	game.pending = 0
	var e := Art.create(game.survivor+Vector2(55,4),99.0,2,0)
	game.enemies.append(e)
	game.tick_combat(0.016)
	assert(is_equal_approx(e.hp,75.0))
	assert(e.hit > 0.0)
	assert(game.infected_falls.is_empty())
	game.fire_clock = 0.0
	e.hp = 1
	game.tick_combat(0.016)
	assert(game.enemies.is_empty())
	assert(game.stats.kills == 1)
	assert(game.infected_falls.size() == 1)
	game.age_infected_falls(Art.FALL_TIME+0.01)
	assert(game.infected_falls.is_empty())
	print("Infected smoke passed: all 3 art rows, gait, facing, attack, visual recoil, combat damage/kill and transient fall.")
	root.remove_child(game)
	game.free()
	preview.free()
	quit()
