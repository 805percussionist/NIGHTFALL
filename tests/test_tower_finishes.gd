extends SceneTree
const Lanes := preload("res://scripts/tower_lanes.gd")
const Turrets := preload("res://scripts/tower_defenses.gd")

func _initialize() -> void:
	call_deferred("run")

func damage(enemy: Dictionary, amount: float, _origin: Vector2) -> void:
	enemy.hp -= amount

func enemy_at(point: Vector2, edge: int) -> Dictionary:
	var out := {"hp":200.0}
	Lanes.begin(out,edge)
	out.pos = point
	return out

func run() -> void:
	var bank := Turrets.new()
	bank.restore({0:{"type":0,"tier":3}})
	assert(bank.slots[0].finish == 0 and bank.owned_finishes.size() == 1)
	var first := enemy_at(Vector2(480,190),0)
	var other := enemy_at(Vector2(480,140),0)
	var pair: Array[Dictionary] = [first,other]
	for i in range(2):
		bank.tick(1.0,pair,damage)
		assert(other.hp == 200.0)
	bank.tick(1.0,pair,damage)
	assert(other.hp < 200.0 and first.hp < other.hp)
	assert(bank.stage_fx[-1].arcs.size() == 1)

	bank.restore({0:{"type":1,"tier":3}})
	first.hp = 200.0
	other.hp = 200.0
	other.pos = Vector2(480,124)
	bank.tick(1.0,pair,damage)
	assert(other.hp < 200.0 and bank.stage_fx[-1].radius > 70.0)

	bank.restore({0:{"type":2,"tier":3}})
	other.pos = Vector2(480,150)
	bank.tick(1.0,pair,damage)
	assert(first.slow_remaining > other.slow_remaining and other.slow_remaining > 0.0)
	assert(not bank.slots[0].has("hp"))
	assert(bank.finish_price(0,1) == 18)
	assert(bank.select_finish(0,1))
	assert(bank.finish_price(0,1) == 0)
	assert(bank.slots[0].tier == 3 and bank.slots[0].type == 2)
	assert(bank.upgrade_fx.size() == 1)
	bank.tick_preparation_effects(0.5)
	assert(bank.upgrade_fx.size() == 1)
	bank.tick_preparation_effects(0.6)
	assert(bank.upgrade_fx.is_empty())
	var saved := bank.snapshot()
	var ids := bank.owned_finishes.keys()
	bank.restore(saved,ids)
	assert(bank.slots[0].finish == 1)
	assert(bank.finish_price(0,1) == 0)

	var game = load("res://scenes/homestead.tscn").instantiate()
	root.add_child(game)
	await process_frame
	assert(game.apply_command("new_campaign"))
	assert(game.apply_command("turrets"))
	assert(game.apply_command("tower_fit_0"))
	assert(game.apply_command("tower_confirm"))
	assert(game.apply_command("tower_finishes"))
	assert(game.get_node("HUD").tray == "tower_finishes")
	var before: int = game.cash
	assert(game.apply_command("tower_finish_2"))
	assert(game.cash == before-24)
	assert(game.read_checkpoint().turrets[0].finish == 2)
	assert(game.read_checkpoint().turret_finishes.has(2))
	assert(game.apply_command("close_tower_finishes"))
	assert(game.get_node("HUD").tray == "turrets")
	assert(game.apply_command("tower_pad_1"))
	assert(game.apply_command("tower_fit_0"))
	assert(game.apply_command("tower_confirm"))
	before = game.cash
	assert(game.apply_command("tower_finish_2"))
	assert(game.cash == before)
	assert(game.apply_command("title"))
	assert(game.apply_command("continue"))
	assert(game.turrets.slots[0].finish == 2 and game.turrets.slots[1].finish == 2)
	assert(game.turrets.slots[0].type == 0 and game.turrets.slots[0].tier == 1)
	game.sound.silence()
	await create_timer(0.24).timeout
	game.queue_free()
	await process_frame
	print("Tier 3 arcs, blasts and chill; cosmetic purchase/equip, inherited saves and upgrade effects passed.")
	quit()
