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

const CAP_NAMES := ["Twin Spark","Aftershock","Cold Snap"]
const CAP_DETAILS := ["Every third shot arcs to a nearby infected","A wider shockwave catches the edges of a pack","Chill ripples to a nearby cluster"]
const FINISH_NAMES := ["Factory","Lantern Lacquer","Moonlit Enamel"]
const FINISH_PRICE := [0,18,24]
const FINISH_COLORS := [Color.WHITE,Color("#ffc080"),Color("#bcb4ff")]
const FINISH_TINTS := [Color.WHITE,Color("#fca56f"),Color("#aaa9fa")]
const FINISH_DETAILS := ["Original colors","Warm amber rails and lacquer","Moon-violet metal and icy trim"]

var slots: Dictionary = {}
var owned_finishes: Dictionary = {0:true}
var upgrade_fx: Array[Dictionary] = []
var stage_fx: Array[Dictionary] = []

func restore(snapshot: Variant, ownership: Variant = null) -> void:
	slots.clear()
	stage_fx.clear()
	upgrade_fx.clear()
	owned_finishes = {0:true}
	if ownership is Array:
		for item in ownership:
			var key := int(item)
			if key > 0 and key < FINISH_NAMES.size(): owned_finishes[key] = true
	if not snapshot is Dictionary: return
	for raw_id in snapshot:
		var id := int(raw_id)
		var saved: Variant = snapshot[raw_id]
		if not saved is Dictionary or id < 0 or id >= Lanes.PAD_COUNT: continue
		var kind := int(saved.get("type",-1))
		if kind < 0 or kind >= NAMES.size(): continue
		var finish := int(saved.get("finish",0))
		slots[id] = {"type":kind,"tier":clampi(int(saved.get("tier",1)),1,MAX_TIER),"cooldown":0.0,"shots":0,"finish":finish if owned_finishes.has(finish) else 0}

func snapshot() -> Dictionary:
	var result := {}
	for id in slots:
		result[id] = {"type":slots[id].type,"tier":slots[id].tier,"finish":slots[id].finish}
	return result

func finish_price(id: int, finish: int) -> int:
	if not slots.has(id) or finish < 0 or finish >= FINISH_NAMES.size(): return -1
	return 0 if owned_finishes.has(finish) else FINISH_PRICE[finish]

func select_finish(id: int, finish: int) -> bool:
	if finish_price(id,finish) < 0 or slots[id].finish == finish: return false
	owned_finishes[finish] = true
	slots[id].finish = finish
	pulse_upgrade(id)
	return true

func pulse_upgrade(id: int) -> void:
	if not slots.has(id): return
	for i in range(upgrade_fx.size()-1,-1,-1):
		if upgrade_fx[i].pad == id: upgrade_fx.remove_at(i)
	upgrade_fx.append({"pad":id,"left":1.04})

func tick_preparation_effects(delta: float) -> void:
	for i in range(upgrade_fx.size()-1,-1,-1):
		upgrade_fx[i].left -= delta
		if upgrade_fx[i].left <= 0: upgrade_fx.remove_at(i)

func build_price(kind: int) -> int:
	return PRICES[kind] if kind >= 0 and kind < PRICES.size() else -1

func upgrade_price(id: int) -> int:
	if not slots.has(id) or int(slots[id].tier) >= MAX_TIER: return -1
	return floori(float(PRICES[slots[id].type])*0.75)+25*int(slots[id].tier)

func place(id: int, kind: int) -> bool:
	if id < 0 or id >= Lanes.PAD_COUNT or slots.has(id) or build_price(kind) < 0: return false
	slots[id] = {"type":kind,"tier":1,"cooldown":0.0,"shots":0,"finish":0}
	pulse_upgrade(id)
	return true

func upgrade(id: int) -> bool:
	if upgrade_price(id) < 0: return false
	slots[id].tier += 1
	pulse_upgrade(id)
	return true

