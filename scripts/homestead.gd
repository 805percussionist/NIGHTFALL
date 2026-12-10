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
const POSTS := [Vector2(340,440),Vector2(480,464),Vector2(620,440),Vector2(650,350),Vector2(620,263),Vector2(480,249),Vector2(340,263),Vector2(310,350)]
const SAVE := "user://nightfall_checkpoint.cfg"
var on_title := true
var has_save := false
var stats = Report.new()
var enemies: Array[Dictionary] = []
const InfectedArt := preload("res://scripts/infected_art.gd")
const MAX_INFECTED_FALLS := 14
var infected_falls: Array[Dictionary] = []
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
var sparks: Array[Dictionary] = []
@onready var waves = $Waves
@onready var hud = $HUD
@onready var camera = $Camera2D

func _ready() -> void:
	add_child(sound)
	waves.wave_started.connect(_start)
	waves.wave_completed.connect(_complete)
	hud.command.connect(apply_command)
	has_save = not read_checkpoint().is_empty()
	hud.show_page("title")
	refresh()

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
			on_title = true
			paused = false
			has_save = not read_checkpoint().is_empty()
			hud.show_cinematic(false)
			sound.silence()
			hud.show_page("title")
		"primary", "deploy":
			if waves.active and action == "primary":
				return apply_command("pause")
			result = not paused and health > 0 and not waves.active and bool(waves.start_next_wave())
		"pause","close_pause":
			if not waves.active or health <= 0: return false
			paused = not paused
			sound.set_suspended(paused)
			hud.show_page("pause" if paused else "")
		"heal":
			if health >= 100 or not buy(15): return false
			health = minf(100,health+35)
			say("Medkit applied · +35 maximum")
		"repair":
			if wall >= 100 or not buy(20): return false
			wall = minf(100,wall+40)
			say("Perimeter repaired · +40 maximum")
		"patrol":
			if paused or health <= 0: return false
			post = (post+1)%POSTS.size()
			patrol_clock = 0.0
			say("Moving to patrol post %d" % (post+1))
		"build","camera","report","kit":
			if paused: return false
			if action == "report" and last_report.is_empty(): return false
			hud.show_page(action if hud.tray != action else "")
		"close_report","close_camera","close_build","close_kit":
			hud.show_page("")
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
			var index := 0 if action == "fortify" else int(action.trim_prefix("build_"))
			if action != "fortify" and (not action.begins_with("build_") or not action.trim_prefix("build_").is_valid_int()): return false
			if index < 0 or index >= tiers.size() or jobs.has(index) or tiers[index] >= 5: return false
			if not buy(20+tiers[index]*15): return false
			var duration := float(8+tiers[index]*5)
			jobs[index] = {"left":duration,"duration":duration}
			say("Construction started")
	if result and not waves.active and not on_title and action in ["heal","repair","damage","rate","armor","fortify"] or (result and not waves.active and not on_title and action.begins_with("build_")):
		save_checkpoint()
	refresh()
	return result

func read_checkpoint() -> Dictionary:
	var config := ConfigFile.new()
	if config.load(SAVE) != OK: return {}
	var value: Variant = config.get_value("nightfall","checkpoint",{})
	if not value is Dictionary or int(value.get("version",0)) != 1: return {}
	return value

func save_checkpoint() -> void:
	if on_title or waves.active or health <= 0: return
	var config := ConfigFile.new()
	config.set_value("nightfall","checkpoint",{"version":1,"wave":waves.wave,"cash":cash,"health":health,"wall":wall,"armor":armor,"damage":damage,"rate":shot_interval,"tiers":tiers,"jobs":jobs,"report":last_report})
	has_save = config.save(SAVE) == OK

func reset_run(checkpoint: Dictionary) -> void:
	on_title = false
	paused = false
	enemies.clear()
	infected_falls.clear()
	sparks.clear()
	pending = 0
	spent = 0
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
	tiers.assign(checkpoint.get("tiers",[0,0,0,0,1]))
	jobs = checkpoint.get("jobs",{})
	last_report = checkpoint.get("report",{})
	sound.start_day()
	hud.show_page("")

