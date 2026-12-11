extends Node2D
const Atmosphere = preload("res://scripts/battle_atmosphere.gd")
var air := Atmosphere.new()
const AtmosphereArt := preload("res://scripts/atmosphere_art.gd")
var atmosphere_art := AtmosphereArt.new()
const Soundscape = preload("res://scripts/soundscape.gd")
var sound := Soundscape.new()
var visual_clock := 0.0
const Report = preload("res://scripts/after_action.gd")
const HOME := Vector2(480,350)
const TowerLanes := preload("res://scripts/tower_lanes.gd")
const Defenses := preload("res://scripts/tower_defenses.gd")
var turrets := Defenses.new()
var event_audio := preload("res://scripts/field_event_audio.gd").new()
var shield_engaged := false
var tower_audio := preload("res://scripts/tower_audio.gd").new()
var turret_skins := preload("res://scripts/tower_skins.gd").new()
var turret_selected := 0
const POSTS := [Vector2(340,440),Vector2(480,464),Vector2(620,440),Vector2(650,350),Vector2(620,263),Vector2(480,249),Vector2(340,263),Vector2(310,350)]
const SAVE := "user://nightfall_checkpoint.cfg"
var on_title := true
var has_save := false
var stats = Report.new()
var enemies: Array[Dictionary] = []
const WorldArt := preload("res://scripts/world_art.gd")
var world_art := WorldArt.new()
const CompoundMeshes := preload("res://scripts/compound_meshes.gd")
var compound_meshes := CompoundMeshes.new()
const InfectedArt := preload("res://scripts/infected_art.gd")
const MAX_INFECTED_FALLS := 14
var infected_falls: Array[Dictionary] = []
var pending_tower: Dictionary = {}
var cash := 160
var health := 100.0
var wall := 100.0
var armor := 0.0
var damage := 24.0
var shot_interval := 0.42
var tiers: Array[int] = [0,0,0,0,1]
var jobs := {}
var last_report := {}
var spent := 0
var paused := false
var notice := ""
var notice_left := 0.0
var post := 1
var patrol_clock := 0.0
var survivor := Vector2(480,464)
var pending := 0
var spawn_clock := 0.0
var fire_clock := 0.0
var shot := Vector2.ZERO
var flash := 0.0
var shot_from := Vector2.ZERO
const CombatEffects := preload("res://scripts/combat_effects.gd")
var combat_effects := CombatEffects.new()
@onready var waves = $Waves
@onready var hud = $HUD
@onready var camera = $Camera2D

func _ready() -> void:
	add_child(sound)
	add_child(tower_audio)
	add_child(event_audio)
	turrets.on_crossing = func(): _field_sound("snaploop")
	turrets.on_shot = func(kind: int, cap: bool): tower_audio.cue(kind,cap,not sound.muted and not sound.suspended)
	add_child(compound_meshes)
	compound_meshes.populate_village(world_art.far_homes)
	waves.wave_started.connect(_start)
	waves.wave_completed.connect(_complete)
	hud.command.connect(apply_command)
	has_save = not read_checkpoint().is_empty()
	hud.show_page("title")
	refresh()

func _exit_tree() -> void:
	# Release bound callbacks before their owning scene leaves the tree.
	turrets.on_crossing = Callable()
	turrets.on_shot = Callable()
	sound.silence()
	tower_audio.silence()
	event_audio.silence()

func phase() -> String:
	if on_title: return "Campaign standby"
	if health <= 0: return "Homestead lost"
	if paused: return "Paused"
	if waves.active: return "Under siege"
	if waves.wave >= 50: return "Campaign secured"
	return "Preparation"

func buy(cost: int) -> bool:
	if on_title or cash < cost or health <= 0 or paused: return false
	cash -= cost
	if waves.active: spent += cost
	return true

func say(line: String) -> void:
	notice = line
	notice_left = 3.0

