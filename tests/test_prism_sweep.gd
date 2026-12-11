extends SceneTree
const Prism := preload("res://scripts/prism_sweep.gd")
const Lanes := preload("res://scripts/tower_lanes.gd")
const Towers := preload("res://scripts/tower_defenses.gd")
const Skins := preload("res://scripts/tower_skins.gd")

func _initialize() -> void:
	call_deferred("run")

func damage(foe: Dictionary, amount: float, _origin: Vector2) -> void:
	foe.hp -= amount

func run() -> void:
	var origin := Vector2.ZERO
	var inline_foe := {"pos":Vector2(116,0),"hp":100.0}
	var behind := {"pos":Vector2(-75,5),"hp":100.0}
	var far := {"pos":Vector2(215,0),"hp":100.0}
	var enemies: Array[Dictionary] = [inline_foe,behind,far]
	var slot := {"tier":1,"shots":0,"cooldown":0.0}
	Prism.begin(slot,origin,inline_foe.pos)
	Prism.tick(slot,origin,0.2,enemies,damage,Callable())
	assert(inline_foe.hp == 100.0 and slot.prism.phase == 0)
	for i in range(25): Prism.tick(slot,origin,0.1,enemies,damage,Callable())
	assert(inline_foe.hp < 100.0 and behind.hp == 100.0 and far.hp == 100.0)
	assert(slot.prism.is_empty() and slot.cooldown > 0.0)
	for i in range(2):
		assert(Prism.SWEEP_DEGREES[i+1]/Prism.SWEEP_SECONDS[i+1] > Prism.SWEEP_DEGREES[i]/Prism.SWEEP_SECONDS[i])
		assert(Prism.HALF_WIDTH[i+1] > Prism.HALF_WIDTH[i])
	var final_phase := {"phase":1,"left":0.08}
	assert(Prism.beam_width(final_phase,2) > Prism.HALF_WIDTH[2])

	var bank := Towers.new()
	bank.restore({0:{"type":Prism.KIND,"tier":2},1:{"type":Prism.KIND,"tier":2}})
	assert(bank.snapshot()[0].type == Prism.KIND)
	var crossing := Vector2(480,254)
	var exposed := {"pos":crossing,"hp":100.0}
	var bystanders: Array[Dictionary] = [exposed]
	for id in bank.slots:
		var cell: Dictionary = bank.slots[id]
		Prism.begin(cell,Lanes.pad_position(id),crossing)
		cell.prism.phase = 1
		cell.prism.left = Prism.SWEEP_SECONDS[1]*0.5
	bank._prism_crossings(bystanders,damage)
	assert(exposed.hp == 89.0 and bank.crossing_fx.size() == 1)
	assert(Vector2(bank.crossing_fx[0].at).distance_to(crossing) < 0.1)
	bank._prism_crossings(bystanders,damage)
	assert(exposed.hp == 89.0 and bank.crossing_fx.size() == 1)
	bank.reset_fire()
	assert(bank.crossing_fx.is_empty() and bank.slots[1].prism.is_empty())
	assert(not bank.slots[0].has("hp"))
	var model := Skins.new().prism_mount(3,2)
	assert(model.get_child_count() == 5)
	model.free()

	var game = load("res://scenes/homestead.tscn").instantiate()
	root.add_child(game)
	await process_frame
	assert(game.apply_command("new_campaign"))
	assert(game.apply_command("turrets"))
	assert(not game.get_node("HUD").tools.tower_fit_3.disabled)
	assert(game.apply_command("tower_fit_3"))
	assert(game.apply_command("tower_confirm"))
	assert(game.read_checkpoint().turrets[0].type == 3)
	assert(game.turret_skins != null)
	game.sound.silence()
	await create_timer(0.25).timeout
	game.queue_free()
	await process_frame
	print("Prism charge, width, sweep speed, out-of-range misses, one-shot pair crossing, purchase and checkpoint passed.")
	quit()