func reset_fire() -> void:
	for id in slots:
		slots[id].cooldown = 0.0
		slots[id].shots = 0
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
		slot.shots = int(slot.shots)+1
		var affected: Array[Dictionary] = [target]
		var visual_arcs: Array[Vector2] = []
		var capstone := rank == MAX_TIER
		var radius := 0.0
		if kind == 0 and capstone and int(slot.shots)%3 == 0:
			var neighbor := _closest_other(enemies,target,72.0)
			if not neighbor.is_empty():
				affected.append(neighbor)
				visual_arcs.append(neighbor.pos)
		elif kind == 1 or (kind == 2 and capstone):
			radius = 40.0+float(rank-1)*7.0 if kind == 1 else 49.0
			if kind == 1 and capstone: radius += 21.0
			for enemy in enemies:
				if is_same(enemy,target): continue
				if hit.distance_squared_to(enemy.pos) <= radius*radius: affected.append(enemy)
		stage_fx.append({"type":kind,"origin":origin,"hit":hit,"left":0.22,"arcs":visual_arcs,"radius":radius,"enhanced":capstone})
		for enemy in affected:
			if kind == 2:
				var duration := 1.15+float(rank-1)*0.33 if is_same(enemy,target) else 0.72
				enemy.slow_remaining = maxf(float(enemy.get("slow_remaining",0.0)),duration)
			var falloff := 0.5 if kind == 0 else (0.62 if kind == 1 else 0.34)
			damage_enemy.call(enemy,shot_power if is_same(enemy,target) else shot_power*falloff,origin)
		if enemies.is_empty(): return

func _closest_other(enemies: Array[Dictionary], primary: Dictionary, range_px: float) -> Dictionary:
	var near := range_px*range_px
	var at: Vector2 = primary.pos
	var best: Dictionary = {}
	for enemy in enemies:
		if enemy.hp <= 0.0 or is_same(primary,enemy): continue
		var distance := at.distance_squared_to(enemy.pos)
		if distance >= near: continue
		near = distance
		best = enemy
	return best

func finish_color(slot: Dictionary) -> Color:
	var id := int(slot.get("finish",0))
	return COLORS[slot.type] if id == 0 else FINISH_COLORS[id]

func draw_mounts(canvas: Node2D, selected: int, placement_mode: bool, mesh_is_visible := false) -> void:
	var font := ThemeDB.fallback_font
	for id in range(Lanes.PAD_COUNT):
		var at := Lanes.pad_position(id)
		var active := slots.has(id)
		var selected_here := selected == id and placement_mode
		var color: Color = finish_color(slots[id]) if active else (Color("#f9c483") if selected_here else Color("#86a6ac"))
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
		if kind == 1:
			var age := 1.0-float(shot.left)/0.22
			canvas.draw_arc(shot.hit,maxf(4.0,age*float(shot.radius)),0.0,TAU,28,color,2.0,true)
			if shot.enhanced: canvas.draw_arc(shot.hit,maxf(3.0,age*float(shot.radius)*0.75),0.0,TAU,22,Color(color,0.52),1.4,true)
		else:
			canvas.draw_line(shot.origin,shot.hit,color,2.2,true)
			for fork in shot.arcs:
				var to: Vector2 = fork
				var from: Vector2 = shot.hit
				var bend := from.lerp(to,0.55)+(to-from).orthogonal().normalized()*7.0
				canvas.draw_polyline(PackedVector2Array([from,bend,to]),Color(0.98,0.89,0.56,color.a),2.8,true)
			if kind == 2 and shot.enhanced:
				canvas.draw_arc(shot.hit,8.0+float(shot.radius)*(1.0-float(shot.left)/0.22),0.0,TAU,20,color,1.8,true)
	for cue in upgrade_fx:
		var id: int = cue.pad
		if not slots.has(id): continue
		var at := Lanes.pad_position(id)
		var age := 1.0-float(cue.left)/1.04
		var tint := Color(finish_color(slots[id]),1.0-age)
		for ring in range(2):
			var offset := age*(23.0+float(ring)*13.0)
			canvas.draw_arc(at,12.0+offset,age*2.6+ring,age*2.6+ring+PI*1.55,30,tint,2.5-float(ring)*0.8,true)
		for lamp in range(5):
			var position := at+Vector2.from_angle(float(lamp)*TAU/5.0+age*1.8)*(8.0+age*30.0)
			canvas.draw_circle(position,2.4*(1.0-age)+0.5,tint,true,-1,true)