func apply_command(action: String) -> bool:
	var result := true
	if on_title and action not in ["new_campaign","continue"]: return false
	match action:
		"new_campaign":
			reset_run({})
			save_checkpoint()
		"continue","retry":
			var saved := read_checkpoint()
			if saved.is_empty(): return false
			reset_run(saved)
		"title","exit_shift":
			pending_tower.clear()
			on_title = true
			paused = false
			has_save = not read_checkpoint().is_empty()
			hud.show_cinematic(false)
			sound.silence()
			tower_audio.silence()
			event_audio.silence()
			hud.show_page("title")
		"primary", "deploy":
			if waves.active and action == "primary":
				return apply_command("pause")
			result = not paused and health > 0 and not waves.active and bool(waves.start_next_wave())
		"pause","close_pause":
			if not waves.active or health <= 0: return false
			paused = not paused
			sound.set_suspended(paused)
			if paused:
				tower_audio.silence()
				event_audio.silence()
			hud.show_page("pause" if paused else "")
		"heal":
			if health >= 100 or not buy(15): return false
			health = minf(100,health+35)
			say("Medkit applied · +35 maximum")
		"repair":
			if wall >= 100 or not buy(20): return false
			wall = minf(100,wall+40)
			say("Perimeter repaired · +40 maximum")
			_field_sound("recharge")
		"patrol":
			if paused or health <= 0: return false
			post = (post+1)%POSTS.size()
			patrol_clock = 0.0
			say("Moving to patrol post %d" % (post+1))
		"build","camera","report","kit","turrets","tower_finishes":
			if paused: return false
			if action == "report" and last_report.is_empty(): return false
			pending_tower.clear()
			hud.show_page(action if hud.tray != action else "")
		"close_tower_finishes":
			hud.show_page("turrets")
		"close_report","close_camera","close_build","close_kit","close_turrets":
			pending_tower.clear()
			hud.show_page("")
		"tower_cancel":
			if pending_tower.is_empty(): return false
			pending_tower.clear()
		"tower_confirm":
			result = _confirm_tower_purchase()
		"turret_upgrade":
			if paused or waves.active or health <= 0.0: return false
			var price := turrets.upgrade_price(turret_selected)
			if price < 0 or not buy(price): return false
			turrets.upgrade(turret_selected)
			_field_sound("powerup")
			var fitting: Dictionary = turrets.slots[turret_selected]
			say("%s — %s unlocked" % [TowerLanes.PAD_TAGS[turret_selected],Defenses.CAP_NAMES[fitting.type]] if fitting.tier == Defenses.MAX_TIER else "%s turret upgraded" % TowerLanes.PAD_TAGS[turret_selected])
			save_checkpoint()
		"home":
			camera.return_home()
		"zoom_in":
			camera.set_zoom_level(camera.zoom.x+0.2)
		"zoom_out":
			camera.set_zoom_level(camera.zoom.x-0.2)
		"roof":
			camera.toggle_roof()
			queue_redraw()
		"cinema":
			var now: bool = not hud.cinematic
			if now: camera.focus_cinematic(HOME + Vector2(0,-38))
			else: camera.return_home()
			pending_tower.clear()
			hud.show_page("")
			hud.show_cinematic(now)
		"damage":
			if not buy(25): return false
			damage += 6.0
		"rate":
			if shot_interval <= 0.14 or not buy(30): return false
			shot_interval = maxf(0.14,shot_interval*0.83)
		"armor":
			if armor >= 0.64 or not buy(35): return false
			armor = minf(0.64,armor+0.08)
		_:
			if action.begins_with("tower_pad_"):
				var pad := int(action.trim_prefix("tower_pad_"))
				if paused or not action.trim_prefix("tower_pad_").is_valid_int() or pad < 0 or pad >= TowerLanes.PAD_COUNT: return false
				if pad != turret_selected: pending_tower.clear()
				turret_selected = pad
				refresh()
				return true
			if action.begins_with("tower_finish_"):
				if paused or waves.active or health <= 0.0 or not turrets.slots.has(turret_selected): return false
				var finish_key := action.trim_prefix("tower_finish_")
				if not finish_key.is_valid_int(): return false
				var finish := int(finish_key)
				var cost := turrets.finish_price(turret_selected,finish)
				if cost < 0 or turrets.slots[turret_selected].finish == finish: return false
				if cost > 0 and not buy(cost): return false
				if not turrets.select_finish(turret_selected,finish): return false
				say("%s fitted with %s" % [TowerLanes.PAD_TAGS[turret_selected],Defenses.FINISH_NAMES[finish]])
				save_checkpoint()
				refresh()
				return true
			if action.begins_with("tower_fit_"):
				if hud.tray != "turrets" or paused or waves.active or health <= 0.0 or turrets.slots.has(turret_selected): return false
				var type_key := action.trim_prefix("tower_fit_")
				if not type_key.is_valid_int(): return false
				var kind := int(type_key)
				var price := turrets.build_price(kind)
				if price < 0 or price > cash: return false
				pending_tower = {"pad":turret_selected,"type":kind,"price":price}
				refresh()
				return true
			var index := 0 if action == "fortify" else int(action.trim_prefix("build_"))
			if action != "fortify" and (not action.begins_with("build_") or not action.trim_prefix("build_").is_valid_int()): return false
			if index < 0 or index >= tiers.size() or jobs.has(index) or tiers[index] >= 5: return false
			if not buy(20+tiers[index]*15): return false
			var duration := float(8+tiers[index]*5)
			jobs[index] = {"left":duration,"duration":duration}
			say("Construction started")
	if result and not waves.active and not on_title and (action in ["heal","repair","damage","rate","armor","fortify"] or action.begins_with("build_")):
		save_checkpoint()
	refresh()
	return result

