extends Node2D
const Report = preload("res://scripts/after_action.gd")
var stats = Report.new()
var enemies: Array[Dictionary] = []
var cash := 50
var health := 100.0
var level := 1
var pending := 0
var spawn_clock := 0.0
var fire_clock := 0.0
var shot := Vector2.ZERO
var flash := 0.0
const HOME := Vector2(480,350)
@onready var waves = $Waves
func _ready() -> void:
	waves.wave_started.connect(_start)
	waves.wave_completed.connect(_complete)
	$HUD/Next.pressed.connect(func(): waves.start_next_wave())
	$HUD/Upgrade.pressed.connect(_upgrade)
	_refresh()
func _start(_number: int, count: int) -> void:
	stats.reset()
	pending = count
	spawn_clock = 0.0
	$HUD/Next.disabled = true
	$HUD/Report.text = ""
func _complete(number: int, reward: int) -> void:
	cash += reward
	stats.rewards = reward
	$HUD/Report.text = "Wave %d complete | Kills %d | +%d supplies" % [number, stats.kills, reward]
	$HUD/Next.disabled = number >= 50
func _upgrade() -> void:
	if cash >= 50 and health > 0:
		cash -= 50
		level += 1
		health = minf(100, health + 15)
func _process(delta: float) -> void:
	if health <= 0:
		$HUD.update_values(waves.wave, health, cash, level)
		$HUD/Next.disabled = true
		$HUD/Upgrade.disabled = true
		return
	if waves.active:
		stats.elapsed += delta
		spawn_clock -= delta
		if pending > 0 and spawn_clock <= 0:
			pending -= 1
			spawn_clock = 0.45
			var angle := randf() * TAU
			enemies.append({"pos": HOME + Vector2.from_angle(angle)*420, "hp": 20.0 + waves.wave*2.0})
		for enemy in enemies:
			var pos: Vector2 = enemy.pos
			if pos.distance_to(HOME) > 65:
				enemy.pos = pos.move_toward(HOME, delta*(35+waves.wave))
			else:
				health = maxf(0,health-delta*2)
				stats.damage_received += delta*2
		fire_clock -= delta
		if fire_clock <= 0 and not enemies.is_empty():
			var nearest := 0
			for i in range(enemies.size()):
				if HOME.distance_to(enemies[i].pos) < HOME.distance_to(enemies[nearest].pos):
					nearest = i
			var damage := 12.0 + level*5
			shot = enemies[nearest].pos
			flash = 0.08
			fire_clock = 0.35
			stats.damage_dealt += minf(damage,enemies[nearest].hp)
			enemies[nearest].hp -= damage
			if enemies[nearest].hp <= 0:
				enemies.remove_at(nearest)
				stats.kills += 1
				waves.register_defeat()
	flash = maxf(0,flash-delta)
	_refresh()
	queue_redraw()
func _refresh() -> void:
	$HUD.update_values(waves.wave, health, cash, level)
	$HUD/Status.text = "Wave %d/50 | HP %d | Supplies %d | Defense %d" % [waves.wave,health,cash,level]
	$HUD/Upgrade.disabled = cash < 50
func _draw() -> void:
	draw_rect(Rect2(-600,-600,2200,1800),Color("#303a32"))
	draw_rect(Rect2(360,280,240,140),Color("#62513f"))
	draw_rect(Rect2(350,270,260,160),Color("#93816a"),false,4)
	draw_circle(HOME,65,Color("#a9aa94"),false,2)
	for enemy in enemies:
		var pos: Vector2 = enemy.pos
		draw_circle(pos,8,Color("#9eaa8a"))
		draw_line(pos,pos+Vector2(0,12),Color("#494d48"),5)
	if flash > 0:
		draw_line(HOME,shot,Color("#ffd49a"),2)
