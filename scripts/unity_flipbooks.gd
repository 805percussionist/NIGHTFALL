extends RefCounted
## Sprite-only adapter; eleven 24-frame sequences in a single padded alpha atlas.
const ATLAS := preload("res://assets/effects/unity_labs_flipbooks.webp")
const FRAMES := 24
const COLS := 8
const CELL := 48
enum Clip { RIDGE_MIST, VERGE_MIST, BREACH_DUST, CHIMNEY_SMOKE, LANTERN, HEARTH, FIRE_PUFF, CLOUD_1, CLOUD_2, CLOUD_3, CLOUD_4 }

static func cell_for(clip: int, phase: float) -> Rect2:
	var i := mini(FRAMES-1,floori(clampf(phase,0.0,1.0)*FRAMES))
	return Rect2((i%COLS)*CELL,(clip*3+floori(float(i)/COLS))*CELL,CELL,CELL)

static func draw_frame(target: Node2D, clip: int, phase: float, at: Vector2, size: Vector2, tint: Color) -> void:
	target.draw_texture_rect_region(ATLAS,Rect2(at-size*0.5,size),cell_for(clip,phase),tint,false,true)

static func draw_loop(target: Node2D, clip: int, phase: float, at: Vector2, size: Vector2, tint: Color) -> void:
	# Ping-pong the sequence and blend adjacent frames, so mist changes shape
	# without popping at the wrap or crawling on low-rate displays.
	var u := 1.0-absf(fposmod(phase,2.0)-1.0)
	var frame := u*float(FRAMES-1)
	var part := frame-floorf(frame)
	draw_frame(target,clip,(floorf(frame)+0.5)/FRAMES,at,size,Color(tint,tint.a*(1.0-part)))
	if part > 0.01:
		draw_frame(target,clip,(floorf(frame)+1.5)/FRAMES,at,size,Color(tint,tint.a*part))