func _confirm_tower_purchase() -> bool:
	if pending_tower.is_empty(): return false
	var choice := pending_tower.duplicate()
	pending_tower.clear()
	var pad: int = choice.pad
	var kind: int = choice.type
	var price := turrets.build_price(kind)
	if hud.tray != "turrets" or paused or waves.active or health <= 0.0: return false
	if pad != turret_selected or pad < 0 or pad >= TowerLanes.PAD_COUNT or turrets.slots.has(pad): return false
	if price < 0 or price != int(choice.price) or price > cash: return false
	# Place first after all wallet and slot checks. A failed placement costs nothing.
	if not turrets.place(pad,kind): return false
	cash -= price
	_field_sound("teleport")
	say("%s now has a %s turret" % [TowerLanes.PAD_TAGS[pad],Defenses.NAMES[kind]])
	save_checkpoint()
	return true

func read_checkpoint() -> Dictionary:
	var config := ConfigFile.new()
	if config.load(SAVE) != OK: return {}
	var value: Variant = config.get_value("nightfall","checkpoint",{})
	if not value is Dictionary or int(value.get("version",0)) != 1: return {}
	return value

func save_checkpoint() -> void:
	if on_title or waves.active or health <= 0: return
	var config := ConfigFile.new()
	config.set_value("nightfall","checkpoint",{"version":1,"wave":waves.wave,"cash":cash,"health":health,"wall":wall,"armor":armor,"damage":damage,"rate":shot_interval,"tiers":tiers,"jobs":jobs,"report":last_report,"turrets":turrets.snapshot(),"turret_finishes":turrets.owned_finishes.keys()})
	has_save = config.save(SAVE) == OK

func reset_run(checkpoint: Dictionary) -> void:
	pending_tower.clear()
	on_title = false
	paused = false
	enemies.clear()
	infected_falls.clear()
	combat_effects.active.clear()
	tower_audio.silence()
	event_audio.silence()
	pending = 0
	spent = 0
	post = 1
	survivor = POSTS[post]
	patrol_clock = 0.0
	visual_clock = 0.0
	spawn_clock = 0.0
	fire_clock = 0.0
	flash = 0.0
	shot = Vector2.ZERO
	shot_from = Vector2.ZERO
	notice = ""
	notice_left = 0.0
	shield_engaged = false
	hud.show_cinematic(false)
	camera.return_home()
	stats.reset()
	waves.active = false
	waves.remaining = 0
	waves.wave = clampi(int(checkpoint.get("wave",0)),0,50)
	cash = maxi(0,int(checkpoint.get("cash",160)))
	health = clampf(float(checkpoint.get("health",100.0)),1,100)
	wall = clampf(float(checkpoint.get("wall",100.0)),0,100)
	armor = clampf(float(checkpoint.get("armor",0.0)),0,0.64)
	damage = maxf(1,float(checkpoint.get("damage",24.0)))
	shot_interval = clampf(float(checkpoint.get("rate",0.42)),0.14,0.42)
	tiers = [0,0,0,0,1]
	var saved_tiers: Variant = checkpoint.get("tiers",[])
	if saved_tiers is Array:
		for i in range(mini(5,saved_tiers.size())):
			if saved_tiers[i] is int or saved_tiers[i] is float:
				tiers[i] = clampi(int(saved_tiers[i]),0,5)
	jobs = {}
	var saved_jobs: Variant = checkpoint.get("jobs",{})
	if saved_jobs is Dictionary:
		for raw_index in saved_jobs:
			if not str(raw_index).is_valid_int(): continue
			var i := int(raw_index)
			if i < 0 or i >= tiers.size() or tiers[i] >= 5: continue
			var job: Variant = saved_jobs[raw_index]
			if not job is Dictionary: continue
			var duration_value: Variant = job.get("duration",0.0)
			var left_value: Variant = job.get("left",0.0)
			if not (duration_value is int or duration_value is float) or not (left_value is int or left_value is float): continue
			var duration := float(duration_value)
			var left := float(left_value)
			if not is_finite(duration) or not is_finite(left) or duration <= 0.0 or left <= 0.0: continue
			jobs[i] = {"duration":minf(duration,60.0),"left":minf(left,minf(duration,60.0))}
	var report: Variant = checkpoint.get("report",{})
	last_report = report if report is Dictionary else {}
	turrets.restore(checkpoint.get("turrets",{}),checkpoint.get("turret_finishes",[]))
	turret_selected = 0
	sound.start_day()
	hud.show_page("")

