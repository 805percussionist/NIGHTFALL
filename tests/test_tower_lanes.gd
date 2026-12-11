extends SceneTree
const Lanes := preload("res://scripts/tower_lanes.gd")
const Turrets := preload("res://scripts/tower_defenses.gd")
const HOME := Vector2(480,350)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var sample := {}
	for edge in range(4):
		var route := Lanes.path(edge)
		for i in range(route.size()):
			assert((route[i]+Lanes.path(edge+2)[i]).is_equal_approx(HOME*2.0))
		Lanes.begin(sample,edge)
		assert(sample.pos == route[0])
		var result := Lanes.advance(sample,250.0,3.0,true)
		assert(result.contact == 1 and sample.pos == route[2])
		result = Lanes.advance(sample,250.0,0.1,false)
		assert(result.contact == 0 and Lanes.progress(sample) > 2.0)
		result = Lanes.advance(sample,250.0,1.0,true)
		assert(result.contact == 2 and sample.pos == route[3])
	for i in range(Lanes.PAD_COUNT):
		assert(Lanes.pad_position(i) != Lanes.pad_position((i+1)%Lanes.PAD_COUNT))

	var bank := Turrets.new()
	var stock := {"2":{"type":1,"tier":2},4:{"type":2,"tier":1},6:{"type":0,"tier":3}}
	bank.restore(stock)
	assert(bank.slots.size() == 3)
	for id in bank.slots: assert(not bank.slots[id].has("hp"))
	var east_foe := {"hp":65.0}
	var east_foe2 := {"hp":65.0}
	var south_foe := {"hp":65.0}
	var west_foe := {"hp":65.0}
	Lanes.begin(east_foe,1)
	Lanes.begin(east_foe2,1)
	Lanes.begin(south_foe,2)
	Lanes.begin(west_foe,3)
	east_foe.pos = Vector2(775,350)
	east_foe2.pos = Vector2(795,350)
	south_foe.pos = Vector2(480,562)
	west_foe.pos = Vector2(168,350)
	var group: Array[Dictionary] = [east_foe,east_foe2,south_foe,west_foe]
	bank.tick(0.1,group,func(enemy: Dictionary, damage: float, _from: Vector2): enemy.hp -= damage)
	assert(east_foe.hp < 65.0 and east_foe2.hp < 65.0)
	assert(south_foe.slow_remaining > 0.0 and south_foe.hp < 65.0)
	assert(west_foe.hp < 65.0)
	assert(bank.stage_fx.size() == 3)
	assert(bank.snapshot()[2].tier == 2)
	assert(bank.upgrade(2) and not bank.upgrade(2))
	assert(bank.snapshot()[2].tier == 3)

	var game = load("res://scenes/homestead.tscn").instantiate()
	root.add_child(game)
	await process_frame
	assert(game.apply_command("new_campaign"))
	assert(game.turrets.slots.is_empty())
	assert(game.apply_command("turrets"))
	assert(game.get_node("HUD").tray == "turrets")
	var live_hud = game.get_node("HUD")
	assert(live_hud.pages.turrets.get_index() == live_hud.ui.get_child_count()-1)
	assert(game.apply_command("tower_pad_2"))
	var starting_cash: int = game.cash
	assert(game.apply_command("tower_fit_1"))
	assert(game.apply_command("tower_confirm"))
	assert(game.cash == starting_cash-Turrets.PRICES[1])
	assert(not game.apply_command("tower_fit_0"))
	assert(game.apply_command("turret_upgrade"))
	assert(game.read_checkpoint().turrets[2].tier == 2)
	assert(game.apply_command("deploy"))
	assert(not game.apply_command("tower_fit_2"))
	for tick in range(1300):
		if not game.waves.active or game.health <= 0.0: break
		game.tick_combat(0.1)
	assert(game.last_report.kills == 8 and game.last_report.earned == 35)
	assert(game.turrets.slots[2].tier == 2 and not game.turrets.slots[2].has("hp"))
	game.sound.silence()
	await create_timer(0.24).timeout
	game.queue_free()
	await process_frame
	print("Mirrored lanes, gate/breach/repair path, three turret types, tiers, protected mounts, checkpoint and night 1 clear passed.")
	quit()
