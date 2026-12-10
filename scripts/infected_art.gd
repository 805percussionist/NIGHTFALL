extends RefCounted
## Sprite-only presentation: bounded atlas, no per-infected nodes or updates to combat math.
const ATLAS := preload("res://assets/infected/infected_atlas.png")
const CELL := Vector2(72,72)
const HIT_TIME := 0.23
const FALL_TIME := 0.74
const ATTACK_HZ := [1.3,1.8,0.92]
const GAIT_HZ := [1.25,2.48,0.85]
const SCALES := [0.86,0.84,1.02]
const HIT_SHIFT := [4.8,6.4,2.6]
const BAR_RISE := [45.0,45.0,57.0]
const HEALTH_COLORS := [Color("#e1a788"),Color("#f18b83"),Color("#ffc376")]

static func create(at: Vector2, toughness: float, kind: int, seed_phase: float) -> Dictionary:
	return {"pos":at,"hp":toughness,"max":toughness,"kind":kind,"phase":seed_phase,
		"facing":1.0,"gait":0.0,"attack":0.0,"attacking":false,"hit":0.0,"kick":Vector2.ZERO}

static func animate(enemy: Dictionary, direction: Vector2, moving: bool, delta: float) -> void:
	var kind: int = enemy.kind
	var axis: Vector2 = direction.normalized()
	if absf(axis.x) > 0.22: enemy.facing = signf(axis.x)
	enemy.hit = maxf(0.0,float(enemy.hit)-delta)
	enemy.attacking = not moving
	if moving:
		enemy.gait = fposmod(float(enemy.gait)+delta*GAIT_HZ[kind],1.0)
		enemy.attack = 0.0
	else:
		enemy.attack = fposmod(float(enemy.attack)+delta*ATTACK_HZ[kind],1.0)

static func strike(enemy: Dictionary, incoming: Vector2) -> void:
	enemy.hit = HIT_TIME
	enemy.kick = incoming.normalized()

static func frame_for(enemy: Dictionary) -> int:
	if enemy.attacking:
		var beat: float = enemy.attack
		if beat < 0.20: return 7
		if beat < 0.38: return 8
		return 9 if beat < 0.61 else 0
	return 1 + mini(5,int(fposmod(float(enemy.gait)+float(enemy.phase)*0.15915494,1.0)*6.0))

static func draw_atlas(target: Node2D, pos: Vector2, kind: int, facing: float, frame: int, tint: Color) -> void:
	var grow: float = SCALES[kind]
	target.draw_set_transform(pos,0.0,Vector2(facing*grow,grow))
	target.draw_texture_rect_region(ATLAS,Rect2(Vector2(-36,-64),CELL),
		Rect2(Vector2(frame*CELL.x,kind*CELL.y),CELL),tint,false,true)
	target.draw_set_transform(Vector2.ZERO)

static func draw_enemy(target: Node2D, enemy: Dictionary) -> void:
	var kind: int = enemy.kind
	var p: Vector2 = enemy.pos
	var rel := float(enemy.hit)/HIT_TIME
	var shift: Vector2 = enemy.kick*rel*rel*HIT_SHIFT[kind]
	var alpha := 1.0-rel*0.15
	var width := 7.0+float(kind==2)*5.0
	var shadow := Color(0.07,0.08,0.13,0.53)
	target.draw_set_transform(p+Vector2(0,2),0.0,Vector2(1.0,0.45))
	target.draw_circle(Vector2.ZERO,width,shadow,true,-1,true)
	target.draw_set_transform(Vector2.ZERO)
	# Only the few frames after impact brighten; no weapon or gameplay stun is implied.
	var tint := Color(1.0+rel*0.28,1.0+rel*0.20,1.0+rel*0.16,alpha)
	draw_atlas(target,p+shift,kind,float(enemy.facing),frame_for(enemy),tint)
	var rise: float = BAR_RISE[kind]
	var a := p+Vector2(-width,-rise)
	var max_hp := maxf(1.0,float(enemy.max))
	var ratio := clampf(float(enemy.hp)/max_hp,0.0,1.0)
	target.draw_rect(Rect2(a-Vector2(1,1),Vector2(width*2+2,4)),Color("#232530"))
	target.draw_rect(Rect2(a,Vector2(width*2*ratio,2)),HEALTH_COLORS[kind])

static func draw_fall(target: Node2D, entry: Dictionary) -> void:
	var u := clampf(float(entry.age)/FALL_TIME,0.0,1.0)
	var kick: Vector2 = entry.kick
	var pace := (1.0-(1.0-u)*(1.0-u))*8.0
	var p: Vector2 = entry.pos+kick*pace
	var frame := 10 if u < 0.22 else (11 if u < 0.48 else 12)
	var opacity := 1.0-smoothstep(0.45,1.0,u)
	draw_atlas(target,p,entry.kind,entry.facing,frame,Color(0.94,0.89,0.84,opacity))