func _start(_number: int, count: int) -> void:
	pending_tower.clear()
	stats.reset()
	spent = 0
	pending = count
	spawn_clock = 0.0
	fire_clock = 0.0
	turrets.reset_fire()
	shield_engaged = false
	sound.start_siege()
	notice = "SHELTER ALARM  /  INCOMING HORDE"
	notice_left = 5.0
	hud.show_page("")

func _complete(number: int, reward: int) -> void:
	reward += tiers[3]*10
	cash += reward
	stats.rewards = reward
	last_report = stats.snapshot(number)
	last_report.earned = reward
	last_report.spent = spent
	last_report.health = health
	last_report.wall = wall
	save_checkpoint()
	sound.start_day()
	hud.show_page("report")
	refresh()

func tick_jobs(delta: float) -> void:
	for i in jobs.keys():
		jobs[i].left -= delta
		if jobs[i].left > 0: continue
		jobs.erase(i)
		tiers[i] += 1
		match i:
			0: wall = minf(100,wall+25)
			1: damage += 4.0
			2: armor = minf(0.64,armor+0.04)
			4:
				wall = minf(100,wall+20)
				armor = minf(0.64,armor+0.025)
		say("%s tier %d completed" % [hud.TITLES[i],tiers[i]])

func _process(delta: float) -> void:
	var area := get_canvas_transform().affine_inverse() * get_viewport_rect()
	turret_skins.sync(compound_meshes,turrets.slots)
	compound_meshes.sync(area, air.night_amount, camera.roof_visible, wall)
	if on_title or paused or health <= 0: queue_redraw()
	if on_title or paused or health <= 0: return
	visual_clock += delta
	turrets.tick_preparation_effects(delta)
	tower_audio.tick(delta)
	if sound.muted: event_audio.silence()
	else: event_audio.tick(delta)
	sound.update_mix(delta,air.night_amount,enemies.size()+pending)
	notice_left = maxf(0,notice_left-delta)
	var location: Vector2 = POSTS[post]
	survivor = survivor.move_toward(location,55*delta)
	if survivor.distance_to(location) <= 1.0:
		patrol_clock += delta
		if patrol_clock >= (4.0 if waves.active else 2.0):
			post = (post+1)%POSTS.size()
			patrol_clock = 0.0
	if waves.active: tick_combat(delta)
	else: age_infected_falls(delta)
	flash = maxf(0,flash-delta)
	combat_effects.tick(delta)
	refresh()
	queue_redraw()

func age_infected_falls(delta: float) -> void:
	for i in range(infected_falls.size()-1,-1,-1):
		infected_falls[i].age += delta
		if infected_falls[i].age >= InfectedArt.FALL_TIME:
			infected_falls.remove_at(i)

