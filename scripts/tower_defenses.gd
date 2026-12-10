extends RefCounted
## Emplacements are protected world fixtures: no HP, no damage or threat hook.
const Lanes := preload("res://scripts/tower_lanes.gd")
const MAX_TIER := 3
const NAMES := ["Repeater","Mortar","Frost"]
const COLORS := [Color("#f6c382"),Color("#ed8f6f"),Color("#8ee2e7")]
const PRICES := [45,75,60]
const RANGE := [162.0,185.0,142.0]
const DAMAGE := [12.0,22.0,5.0]
const COOLDOWN := [0.68,1.56,0.91]
const DESCRIPTIONS := ["Fast single-target shots","Slow blasts damage nearby infected","Chills infected, reducing movement"]

var slots: Dictionary = {}
var stage_fx: Array[Dictionary] = []

func restore(snapshot: Variant) -> void:
	slots.clear()
	stage_fx.clear()
	if not snapshot is Dictionary: return
	for raw_id in snapshot:
		var id := int(raw_id)
		var saved: Variant = snapshot[raw_id]
		if not saved is Dictionary or id < 0 or id >= Lanes.PAD_COUNT: continue
		var kind := int(saved.get("type",-1))
		if kind < 0 or kind >= NAMES.size(): continue
		slots[id] = {"type":kind,"tier":clampi(int(saved.get("tier",1)),1,MAX_TIER),"cooldown":0.0}

func snapshot() -> Dictionary:
	var result := {}
	for id in slots:
		result[id] = {"type":slots[id].type,"tier":slots[id].tier}
	return result

func build_price(kind: int) -> int:
	return PRICES[kind] if kind >= 0 and kind < PRICES.size() else -1

func upgrade_price(id: int) -> int:
	if not slots.has(id) or int(slots[id].tier) >= MAX_TIER: return -1
	return floori(float(PRICES[slots[id].type])*0.75)+25*int(slots[id].tier)

func place(id: int, kind: int) -> bool:
	if id < 0 or id >= Lanes.PAD_COUNT or slots.has(id) or build_price(kind) < 0: return false
	slots[id] = {"type":kind,"tier":1,"cooldown":0.0}
	return true

func upgrade(id: int) -> bool:
	if upgrade_price(id) < 0: return false
	slots[id].tier += 1
	return true

func reset_fire() -> void:
	for id in slots: slots[id].cooldown = 0.0
	stage_fx.clear()

func tick(delta: float, enemies: Array[Dictionary], damage_enemy: Callable) -> void:
	for i in range(stage_fx.size()-1,-1,-1):
		stage_fx[i].left -= delta
		if stage_fx[i].left <= 0.0: stage_fx.remove_at(i)
	for id in range(Lanes.PAD_COUNT):
		if not slots.has(id): continue
		var slot: Dictionary = slots[id]
		slot.cooldown = maxf(0.0,float(slot.cooldown)-delta)
		if slot.cooldown > 0.0: continue
		var kind: int = slot.type
		var rank: int = slot.tier
		var origin := Lanes.pad_position(id)
		var range_px: float = RANGE[kind]+float(rank-1)*13.0
		var target: Dictionary = {}
		var best := -1.0
		for enemy in enemies:
			if enemy.hp <= 0.0 or origin.distance_squared_to(enemy.pos) > range_px*range_px: continue
			var ahead := Lanes.progress(enemy)
			# Frost prefers an unchilled target, if one is available.
			if kind == 2 and float(enemy.get("slow_remaining",0.0)) <= 0.0: ahead += 4.0
			if ahead <= best: continue
			best = ahead
			target = enemy
		if target.is_empty(): continue
		var hit: Vector2 = target.pos
		var shot_power: float = DAMAGE[kind]*(1.0+float(rank-1)*0.36)
		slot.cooldown = COOLDOWN[kind]*(1.0-float(rank-1)*0.11)
		stage_fx.append({"type":kind,"origin":origin,"hit":hit,"left":0.22})
		var affected: Array[Dictionary] = [target]
		if kind == 1:
			var blast_radius := 40.0+float(rank-1)*7.0
			for enemy in enemies:
				if is_same(enemy,target): continue
				if hit.distance_squared_to(enemy.pos) <= blast_radius*blast_radius: affected.append(enemy)
		for enemy in affected:
			if kind == 2: enemy.slow_remaining = maxf(float(enemy.get("slow_remaining",0.0)),1.15+float(rank-1)*0.33)
			damage_enemy.call(enemy,shot_power if is_same(enemy,target) else shot_power*0.62,origin)
		if enemies.is_empty(): return

func draw_mounts(canvas: Node2D, selected: int, placement_mode: bool, mesh_is_visible := false) -> void:
	var font := ThemeDB.fallback_font
	for id in range(Lanes.PAD_COUNT):
		var at := Lanes.pad_position(id)
		var active := slots.has(id)
		var selected_here := selected == id and placement_mode
		var color: Color = COLORS[slots[id].type] if active else (Color("#f9c483") if selected_here else Color("#86a6ac"))
		if not active or not mesh_is_visible:
			canvas.draw_circle(at,15.0,Color("#202a31"),true)
		canvas.draw_arc(at,14.0,0,TAU,20,color,1.65 if active or selected_here else 1.0,true)
		if selected_here:
			var range_effect: float = RANGE[slots[id].type]+(int(slots[id].tier)-1)*13.0 if active else RANGE[0]
			canvas.draw_arc(at,range_effect,0,TAU,55,Color(color,0.38),1.0,true)
		if active:
			if not mesh_is_visible:
				for k in range(int(slots[id].tier)):
					canvas.draw_circle(at+Vector2((k-1)*5,6),1.6,color,true)
				var width := 12.0 if int(slots[id].type) == 1 else 8.0
				canvas.draw_rect(Rect2(at-Vector2(width*0.5,11.0),Vector2(width,13.0)),color)
		else:
			canvas.draw_line(at-Vector2(4,0),at+Vector2(4,0),color,1.1,true)
			canvas.draw_line(at-Vector2(0,4),at+Vector2(0,4),color,1.1,true)
		canvas.draw_string(font,at+Vector2(-7.0,28.0),Lanes.PAD_TAGS[id],HORIZONTAL_ALIGNMENT_LEFT,-1,11,color)
	for shot in stage_fx:
		var kind: int = shot.type
		var color := Color(COLORS[kind],clampf(float(shot.left)/0.22,0.0,1.0))
		if kind == 1: canvas.draw_arc(shot.hit,8.0+(0.22-float(shot.left))*125.0,0.0,TAU,22,color,2.0,true)
		else: canvas.draw_line(shot.origin,shot.hit,color,2.2,true)
