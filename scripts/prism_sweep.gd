extends RefCounted
## Purely fictional prism arc, evaluated in 2D world coordinates.
const KIND := 3
const COLOR := Color("#d7afff")
const REACH := [170.0,184.0,199.0]
const CHARGE := [0.50,0.43,0.36]
const SWEEP_SECONDS := [1.48,1.31,1.18]
const SWEEP_DEGREES := [44.0,57.0,72.0]
const COOLDOWN := [2.65,2.45,2.25]
const HALF_WIDTH := [8.0,10.5,13.0]
const PULSE := [5.0,6.0,7.0]
const SAMPLE_TIME := 0.09

static func reset(slot: Dictionary) -> void:
	slot["prism"] = {}

static func begin(slot: Dictionary, origin: Vector2, target: Vector2) -> void:
	var profile := clampi(int(slot.tier)-1,0,2)
	var side := -1.0 if int(slot.shots)%2 != 0 else 1.0
	slot.shots = int(slot.shots)+1
	slot.prism = {"phase":0,"left":CHARGE[profile],"aim":origin.angle_to_point(target),"side":side,"pulse_clock":0.0}

static func cast_ray(state: Dictionary, profile: int) -> Vector2:
	if int(state.phase) == 0: return Vector2.from_angle(float(state.aim))
	var arc: float = deg_to_rad(SWEEP_DEGREES[profile])
	var ratio := clampf(1.0-float(state.left)/SWEEP_SECONDS[profile],0.0,1.0)
	return Vector2.from_angle(float(state.aim)+lerpf(-arc*0.5,arc*0.5,ratio)*float(state.side))

static func beam_width(state: Dictionary, profile: int) -> float:
	if int(state.phase) == 0: return HALF_WIDTH[profile]*0.45
	var ratio := clampf(1.0-float(state.left)/SWEEP_SECONDS[profile],0.0,1.0)
	var bloom := smoothstep(0.68,0.9,ratio)*0.72 if profile == 2 else 0.0
	return HALF_WIDTH[profile]*(1.0+bloom)

static func intersects(origin: Vector2, direction: Vector2, at: Vector2, length: float, width: float) -> bool:
	var delta := at-origin
	var along := delta.dot(direction)
	if along < 4.0 or along > length: return false
	return absf(delta.cross(direction)) <= width

static func tick(slot: Dictionary, origin: Vector2, delta: float, enemies: Array[Dictionary], damage_enemy: Callable, cue: Callable) -> void:
	var state: Dictionary = slot.get("prism",{})
	if state.is_empty(): return
	var profile := clampi(int(slot.tier)-1,0,2)
	var budget := minf(0.22,maxf(0.0,delta))
	if int(state.phase) == 0:
		if float(state.left) > budget:
			state.left -= budget
			return
		budget -= float(state.left)
		state.phase = 1
		state.left = SWEEP_SECONDS[profile]
		if cue.is_valid(): cue.call(KIND,profile == 2)
	while budget > 0.00001 and float(state.left) > 0.00001:
		var step := minf(budget,minf(SAMPLE_TIME,float(state.left)))
		if float(state.pulse_clock) > 0.00001: step = minf(step,float(state.pulse_clock))
		state.left -= step
		budget -= step
		state.pulse_clock -= step
		if float(state.pulse_clock) > 0.00001: continue
		state.pulse_clock = SAMPLE_TIME
		var direction := cast_ray(state,profile)
		var width := beam_width(state,profile)
		for foe in enemies.duplicate():
			if float(foe.hp) <= 0.0: continue
			if intersects(origin,direction,foe.pos,REACH[profile],width):
				damage_enemy.call(foe,PULSE[profile],origin)
	if float(state.left) <= 0.00001:
		reset(slot)
		slot.cooldown = COOLDOWN[profile]

static func draw(c: Node2D, at: Vector2, slot: Dictionary) -> void:
	var state: Dictionary = slot.get("prism",{})
	if state.is_empty(): return
	var profile := clampi(int(slot.tier)-1,0,2)
	var origin := at
	var ray := cast_ray(state,profile)
	if int(state.phase) == 0:
		var charge := 1.0-float(state.left)/float(CHARGE[profile])
		var half_angle := deg_to_rad(float(SWEEP_DEGREES[profile])*0.5)
		var ghost := Color(COLOR,0.22+charge*0.27)
		for side in [-1,1]:
			var boundary := ray.rotated(float(side)*half_angle)
			c.draw_line(origin+boundary*12.0,origin+boundary*float(REACH[profile]),ghost,1.2,true)
		c.draw_arc(origin,11.0,0,TAU*maxf(0.02,charge),18,Color(COLOR,0.87),2.1,true)
		for n in range(4):
			var pos := origin+ray*(34.0+n*37.0)
			c.draw_circle(pos,1.45,ghost,true,-1,true)
		return
	var half := beam_width(state,profile)
	var full := ray*float(REACH[profile])
	var side := ray.orthogonal()
	c.draw_colored_polygon(PackedVector2Array([origin-side*half,origin+side*half,origin+full+side*half,origin+full-side*half]),Color(COLOR,0.22))
	c.draw_line(origin,origin+full,Color(COLOR,0.52),maxf(3.0,half*0.83),true)
	c.draw_line(origin,origin+full,Color("#eee2ff"),1.8,true)
	c.draw_circle(origin,4.6,Color("#f6ebff"),true,-1,true)
