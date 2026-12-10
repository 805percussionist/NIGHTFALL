extends RefCounted
## Four approach bands in the same coordinates used by the wave launcher.
const STARTS := [Vector2(350,80),Vector2(890,230),Vector2(350,534),Vector2(70,230)]
const ENDS := [Vector2(610,80),Vector2(890,465),Vector2(610,534),Vector2(70,465)]
const NAMES := ["NORTH","EAST","SOUTH","WEST"]

static func sample_origins() -> Array[Vector2]:
	# Keep the existing four draws and order, including the RNG cadence.
	return [
		Vector2(randf_range(STARTS[0].x, ENDS[0].x), STARTS[0].y),
		Vector2(STARTS[1].x, randf_range(STARTS[1].y, ENDS[1].y)),
		Vector2(randf_range(STARTS[2].x, ENDS[2].x), STARTS[2].y),
		Vector2(STARTS[3].x, randf_range(STARTS[3].y, ENDS[3].y))
	]

static func count_queued(remaining: int, edge: int) -> int:
	if remaining <= 0 or edge < 0 or edge >= 4: return 0
	return (remaining + (4 - edge) % 4) / 4

static func draw_entries(canvas: Node2D, home: Vector2, remaining: int) -> void:
	var font := ThemeDB.fallback_font
	for edge in range(4):
		var a: Vector2 = STARTS[edge]
		var b: Vector2 = ENDS[edge]
		var mid := (a + b) * 0.5
		var axis := a.direction_to(b)
		var inward := mid.direction_to(home)
		var center_normal := Vector2(-axis.y, axis.x)
		if center_normal.dot(inward) < 0.0: center_normal = -center_normal
		var is_next := remaining > 0 and remaining % 4 == edge
		var count := count_queued(remaining,edge)
		var hue := Color("#f9b66e") if is_next else (Color("#9ebccf") if remaining < 0 or count > 0 else Color("#617786"))
		# The thin dotted span is the actual spawn band, not a fake entrance point.
		for i in range(1,15):
			var begin := a.lerp(b, i/16.0)
			canvas.draw_line(begin, begin + axis*8.0, Color(hue,0.7), 2.0, true)
		for endpoint in [a,b]:
			canvas.draw_line(endpoint-center_normal*5.0, endpoint+center_normal*6.0, hue, 2.0, true)
		var mark := mid + center_normal*10.0
		var tip := mark + center_normal*10.0
		canvas.draw_colored_polygon(PackedVector2Array([tip, mark-axis*9.0, mark+axis*9.0]), hue)
		var title: String = NAMES[edge] + (" INGRESS" if remaining < 0 else ("  %d QUEUED" % count if count > 0 else "  CLEAR"))
		var label_width := font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
		var center := mid + center_normal * (73.0 if edge == 2 else (37.0 if edge == 0 else label_width*0.5+25.0))
		var rect := Rect2(center-Vector2(label_width*0.5+9.0,12.0),Vector2(label_width+18.0,24.0))
		canvas.draw_rect(rect,Color("#111925"))
		canvas.draw_rect(rect,Color(hue,0.68),false,1.5)
		canvas.draw_string(font,center+Vector2(-label_width*0.5,6.0),title,HORIZONTAL_ALIGNMENT_LEFT,-1,17,hue)
