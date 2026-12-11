extends SceneTree

const Towers := preload("res://scripts/tower_defenses.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game = load("res://scenes/homestead.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var hud = game.get_node("HUD")
	game.apply_command("new_campaign")
	game.apply_command("turrets")
	game.apply_command("tower_pad_2")
	var funds: int = game.cash
	var price: int = Towers.PRICES[1]
	hud.tools.tower_fit_1.pressed.emit()
	if game.cash != funds or game.turrets.slots.has(2):
		push_error("Tower preview charged credits or placed a tower")
		quit(1)
		return
	assert(hud.tools.tower_confirm.visible and hud.tools.tower_confirm.text.contains(str(price)))
	assert(game.read_checkpoint().cash == funds)
	hud.tools.tower_cancel.pressed.emit()
	assert(game.cash == funds and game.turrets.slots.is_empty())
	assert(not hud.tools.tower_confirm.visible and not game.apply_command("tower_confirm"))
	hud.tools.tower_fit_1.pressed.emit()
	hud.tools.tower_pad_3.pressed.emit()
	assert(not game.apply_command("tower_confirm") and game.cash == funds)
	hud.tools.tower_pad_2.pressed.emit()
	hud.tools.tower_fit_1.pressed.emit()
	hud.tools.close_turrets.pressed.emit()
	assert(not game.apply_command("tower_confirm") and game.cash == funds)
	game.apply_command("turrets")
	hud.tools.tower_fit_1.pressed.emit()
	hud.tools.tower_confirm.pressed.emit()
	assert(game.cash == funds - price and game.turrets.slots[2].type == 1)
	assert(game.read_checkpoint().cash == funds - price and game.read_checkpoint().turrets.has(2))
	assert(not game.apply_command("tower_confirm") and game.cash == funds - price)
	game.apply_command("tower_pad_3")
	game.apply_command("tower_fit_0")
	var balance := funds - price
	game.cash = 0
	assert(not game.apply_command("tower_confirm") and game.cash == 0 and not game.turrets.slots.has(3))
	game.cash = balance
	game.apply_command("tower_fit_0")
	game.apply_command("deploy")
	assert(game.waves.active and not game.apply_command("tower_confirm") and game.cash == funds - price)
	game.sound.silence()
	game.queue_free()
	await process_frame
	print("Tower purchase preview, cancel, stale selection, confirm, checkpoint and combat guard passed.")
	quit()
