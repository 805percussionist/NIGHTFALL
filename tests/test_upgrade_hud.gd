extends SceneTree
## Checks the actual Homestead controller and HUD together, not a cosmetic fixture.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://scenes/homestead.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.sound.muted = true
	assert(game.apply_command("new_campaign"))
	assert(game.apply_command("kit"))
	var hud = game.get_node("HUD")
	assert(hud.upgrade_header.text.begins_with("160 CR"))
	assert(hud.upgrade_values.damage.text == "24 → 30")
	assert(game.apply_command("damage"))
	assert(game.cash == 135 and hud.upgrade_values.damage.text == "30 → 36")
	assert(hud.upgrade_values.rate.text == "0.42 → 0.35 s")
	assert(game.apply_command("rate"))
	assert(game.cash == 105 and hud.upgrade_values.rate.text == "0.35 → 0.29 s")
	game.cash = 5
	game.refresh()
	assert(hud.tools.armor.disabled and hud.upgrade_states.armor.text == "Need +30 CR")
	game.armor = 0.64
	game.refresh()
	assert(hud.tools.armor.disabled and hud.tools.armor.text == "MAXED")
	assert(hud.upgrade_values.armor.text == "64%")
	game.shot_interval = 0.14
	game.refresh()
	assert(hud.tools.rate.disabled and hud.tools.rate.text == "MAXED")
	game.cash = 99
	hud.tools.kit_to_ops.pressed.emit()
	assert(hud.tray == "build")
	assert(hud.build_states[0].text.begins_with("TIER 0"))
	assert(game.apply_command("build_0"))
	assert(hud.build_buttons[0].disabled)
	assert(hud.build_states[0].text.ends_with("BUILDING"))
	game.tick_jobs(10.0)
	game.refresh()
	assert(hud.build_states[0].text.begins_with("TIER 1"))
	hud.tools.ops_to_kit.pressed.emit()
	assert(hud.tray == "kit")
	game.sound.silence()
	await create_timer(0.3).timeout
	game.queue_free()
	await process_frame
	await process_frame
	print("Upgrade HUD passed live projections, price debits, affordability, caps, and construction navigation.")
	quit()
