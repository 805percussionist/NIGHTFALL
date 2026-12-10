extends RefCounted
## North/east/south/west mirror around the existing homestead. Waypoints
## 0/1 approach, 2 is the perimeter gate, 3 is the homestead strike line.
const PATHS := [
	[Vector2(480,78),Vector2(480,160),Vector2(480,246),Vector2(480,308)],
	[Vector2(888,350),Vector2(776,350),Vector2(645,350),Vector2(528,350)],
	[Vector2(480,622),Vector2(480,540),Vector2(480,454),Vector2(480,392)],
	[Vector2(72,350),Vector2(184,350),Vector2(315,350),Vector2(432,350)],
]
const LABELS := ["NORTH","EAST","SOUTH","WEST"]
const PADS := [
	Vector2(432,168),Vector2(528,168),Vector2(768,304),Vector2(768,396),
	Vector2(432,532),Vector2(528,532),Vector2(192,304),Vector2(192,396),
]
const PAD_TAGS := ["N1","N2","E1","E2","S1","S2","W1","W2"]
const PAD_COUNT := 8

static func path(edge: int) -> Array:
	return PATHS[posmod(edge,4)]

static func pad_position(id: int) -> Vector2:
	assert(id >= 0 and id < PAD_COUNT)
	return PADS[id]

static func begin(enemy: Dictionary, edge: int) -> void:
	enemy["lane"] = posmod(edge,4)
	enemy["lane_step"] = 1
	enemy["pos"] = path(edge)[0]
	enemy["slow_remaining"] = 0.0

static func advance(enemy: Dictionary, speed: float, delta: float, intact: bool) -> Dictionary:
	var route := path(int(enemy.get("lane",0)))
	var pos: Vector2 = enemy["pos"]
	var index := clampi(int(enemy.get("lane_step",1)),1,3)
	var stop := 2 if intact and index <= 2 else 3
	var budget := maxf(0.0,speed*delta)
	var first_pos := pos
	var facing: Vector2 = route[index]-pos
	while index <= stop:
		var target: Vector2 = route[index]
		var distance := pos.distance_to(target)
		if distance > budget:
			pos = pos.move_toward(target,budget)
			break
		budget -= distance
		pos = target
		if index == stop: break
		index += 1
		facing = route[index]-pos
	enemy["pos"] = pos
	enemy["lane_step"] = index
	var at_target: bool = index == stop and pos.distance_squared_to(route[stop]) < 0.001
	# Ignore a repaired perimeter for a unit which already passed through its gate.
	return {"moving":not first_pos.is_equal_approx(pos),"direction":facing,"contact":(1 if stop == 2 else 2) if at_target else 0,"target":route[stop]}

static func progress(enemy: Dictionary) -> float:
	var route := path(int(enemy.get("lane",0)))
	var step := clampi(int(enemy.get("lane_step",1)),1,3)
	var from: Vector2 = route[step-1]
	var to: Vector2 = route[step]
	var pos: Vector2 = enemy["pos"]
	return (float(step)-1.0)+clampf(from.distance_to(pos)/maxf(1.0,from.distance_to(to)),0.0,1.0)

static func draw_routes(canvas: Node2D, remaining: int) -> void:
	var font := ThemeDB.fallback_font
	for edge in range(4):
		var route := PackedVector2Array(PATHS[edge])
		var tint := Color("#fac582") if remaining > 0 and remaining%4 == edge else Color("#a8bdc3")
		var direction := route[0].direction_to(route[1])
		var side := direction.orthogonal()
		for i in [1,3,5]:
			var mid := route[0].lerp(route[2],float(i)/7.0)
			canvas.draw_polyline(PackedVector2Array([mid-direction*5+side*6,mid+direction*4,mid-direction*5-side*6]),Color(tint,0.82),1.7,true)
		var entry := route[2]+Vector2(0,15) if edge == 2 else route[0].lerp(route[1],0.05)
		canvas.draw_circle(entry,8.0,Color(tint,0.92),false,2.0,true)
		var count := (remaining+(4-edge)%4)/4 if remaining > 0 else 0
		var title: String = LABELS[edge] + ("  %d" % count if remaining >= 0 else " ENTRY")
		var position := entry-direction*5.0+side*13.0
		if edge == 2:
			# Callout is drawn near the gate, safely above the centered resource panel.
			position = entry+Vector2(30,-19)
			canvas.draw_line(entry+Vector2(8,0),position+Vector2(-7,-5),Color(tint,0.75),1.4,true)
			canvas.draw_rect(Rect2(position-Vector2(5,13),Vector2(102,18)),Color("#16212b"))
		canvas.draw_string(font,position,title,HORIZONTAL_ALIGNMENT_LEFT,-1,13,tint)