func _start(_number: int, count: int) -> void:
	stats.reset()
	spent = 0
	pending = count
	spawn_clock = 0.0
	fire_clock = 0.0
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
	if on_title or paused or health <= 0: return
	visual_clock += delta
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
	for i in range(sparks.size()-1,-1,-1):
		sparks[i].left -= delta
		sparks[i].pos += sparks[i].speed*delta
		if sparks[i].left <= 0: sparks.remove_at(i)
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
		pending -= 1
		# The opening night releases four pairs; the final pair reaches the field
		# after the sunset-to-night passage instead of clearing in a few seconds.
		spawn_clock = (21.0 if pending%2 == 0 else 0.72) if waves.wave == 1 else maxf(0.75,2.7-waves.wave*0.03)
		var origins := [Vector2(randf_range(350,610),80),Vector2(890,randf_range(230,465)),Vector2(randf_range(350,610),534),Vector2(70,randf_range(230,465))]
		var toughness: float = (20.0+waves.wave*2.0)*(3.0 if kind == 2 else (0.7 if kind == 1 else 1.0))
		enemies.append(InfectedArt.create(origins[edge],toughness,kind,randf()*TAU))
	for enemy in enemies:
		var pos: Vector2 = enemy.pos
		var bearing := Vector2((pos.x-HOME.x)/165.0,(pos.y-HOME.y)/104.0).normalized()
		var target := HOME+bearing*Vector2(165,104) if wall > 0 else HOME
		var kind: int = enemy.kind
		var moving := pos.distance_to(target) > (8 if wall > 0 else 48)
		InfectedArt.animate(enemy,target-pos,moving,delta)
		if moving:
			enemy.pos = pos.move_toward(target,delta*(33+waves.wave)*(1.7 if kind == 1 else (0.65 if kind == 2 else 1.0)))
		elif wall > 0:
			wall = maxf(0,wall-delta*(10 if kind == 2 else 3))
			if wall <= 0: say("Perimeter breached")
		else:
			var damage_taken := delta*(14 if kind == 2 else 4)*(1.0-armor)
			health = maxf(0,health-damage_taken)
			stats.damage_received += damage_taken
	if health <= 0:
		say("The lanterns went out")
		sound.silence()
		if hud.cinematic: hud.show_cinematic(false)
		hud.show_page("defeat")
		refresh()
		return
	fire_clock -= delta
	if fire_clock > 0 or enemies.is_empty(): return
	var nearest := 0
	for i in range(enemies.size()):
		if survivor.distance_squared_to(enemies[i].pos) < survivor.distance_squared_to(enemies[nearest].pos): nearest = i
	var power := damage + (8.0 if tiers[4] == 5 else 0.0)
	shot_from = survivor - Vector2(0,13)
	shot = enemies[nearest].pos - Vector2(0,27)
	flash = 0.09
	fire_clock = shot_interval
	stats.damage_dealt += minf(power,enemies[nearest].hp)
	enemies[nearest].hp -= power
	InfectedArt.strike(enemies[nearest],Vector2(enemies[nearest].pos)-survivor)
	for i in range(5):
		if sparks.size() < 80:
			sparks.append({"pos":shot,"left":0.18+randf()*0.2,"speed":Vector2.from_angle(randf()*TAU)*randf_range(18,80)})
	if enemies[nearest].hp <= 0:
		var falling: Dictionary = enemies[nearest]
		infected_falls.append({"pos":falling.pos,"kind":falling.kind,"facing":falling.facing,"kick":falling.kick,"age":0.0})
		if infected_falls.size() > MAX_INFECTED_FALLS: infected_falls.pop_front()
		enemies.remove_at(nearest)
		stats.kills += 1
		waves.register_defeat()

func refresh() -> void:
	var next: int = mini(50, waves.wave+1)
	air.set_wave(waves.wave if waves.active else next,waves.active,stats.elapsed,visual_clock,sound.dawn_elapsed)
	var threat := "%d infected remaining" % waves.remaining if waves.active else ("Thick-skin due" if next%10 == 0 else ("Walkers and runners" if next >= 5 else "Walkers expected"))
	hud.sync({"wave":waves.wave if waves.active or waves.wave >= 50 else next,"upcoming":next,"phase":phase(),"threat":threat,"health":health,"wall":wall,"cash":cash,"damage":damage,"armor":armor,"post":post+1,"has_save":has_save,"notice":notice if notice_left > 0 else "","active":waves.active,"paused":paused,"over":health <= 0,"won":waves.wave >= 50 and not waves.active,"roof":camera.roof_visible,"tiers":tiers,"jobs":jobs,"report":last_report,"rate":shot_interval,"kills":stats.kills,"time":stats.elapsed,"weather":air.label_text(),"pending":pending,"live":enemies.size()})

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
	draw_colored_polygon(PackedVector2Array([Vector2(432,144),Vector2(528,144),Vector2(900,650),Vector2(60,650)]),Color("#3d4948"))
	for i in range(33):
		var t := float(i)/33.0
		var y := 150+t*t*505
		var span := 47.0+t*t*360.0
		draw_line(Vector2(480-span,y),Vector2(480+span,y+2),Color("#4c5550"),0.7+t)
	for side in [-1,1]:
		for i in range(6):
			var t := float(i+1)/6.0
			var pos := Vector2(480+side*(97+t*t*250),145+t*t*337)
			var width := 25+t*70
			var height := 19+t*54
			draw_house(pos,Vector2(width,height), true, i%3)
	for i in range(32):
		var side := -1 if i%2 == 0 else 1
		var base := Vector2(480+side*(228+i*53%299),116+i*37%424)
		draw_cedar(base,18.0+i*9%34)
		if i%4 == 0:
			draw_supply_cache(base+Vector2(-12,5),0.7)
	draw_house(HOME+Vector2(0,63),Vector2(230,141),camera.roof_visible,1)
	draw_supply_cache(HOME+Vector2(-95,64),1.0)
	draw_supply_cache(HOME+Vector2(99,62),0.92)
	atmosphere_art.draw_land(self,air)
	for i in range(5):
		if tiers[i] <= 0: continue
		var p := HOME+Vector2(-92+i*46,55)
		for j in range(tiers[i]):
			draw_rect(Rect2(p+Vector2(j*4,0),Vector2(3,10)),Color("#e4ae6d"))
	if wall > 0:
		for i in range(32):
			var a := i*TAU/32.0
			var p := HOME+Vector2(cos(a)*165,sin(a)*104)
			draw_circle(p,3.9,Color("#a29476"))
	for entry in infected_falls:
		InfectedArt.draw_fall(self,entry)
	for enemy in enemies:
		InfectedArt.draw_enemy(self,enemy)
	sprite_body(survivor,1.17,Color("#b2906b"),sin(stats.elapsed*12.0)*3 if patrol_clock == 0 else 0,true)
	if flash > 0:
		draw_line(shot_from,shot,Color("#ffc980"),2.1)
		draw_circle(shot_from,6.0,Color("#ffe2a8"))
	for spark in sparks:
		draw_circle(spark.pos,2.0,Color(1,0.54,0.31,minf(1.0,spark.left*4)))

