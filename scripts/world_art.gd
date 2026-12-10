extends RefCounted
## Decoration only; no nodes, collision or changes to combat positions.
const FACADES := preload("res://assets/world/village_facades.png")
const VILLAGE_ROOMS := preload("res://assets/world/village_rooms.png")
const BASE := preload("res://assets/world/compound_rooms.png")
const ROOF := preload("res://assets/world/compound_roof.png")
const PROPS := preload("res://assets/world/courtyard_props.png")
const GROUND := Color("#3a4843")
const STONE := Color("#535955")
const EDGE := Color("#727569")
const GROVES := [
	Vector3(194,190,0.58),Vector3(757,208,0.70),Vector3(124,266,1.10),
	Vector3(808,308,1.32),Vector3(107,417,1.4),Vector3(862,447,1.48),
	Vector3(174,350,0.92),Vector3(798,389,1.08),Vector3(243,265,0.70),
	Vector3(739,171,0.52),Vector3(235,501,1.09),Vector3(685,524,1.07)
]
const FACILITY := [Vector3(370,441,0.73), Vector3(588,429,0.78),Vector3(596,369,0.64),Vector3(365,374,0.65)]
var far_homes: Array[Dictionary] = []
var stone_inlay: Array[PackedVector2Array] = []
var stone_tints: Array[Color] = []

func _init() -> void:
	for side in [-1,1]:
		for i in range(7):
			var t := float(i+1)/7
			var place := Vector2(480+side*(96+t*t*234),146+t*t*337)
			var variation: int = (i*3+(0 if side == -1 else 1))%4
			far_homes.append({"pos":place,"w":25.0+t*92.0,"variant":variation,"side":side})
	for i in range(96):
		var y := 156.0+float(i*97%492)
		var spread := 53+(y-155)*0.53
		var x := 480-spread+fposmod(float(i*83),2*spread)
		var scale := 0.46+((y-156.0)/496.0)*1.21
		var w := scale*(3.0+float(i%5)*1.7)
		var h := scale*(1.7+float(i%4)*0.7)
		stone_inlay.append(PackedVector2Array([Vector2(x-w,y),Vector2(x-0.65*w,y-h),
			Vector2(x+w*0.54,y-h*.72),Vector2(x+w,y+.1*h),Vector2(x+w*.68,y+h*.84),
			Vector2(x-w*.51,y+h)]))
		stone_tints.append(GROUND.lerp(Color("#647067"),0.22+float(i%5)*0.054))

func draw_landscape(target: Node2D, night_amount: float) -> void:
	# Gentle shoulder terrain hides the old flat ridge cutoff behind the village.
	var mottled := Color("#454f48").lerp(Color("#2d3c4a"),night_amount*.86)
	var darker := Color("#394845").lerp(Color("#293745"),night_amount*.83)
	var path := Color("#7f7660").lerp(Color("#4b5360"),night_amount*.88)
	for side in [-1.0,1.0]:
		var shore := PackedVector2Array([Vector2(480+side*844,230),Vector2(480+side*480,216),
			Vector2(480+side*299,205),Vector2(480+side*181,238),Vector2(480+side*113,303),
			Vector2(480+side*168,468),Vector2(480+side*319,610),Vector2(480+side*845,684)])
		target.draw_colored_polygon(shore,darker)
		for i in range(4):
			var h := 258.0+float(i)*71
			var x: float = 480+side*(213.0+float(i)*46.0)
			var terrace := PackedVector2Array([Vector2(x,h),Vector2(x+side*58,h-19),
				Vector2(x+side*143,h-24),Vector2(x+side*261,h+9),Vector2(x+side*240,h+37),
				Vector2(x+side*97,h+37),Vector2(x+side*15,h+25)])
			target.draw_colored_polygon(terrace,mottled.lerp(Color("#7c6b55"),0.10+float(i%2)*0.07))
			target.draw_line(Vector2(x+side*16,h+26),Vector2(x+side*110,h+36),path,1.4,true)
		var path_marks := PackedVector2Array([Vector2(480+side*186,254),Vector2(480+side*257,303),
			Vector2(480+side*281,358),Vector2(480+side*344,412),Vector2(480+side*391,464),
			Vector2(480+side*495,498),Vector2(480+side*659,535)])
		target.draw_polyline(path_marks,path.darkened(.30),8,true)
		target.draw_polyline(path_marks,path,3,true)
		for i in range(28):
			var angle := float(i)*.58
			var y := 282.0+float(i*59%301)
			var x: float = 480+side*(216.0+float(i*71%354)+(y-280)*0.22)
			var tone := mottled.lerp(path,.12+float(i%4)*.093)
			target.draw_line(Vector2(x,y),Vector2(x+cos(angle)*9.2,y+sin(angle)*2.1),tone,1.3,true)
		for i in range(10):
			var y := 250.0+float(i*63%299)
			var x: float = 480+side*(281.0+float(i*71%222)+(y-270)*.37)
			prop(target,6,Vector2(x,y),38.0+float(i%4)*8.0)

