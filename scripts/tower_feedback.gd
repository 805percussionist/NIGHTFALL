extends RefCounted
## Decorative combat feedback. No nodes per shot; no changes to targeting or damage.
const Flip := preload("res://scripts/unity_flipbooks.gd")
const LIFETIMES := [0.26,0.46,0.38]
const LIMIT := 16
const PALETTE := [Color("#ffbc64"),Color("#ed8261"),Color("#83dfea")]
var active: Array[Dictionary] = []

func record(kind: int, origin: Vector2, hit: Vector2, forks: Array[Vector2], radius: float, cap: bool) -> void:
	if active.size() >= LIMIT: active.pop_front()
	active.append({"kind":kind,"origin":origin,"hit":hit,"arcs":forks,"radius":radius,"cap":cap,"age":0.0})

func tick(delta: float) -> void:
	for i in range(active.size()-1,-1,-1):
		active[i].age += delta
		if active[i].age >= LIFETIMES[active[i].kind]: active.remove_at(i)

func draw(layer: Node2D) -> void:
	for cue in active:
		var origin: Vector2 = cue.origin - Vector2(0.0,12.0)
		var hit: Vector2 = cue.hit
		var kind: int = cue.kind
		var u: float = cue.age / LIFETIMES[kind]
		var tint := Color(PALETTE[kind],(1.0-u)*0.8)
		match kind:
			0: _repeater(layer,origin,hit-Vector2(0.0,18.0),cue.arcs,u,tint)
			1: _mortar(layer,origin,hit,cue.radius,cue.cap,u,tint)
			2: _frost(layer,origin,hit,cue.radius,cue.cap,u,tint)

func _repeater(layer: Node2D, origin: Vector2, hit: Vector2, forks: Array, u: float, tint: Color) -> void:
	var delta := hit-origin
	var axis := delta.normalized()
	if u < 0.5:
		layer.draw_line(hit-axis*minf(44.0,delta.length()),hit,Color(tint,tint.a*0.65),2.2,true)
		layer.draw_line(hit-axis*minf(27.0,delta.length()),hit,Color(1.0,0.89,0.62,tint.a),1.0,true)
	for i in range(3):
		var ray := axis.rotated((float(i)-1.0)*0.58)
		var tip := hit+ray*(6.0+u*14.0)
		layer.draw_line(tip-ray*4.0,tip,tint,1.35,true)
	for target in forks:
		var to: Vector2 = target-Vector2(0.0,18.0)
		var along := to-hit
		var side := along.normalized().orthogonal()*7.0
		layer.draw_polyline(PackedVector2Array([hit,hit+along*0.32+side,hit+along*0.63-side*0.4,to]),
			Color("#fff5cd",tint.a),2.25,true)

func _mortar(layer: Node2D, origin: Vector2, hit: Vector2, radius: float, cap: bool, u: float, tint: Color) -> void:
	# This short-lived dashed arch is a trajectory trace, not a delayed projectile.
	if u < 0.42:
		for i in range(7):
			var a := float(i)/7.0
			var b := minf(1.0,a+0.081)
			layer.draw_line(origin.lerp(hit,a)-Vector2(0.0,sin(a*PI)*43.0),
				origin.lerp(hit,b)-Vector2(0.0,sin(b*PI)*43.0),Color(tint,tint.a*0.56),1.65,true)
	var growth := 1.0-pow(1.0-u,2.0)
	var reach := maxf(9.0,radius*growth)
	layer.draw_set_transform(hit,0.0,Vector2(1.0,0.62))
	layer.draw_arc(Vector2.ZERO,reach,0.0,TAU,30,tint,2.15,true)
	if cap and u > 0.2:
		layer.draw_arc(Vector2.ZERO,maxf(6.0,radius*(u-0.2)*0.88),0.0,TAU,26,
			Color(1.0,0.67,0.42,tint.a*0.75),1.6,true)
	layer.draw_set_transform(Vector2.ZERO)
	if u < 0.7:
		Flip.draw_frame(layer,Flip.Clip.BREACH_DUST,u,hit-Vector2(0.0,4.0+u*9.0),Vector2(27.0,20.0).lerp(Vector2(62.0,46.0),u),Color(0.95,0.64,0.47,(1.0-u)*0.33))

func _frost(layer: Node2D, origin: Vector2, hit: Vector2, radius: float, cap: bool, u: float, tint: Color) -> void:
	var beam := hit-origin
	var side := beam.orthogonal().normalized()
	if u < 0.55:
		for i in range(4):
			var a := 0.19*float(i)+0.22
			var p := origin+beam*a
			layer.draw_line(p-side*2.0,p+beam*0.10+side*2.0,tint,1.45,true)
	if cap:
		layer.draw_set_transform(hit,0.0,Vector2(1.0,0.65))
		layer.draw_arc(Vector2.ZERO,8.0+(radius-8.0)*u,0.0,TAU,24,Color(tint,tint.a*0.76),1.6,true)
		layer.draw_set_transform(Vector2.ZERO)
	for i in range(6 if cap else 3):
		var ray := Vector2.from_angle(float(i)*TAU/(6.0 if cap else 3.0)+PI/6.0)
		var at := hit+ray*(5.0+u*(radius*0.66 if cap else 14.0))
		var off := ray.orthogonal()*2.0
		layer.draw_colored_polygon(PackedVector2Array([at+ray*4.0,at+off,at-ray*3.0,at-off]),tint)
