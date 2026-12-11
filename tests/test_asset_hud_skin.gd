extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game = load("res://scenes/homestead.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var hud = game.get_node("HUD")
	game.apply_command("new_campaign")
	if hud.ui.get_node_or_null("CombatStatusPlate") == null:
		push_error("The combat HUD has not installed the DRIFTWORKS plate")
		quit(1)
		return
	var combat = hud.ui.get_node("CombatStatusPlate").get_theme_stylebox("panel")
	var menu = hud.pages.turrets.get_theme_stylebox("panel")
	assert(combat is StyleBoxTexture and combat.texture is AtlasTexture)
	assert(menu is StyleBoxTexture and menu.texture is AtlasTexture and menu.texture.region != combat.texture.region)
	assert(str(hud.tools.camera.icon.resource_path).ends_with("camera.svg"))
	assert(hud.tools.build.get_theme_stylebox("normal") is StyleBoxTexture)
	assert(hud.tools.close_turrets.get_theme_stylebox("normal") is StyleBoxTexture)
	assert(hud.readout.hp_bar.get_theme_stylebox("fill") is StyleBoxTexture)
	assert(hud.ui.get_node("CombatVitalsPlate").position.y >= 395)
	assert(game.apply_command("turrets") and hud.pages.turrets.visible)
	var start: int = game.cash
	hud.tools.tower_fit_0.pressed.emit()
	assert(game.cash == start and game.turrets.slots.is_empty() and hud.tools.tower_confirm.visible)
	hud.tools.tower_cancel.pressed.emit()
	assert(game.cash == start and not hud.tools.tower_confirm.visible)
	assert(game.apply_command("cinema") and not hud.ui.visible and hud.restore.visible)
	assert(game.apply_command("cinema") and hud.ui.visible)
	game.sound.silence()
	await create_timer(0.24).timeout
	game.queue_free()
	await process_frame
	print("DRIFTWORKS combat, Aurora menus, Lucide icon, confirm/cancel and cinematic HUD passed.")
	quit()