func draw_road(target: Node2D) -> void:
	target.draw_colored_polygon(PackedVector2Array([Vector2(392,159),Vector2(571,159),Vector2(932,630),Vector2(29,630)]),Color("#404c46"))
	target.draw_colored_polygon(PackedVector2Array([Vector2(434,149),Vector2(528,149),Vector2(842,651),Vector2(114,651)]),GROUND)
	for stone in range(stone_inlay.size()):
		target.draw_colored_polygon(stone_inlay[stone],stone_tints[stone])
	for side in [-1,1]:
		var edge := PackedVector2Array([Vector2(480+side*46,149),Vector2(480+side*90,222),
			Vector2(480+side*165,345),Vector2(480+side*254,479),Vector2(480+side*364,651)])
		target.draw_polyline(edge,Color("#303e3c"),7.0,true)
		target.draw_polyline(edge,EDGE,1.8,true)
		for i in range(15):
			var t := float(i+1)/16
			var y := 149+t*t*490
			var x: float = 480+side*(46+t*t*314)
			var h := 2.8+t*4.0
			target.draw_line(Vector2(x,y),Vector2(x+side*h,y+1),STONE,h*.54,true)

func draw_compound(target: Node2D, home: Vector2, roof_visible: bool, n := 0.0) -> void:
	# Floorboards and rooms remain in the same world footprint when the roof is toggled.
	var plaza := PackedVector2Array([home+Vector2(-132,-37),home+Vector2(130,-35),
		home+Vector2(148,67),home+Vector2(97,117),home+Vector2(-120,112),home+Vector2(-150,60)])
	target.draw_colored_polygon(plaza,Color("#6a6359").lerp(Color("#4e5159"),n*.36))
	for i in range(20):
		var y := home.y+35+float(i)*3.35
		var spread := 133.0-float(i)*1.38
		target.draw_line(Vector2(home.x-spread,y),Vector2(home.x+spread,y+2),Color("#75756d"),1)
	for p in FACILITY:
		prop(target,2 if p.y>=429 else 3,Vector2(p.x,p.y),47*p.z)
	prop(target,0,home+Vector2(-101,94),48)
	prop(target,4,home+Vector2(84,84),40)
	prop(target,1,home+Vector2(101,40),58)
	prop(target,7,home+Vector2(-37,105),39)
	prop(target,7,home+Vector2(35,105),39)
	prop(target,5,home+Vector2(8,104),52)
	var art_size := Vector2(245,142)
	var at := Rect2(home-Vector2(122.5,63),art_size)
	target.draw_texture_rect(BASE,at,false)
	if roof_visible: target.draw_texture_rect(ROOF,at,false)

func draw_village(target: Node2D, roofs_visible := true, draw_facades := true) -> void:
	var art := FACADES if roofs_visible else VILLAGE_ROOMS
	for h in far_homes:
		var pos: Vector2 = h.pos
		var size := Vector2(h.w,h.w*0.75)
		var part := Vector2((h.variant%2)*192,(h.variant/2)*144)
		if draw_facades:
			target.draw_texture_rect_region(art,Rect2(pos-Vector2(size.x*0.5,size.y),size),
				Rect2(part,Vector2(192,144)),Color.WHITE,false,true)
		var side: int = h.side
		if h.w > 45.0:
			var front := pos+Vector2(side*4.0,7.0)
			prop(target,7,front,h.w*.48)
			if h.variant == 3: prop(target,4,pos+Vector2(side*h.w*.37,6),h.w*.31)
	for tree in GROVES:
		prop(target,6,Vector2(tree.x,tree.y),40*tree.z)
		if tree.z > 1: prop(target,3,Vector2(tree.x-21,tree.y+7),24*tree.z)
	for i in range(7):
		var side := -1.0 if i%2 == 0 else 1.0
		var place := Vector2(480+side*(219.0+float(i%4)*37.0),275+float(i)*32.0)
		prop(target,4 if i%3==0 else 7,place,30+float(i%3)*7.0)

func draw_perimeter(target: Node2D, home: Vector2, integrity: float) -> void:
	if integrity <= 0.0: return
	var wear := 1.0-clampf(integrity/100.0,0.0,1.0)
	for i in range(32):
		var theta := i*TAU/32.0
		var post := home+Vector2(cos(theta)*165,sin(theta)*104)
		var approach := Vector2(-sin(theta)*165,cos(theta)*104).normalized()
		var base := Color("#74614d").lerp(Color("#5b4642"),wear)
		target.draw_line(post-approach*6.0,post+approach*6.0,base,3.5,true)
		target.draw_line(post+Vector2(-0.6,0.6),post+Vector2(-0.6,-6.4),Color("#443739"),3.5,true)
		target.draw_circle(post+Vector2(-.6,-6.8),1.6,Color("#a49172"),true,-1,true)

func prop(target: Node2D, key: int, pos: Vector2, size: float) -> void:
	var part := Vector2((key%4)*96,(key/4)*96)
	target.draw_texture_rect_region(PROPS,Rect2(pos-Vector2(size*.5,size*.74),Vector2.ONE*size),
		Rect2(part,Vector2.ONE*96),Color.WHITE,false,true)