func draw_cedar(base: Vector2, height: float) -> void:
	draw_line(base,base-Vector2(0,height*0.8),Color("#443a34"),2.1)
	for i in range(3):
		var y := height*(0.3+0.17*i)
		var spread := height*(0.31-i*0.06)
		draw_colored_polygon(PackedVector2Array([base+Vector2(-spread,-y+3),base+Vector2(0,-y-height*0.42),base+Vector2(spread,-y+1)]), Color("#233744").lerp(Color("#182534"),air.night_amount).lightened(i*0.04))

func draw_supply_cache(base: Vector2, factor: float) -> void:
	for i in range(3):
		var p := base+Vector2(i*11,-1 if i%2 == 0 else 2)*factor
		var size := Vector2(12,10)*factor
		draw_rect(Rect2(p-size,size),Color("#635447"))
		draw_rect(Rect2(p-size,size),Color("#322b28"),false,1)
		draw_line(p-Vector2(11,3)*factor,p-Vector2(3,9)*factor,Color("#8d7358"),1.25)

func sprite_body(p: Vector2, s: float, cloth: Color, stride: float, friendly: bool) -> void:
	draw_circle(p+Vector2(0,1),7*s,Color("#142025"))
	draw_line(p+Vector2(-3,-11)*s,p+Vector2(-5+stride,1)*s,Color("#293239"),4.0*s)
	draw_line(p+Vector2(3,-11)*s,p+Vector2(5-stride,1)*s,Color("#293239"),4.0*s)
	draw_colored_polygon(PackedVector2Array([p+Vector2(-9,-22)*s,p+Vector2(8,-22)*s,p+Vector2(7,-9)*s,p+Vector2(-6,-10)*s]),cloth)
	draw_circle(p+Vector2(0,-27)*s,5.3*s,Color("#c6ae87") if friendly else Color("#a4ab91"))
	draw_line(p+Vector2(-7,-20)*s,p+Vector2(-11,-12+stride)*s,cloth.darkened(0.22),3.4*s)
	draw_line(p+Vector2(7,-20)*s,p+Vector2(11,-12-stride)*s,cloth.lightened(0.1),3.4*s)

func draw_house(p: Vector2, spec: Vector2, roof: bool, palette: int) -> void:
	var x := spec.x*0.5
	var y := spec.y
	var timber: Color = [Color("#564b45"),Color("#745740"),Color("#706864")][palette]
	draw_rect(Rect2(p-Vector2(x,y*0.5),Vector2(spec.x,y*0.5)),timber)
	for n in range(7):
		var kx := p.x-x+(n+0.5)*spec.x/7.0
		draw_line(Vector2(kx,p.y-y*0.46),Vector2(kx,p.y),timber.darkened(0.36),maxf(1.0,spec.x/62))
		if n%3 == 1:
			var gl := Vector2(kx,p.y-y*0.23)
			var w := maxf(3.0,spec.x*0.054)
			for rr in range(4,0,-1):
				draw_circle(gl,w*rr*0.55,Color(1,0.62,0.25,0.06))
			draw_rect(Rect2(gl-Vector2(w*0.5,w),Vector2(w,w*1.5)),Color("#fbc48b"))
	if roof:
		var a := p-Vector2(x*1.08,y*0.43)
		var b := p+Vector2(x*1.08,-y*0.43)
		var c := p+Vector2(x*0.70,-y)
		var d := p+Vector2(-x*0.70,-y)
		draw_colored_polygon(PackedVector2Array([a,b,c,d]),Color("#232d36"))
		for line_i in range(8):
			var k := float(line_i)/8.0
			draw_line(a.lerp(d,k),b.lerp(c,k),Color("#45525b"),1.0)
		draw_line(a,b,Color("#111c25"),3.0)
	else:
		draw_rect(Rect2(p+Vector2(-x,-y*0.88),Vector2(spec.x,y*0.48)),timber.lightened(0.1))
		draw_rect(Rect2(p+Vector2(-x*0.66,-y*0.78),Vector2(x*0.58,y*0.25)),Color("#44342e"))