func tick_combat(delta: float) -> void:
	age_infected_falls(delta)
	stats.elapsed += delta
	tick_jobs(delta)
	spawn_clock -= delta
	if pending > 0 and spawn_clock <= 0 and enemies.size() < 24:
		var edge := pending%4
		var kind := 2 if waves.wave%10 == 0 and pending == 1 else (1 if waves.wave >= 5 and pending%5 == 0 else 0)
		var skin := InfectedArt.look_for(kind,waves.wave,6+waves.wave*2-pending)
		pending -= 1
		spawn_clock = waves.next_spawn_delay(pending)
		var toughness: float = (20.0+waves.wave*2.0)*(3.0 if kind == 2 else (0.7 if kind == 1 else 1.0))
		var enemy := InfectedArt.create(TowerLanes.path(edge)[0],toughness,kind,randf()*TAU,skin)
		TowerLanes.begin(enemy,edge)
		enemies.append(enemy)
		if kind == 1: _field_sound("turbo")
	for enemy in enemies:
		var kind: int = enemy.kind
		var slow := float(enemy.get("slow_remaining",0.0))
		enemy.slow_remaining = maxf(0.0,slow-delta)
		var pace := float(33+waves.wave)*(1.7 if kind == 1 else (0.65 if kind == 2 else 1.0))*(0.58 if slow > 0.0 else 1.0)
		var lane := TowerLanes.advance(enemy,pace,delta,wall>0.0)
		InfectedArt.animate(enemy,lane.direction,lane.moving,delta)
		if lane.contact == 1 and wall > 0.0:
			if not shield_engaged:
				shield_engaged = true
				_field_sound("shieldloop")
			else: _field_sound("shieldhit")
			wall = maxf(0,wall-delta*(10 if kind == 2 else 3))
			if wall <= 0:
				var target: Vector2 = lane.target
				combat_effects.emit(target,HOME-target,true)
				say("Perimeter breached")
				_field_sound("powerdown")
		elif lane.contact == 2:
			var damage_taken := delta*(14 if kind == 2 else 4)*(1.0-armor)
			health = maxf(0,health-damage_taken)
			stats.damage_received += damage_taken
	if health <= 0:
		say("The lanterns went out")
		sound.silence()
		tower_audio.silence()
		event_audio.silence()
		_field_sound("deathboom")
		if hud.cinematic: hud.show_cinematic(false)
		hud.show_page("defeat")
		refresh()
		return
	turrets.tick(delta,enemies,_damage_turret)
	if not waves.active: return
	fire_clock -= delta
	if fire_clock > 0 or enemies.is_empty(): return
	var nearest := -1
	var reach: float = waves.firing_range()
	var best_sq := reach*reach
	for i in range(enemies.size()):
		var distance_sq := survivor.distance_squared_to(enemies[i].pos)
		if distance_sq < best_sq:
			nearest = i
			best_sq = distance_sq
	if nearest < 0: return
	var power := damage + (8.0 if tiers[4] == 5 else 0.0)
	shot_from = survivor - Vector2(0,13)
	shot = enemies[nearest].pos - Vector2(0,27)
	flash = 0.09
	fire_clock = shot_interval
	_damage_infected(enemies[nearest],power,shot_from)

func _damage_turret(enemy: Dictionary, amount: float, origin: Vector2) -> void:
	_damage_infected(enemy,amount,origin,false)

func _damage_infected(enemy: Dictionary, amount: float, origin: Vector2, spark: bool = true) -> void:
	var index := enemies.find(enemy)
	if index < 0 or not waves.active: return
	stats.damage_dealt += minf(amount,float(enemy.hp))
	enemy.hp -= amount
	var at: Vector2 = enemy.pos
	InfectedArt.strike(enemy,at-origin)
	if spark: combat_effects.emit(at-Vector2(0,27),at-origin)
	if enemy.hp <= 0:
		infected_falls.append({"pos":enemy.pos,"kind":enemy.kind,"skin":enemy.get("skin",InfectedArt.VisualSkin.LEGACY),"facing":enemy.facing,"kick":enemy.kick,"age":0.0})
		if infected_falls.size() > MAX_INFECTED_FALLS: infected_falls.pop_front()
		enemies.remove_at(index)
		stats.kills += 1
		if stats.kills == 1 or stats.kills%6 == 0: _field_sound("killconfirmed")
		waves.register_defeat()

func _field_sound(key: String) -> bool:
	return event_audio.cue(key,not sound.muted and not sound.suspended and not on_title)

func refresh() -> void:
	var next: int = mini(50, waves.wave+1)
	air.set_wave(waves.wave if waves.active else next,waves.active,stats.elapsed,visual_clock,sound.dawn_elapsed)
	var boss_look := InfectedArt.look_for(2,next,0)
	var boss_name: String = InfectedArt.SKIN_NAME.get(boss_look,"Thick-skin")
	var threat := "%d infected remaining" % waves.remaining if waves.active else ("%s due" % boss_name if next%10 == 0 else ("Walkers and runners" if next >= 5 else "Walkers expected"))
	hud.sync({"wave":waves.wave if waves.active or waves.wave >= 50 else next,"upcoming":next,"phase":phase(),"threat":threat,"health":health,"wall":wall,"cash":cash,"damage":damage,"armor":armor,"post":post+1,"has_save":has_save,"notice":notice if notice_left > 0 else "","active":waves.active,"paused":paused,"over":health <= 0,"won":waves.wave >= 50 and not waves.active,"roof":camera.roof_visible,"tiers":tiers,"jobs":jobs,"report":last_report,"rate":shot_interval,"kills":stats.kills,"time":stats.elapsed,"weather":air.label_text(),"pending":pending,"live":enemies.size(),"turret_slots":turrets.slots,"turret_selected":turret_selected,"turret_price":turrets.upgrade_price(turret_selected),"turret_finishes":turrets.owned_finishes,"pending_tower":pending_tower})

func _draw() -> void:
	draw_rect(Rect2(-1250,-650,3460,2100),Color("#172c33"))
	atmosphere_art.draw_sky(self,air)
	for rid in range(3):
		var ridge := PackedVector2Array([Vector2(-600,450)])
		for x in range(-600,1600,24):
			ridge.append(Vector2(x,141+rid*42+sin(x*0.012+rid)*26+cos(x*0.026)*13))
		ridge.append(Vector2(1600,450))
		var ridge_color: Color = [Color("#504454"),Color("#3f3d4c"),Color("#293942")][rid]
		draw_colored_polygon(ridge,ridge_color.lerp(Color("#161e34"),air.night_amount*0.55))
	world_art.draw_landscape(self,air.night_amount)
	world_art.draw_road(self)
	world_art.draw_village(self,camera.roof_visible,not compound_meshes.can_render())
	var mesh_layer := compound_meshes.render_on(self)
	if not mesh_layer:
		world_art.draw_compound(self,HOME,camera.roof_visible,air.night_amount)
	atmosphere_art.draw_land(self,air)
	if not on_title and not hud.cinematic and health > 0 and (waves.active or waves.wave < 50):
		TowerLanes.draw_routes(self,pending if waves.active else -1)
		turrets.draw_mounts(self,turret_selected,hud.tray in ["turrets","tower_finishes"],mesh_layer)
	for i in range(5):
		if tiers[i] <= 0: continue
		var p := HOME+Vector2(-92+i*46,55)
		for j in range(tiers[i]):
			draw_rect(Rect2(p+Vector2(j*4,0),Vector2(3,10)),Color("#e4ae6d"))
	if not mesh_layer:
		world_art.draw_perimeter(self,HOME,wall)
	turrets.feedback.draw(self)
	for entry in infected_falls:
		InfectedArt.draw_fall(self,entry)
	for enemy in enemies:
		InfectedArt.draw_enemy(self,enemy)
	sprite_body(survivor,1.17,Color("#b2906b"),sin(stats.elapsed*12.0)*3 if patrol_clock == 0 else 0,true)
	if flash > 0:
		draw_line(shot_from,shot,Color("#ffc980"),2.1)
		draw_circle(shot_from,6.0,Color("#ffe2a8"))
	combat_effects.draw(self)

func sprite_body(p: Vector2, s: float, cloth: Color, stride: float, friendly: bool) -> void:
	draw_circle(p+Vector2(0,1),7*s,Color("#142025"))
	draw_line(p+Vector2(-3,-11)*s,p+Vector2(-5+stride,1)*s,Color("#293239"),4.0*s)
	draw_line(p+Vector2(3,-11)*s,p+Vector2(5-stride,1)*s,Color("#293239"),4.0*s)
	draw_colored_polygon(PackedVector2Array([p+Vector2(-9,-22)*s,p+Vector2(8,-22)*s,p+Vector2(7,-9)*s,p+Vector2(-6,-10)*s]),cloth)
	draw_circle(p+Vector2(0,-27)*s,5.3*s,Color("#c6ae87") if friendly else Color("#a4ab91"))
	draw_line(p+Vector2(-7,-20)*s,p+Vector2(-11,-12+stride)*s,cloth.darkened(0.22),3.4*s)
	draw_line(p+Vector2(7,-20)*s,p+Vector2(11,-12-stride)*s,cloth.lightened(0.1),3.4*s)
