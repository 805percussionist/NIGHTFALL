extends RefCounted
## Native Godot 2D atmospheric depth: world-space textures and vertex-colored shafts.
## No framebuffer processing, expensive volumetric shader, flash-white, or RNG in the render loop.
const Flip := preload("res://scripts/unity_flipbooks.gd")
const Dawn := preload("res://scripts/dawn_timing.gd")
const CLOUD = preload("res://assets/weather/smoke_01.png")
const MIST = preload("res://assets/weather/smoke_05.png")
const GLOW = preload("res://assets/weather/light_01.png")
const LANTERNS := [Vector2(389,385),Vector2(478,385),Vector2(567,385),Vector2(277,302),Vector2(683,302),Vector2(225,390),Vector2(735,390)]
const SUN := Vector2(643,107)
const VIEW := Rect2(-285,28,1530,655)

func sun_strength(air) -> float:
	return (1.0 - smoothstep(0.09,0.83,air.night_amount)) if air.in_siege else 0.11

func storm_flash(air) -> float:
	if not air.in_siege or air.weather != 4: return 0.0
	var cycle := fposmod(float(air.elapsed) + 9.9,21.0)
	return smoothstep(1.05,1.16,cycle)*(1.0-smoothstep(1.17,1.95,cycle))

func fog_opacity(air) -> float:
	var by_weather := 0.08 if air.weather == 1 else (0.038 if air.weather == 4 else 0.022)
	return (by_weather + float(air.night_amount)*0.076) if air.in_siege else 0.031

func soft(target: Node2D, tex: Texture2D, at: Vector2, dims: Vector2, color: Color) -> void:
	target.draw_texture_rect(tex,Rect2(at-dims*0.5,dims),false,color)

func draw_sky(target: Node2D, air) -> void:
	var dusk := sun_strength(air)
	var n: float = air.night_amount
	var time: float = air.elapsed
	var dawn_seconds: float = air.dawn_elapsed
	var morning_light := Dawn.light(dawn_seconds)
	var peach := smoothstep(2.0,20.0,dawn_seconds)
	var blue := smoothstep(22.0,Dawn.FULL_DAY,dawn_seconds)
	var skyline := Color("#49344e").lerp(Color("#ff9b70"),peach).lerp(Color("#91abb7"),blue)
	var upper := Color("#222943").lerp(Color("#75475e"),peach).lerp(Color("#466b85"),blue)
	if air.in_siege:
		skyline = Color("#cf674f").lerp(Color("#32354d"),n)
		upper = Color("#53304b").lerp(Color("#1c223d"),n)
	target.draw_polygon(PackedVector2Array([Vector2(-1400,-620),Vector2(2300,-620),Vector2(2300,163),Vector2(-1400,163)]),PackedColorArray([upper,upper,skyline,skyline]))
	for i in range(6):
		var x := fposmod(float(i)*268+time*(5.0+float(i%3)) ,1830.0)-350.0
		var y := 82.0+float(i*23%46)
		var color := Color("#e78a80").lerp(Color("#6c688b"),n) if air.in_siege else Color("#d8c9bc")
		if not air.in_siege: color = Color("#ac7490").lerp(Color("#ffd0a3"),peach).lerp(Color("#d8c9bc"),blue)
		color.a = 0.40 if air.weather == 4 else 0.29
		Flip.draw_loop(target,Flip.Clip.CLOUD_1 + i%4,time*(0.08+float(i%4)*0.014)+i*0.19,
			Vector2(x,y),Vector2(310+float(i%3)*60,57+float(i%4)*4),color)
	if air.in_siege and dusk > 0.07:
		var core := SUN + Vector2(0,18*n)
		soft(target,GLOW,core,Vector2(215,127),Color(1.0,0.53,0.27,dusk*0.68))
		target.draw_circle(core,16.0,Color(1.0,0.80,0.53,dusk*0.95),true,-1,true)
	if not air.in_siege:
		var lift := Dawn.rise(dawn_seconds)
		var dawn_origin := Vector2(643.0,lerpf(186.0,91.0,lift))
		soft(target,GLOW,dawn_origin,Vector2(260,128),Color(1.0,0.57,0.31,0.20+0.43*morning_light))
		if Dawn.disc_visible(dawn_seconds):
			# Over the highest local ridge; its geometry still occludes the lower part of the disc.
			dawn_origin.y = lerpf(145.0,91.0,lift)
			var opacity := smoothstep(Dawn.SUN_APPEARS,Dawn.SUN_APPEARS+2.0,dawn_seconds)
			target.draw_circle(dawn_origin,15.0,Color(1.0,0.83,0.53,opacity),true,-1,true)
	if n > 0.42:
		for i in range(27):
			var x := float(11+(i*97)%952)
			var y := float(75+(i*47)%50)
			var strength := n*(0.38+sin(time*1.3+float(i))*0.12)
			target.draw_circle(Vector2(x,y),0.7+float(i%4)*0.22,Color(0.88,0.85,1.0,strength),true,-1,true)

func shaft(target: Node2D, from: Vector2, end: Vector2, width: float, hue: Color, opacity: float) -> void:
	var axis := end-from
	var cross := axis.normalized().orthogonal()
	var near := from+axis*0.05
	var middle := from+axis*0.43
	var start_color := Color(hue,opacity)
	var mid_color := Color(hue,opacity*0.48)
	var clear := Color(hue,0)
	# A broad low-opacity veil and a narrower brighter core, feathered at both ends.
	target.draw_polygon(PackedVector2Array([near-cross*5,near+cross*5,middle+cross*width,middle-cross*width]),PackedColorArray([start_color,start_color,mid_color,mid_color]))
	target.draw_polygon(PackedVector2Array([middle-cross*width,middle+cross*width,end+cross*width*1.55,end-cross*width*1.55]),PackedColorArray([mid_color,mid_color,clear,clear]))

func draw_land(target: Node2D, air) -> void:
	var n: float = air.night_amount
	var time: float = air.elapsed
	var dusk := sun_strength(air)
	var dawn_time: float = air.dawn_elapsed
	var light := Dawn.light(dawn_time)
	var base := Color(0.15,0.16,0.32,0.26*n) if air.in_siege else Color(0.25,0.14,0.32,0.25*(1.0-light))
	target.draw_rect(VIEW,base)
	if air.in_siege and dusk > 0.035:
		for i in range(8):
			var shift := sin(time*0.33+float(i)*0.68)*15.0
			var end := Vector2(155.0+i*71.0+shift,492.0+i%3*40.0)
			var strength := dusk*(0.16+0.022*float(i%4))*(0.88+sin(time*0.8+float(i))*0.12)
			var hue := Color("#ffb05c").lerp(Color("#f57555"),float(i%3)*0.22)
			shaft(target,SUN+Vector2(-7+float(i%4)*5,13),end,12.0+float(i%4)*6,hue,strength)
		soft(target,GLOW,Vector2(625,177),Vector2(510,129),Color(1,0.40,0.17,dusk*0.21))
	if not air.in_siege and Dawn.disc_visible(dawn_time):
		var lift := Dawn.rise(dawn_time)
		var rim := smoothstep(Dawn.SUN_APPEARS,22.0,dawn_time)*(1.0-0.75*smoothstep(32.0,Dawn.FULL_DAY,dawn_time))
		var origin := Vector2(643.0,lerpf(145.0,91.0,lift))
		for i in range(6):
			var drift := sin(time*0.24+float(i))*8.0
			var end := Vector2(180.0+float(i)*104.0+drift,495.0+float(i%3)*35.0)
			shaft(target,origin,end,15.0+float(i%3)*8.0,Color("#ffc480").lerp(Color("#fa9e76"),float(i%3)*0.3),0.15*rim)
		soft(target,GLOW,Vector2(645,181),Vector2(485,124),Color(1.0,0.57,0.30,0.20*rim))
	var fog := fog_opacity(air)
	if not air.in_siege: fog = lerpf(0.118,0.031,light)
	for i in range(16):
		var far := i < 10
		var x := fposmod(float(i)*167.0+time*(7.0+float(i%6)*2.1),1660.0)-305.0
		var y := 177.0+float(i*19%124) if far else 307.0+float(i*67%246)
		var fade := (0.7+sin(time*0.44+float(i))*0.20) * (1.5 if far else 0.77)
		var dims := Vector2(235+float(i%5)*38,34+float(i%4)*10) if far else Vector2(178+float(i%6)*38,28+float(i%4)*8)
		var color := Color("#dfa2a2").lerp(Color("#b0b8e0"),n)
		color.a = fog*fade
		soft(target,MIST if i%3 == 0 else CLOUD,Vector2(x,y),dims,color)
	draw_animated_mist(target,air,fog)
	for i in range(LANTERNS.size()):
		var flicker := .83+sin(time*2.8+float(i))*0.11+sin(time*5.8+float(i%3))*0.05
		var lamp_strength := ((0.12+float(air.night_amount)*0.45) if air.in_siege else lerpf(0.43,0.09,light))*flicker
		var at: Vector2 = LANTERNS[i]
		soft(target,GLOW,at,Vector2(110,91),Color(1,0.54,0.21,lamp_strength))
		var soft_core := Color(1.0,0.75,0.43,lamp_strength)
		target.draw_circle(at,2.2,soft_core,true,-1,true)
		var wick := Flip.Clip.HEARTH if i == 1 else Flip.Clip.LANTERN
		Flip.draw_loop(target,wick,time*(0.72+float(i%3)*0.09)+float(i)*0.33,at-Vector2(0.0,3.6),
			Vector2(15.0,21.0) if i == 1 else Vector2(12.0,16.0),
			Color(1.0,0.75 if i == 1 else 0.88,0.42 if i == 1 else 0.69,lamp_strength*1.47))
	# One faint, thinning thread above the home, never across the combat lane.
	Flip.draw_loop(target,Flip.Clip.CHIMNEY_SMOKE,time*0.28,Vector2(435.0+sin(time*0.39)*6.0,306.0),
		Vector2(41.0,55.0),Color(0.78,0.79,0.87,0.13+n*0.09))
	if not air.in_siege: return
	if air.weather == 2 or air.weather == 4:
		draw_rain(target,air)
	elif air.weather == 3:
		draw_wind(target,air)
	elif air.weather == 0:
		draw_embers(target,air)

func draw_animated_mist(target: Node2D, air, fog: float) -> void:
	var time: float = air.elapsed
	var n: float = air.night_amount
	var haze := Color("#e4b7ae").lerp(Color("#b8c7e7"),n)
	# Stay out of the live fighting area. Ridges and roadside verges only.
	for i in range(6):
		var at: Vector2
		var size: Vector2
		if i < 3:
			at = Vector2(164.0+float(i)*308.0+sin(time*0.11+float(i))*48.0,182.0+float(i%2)*22.0)
			size = Vector2(280.0,49.0)
		else:
			at = Vector2(([154.0,809.0,760.0][i-3] as float)+sin(time*0.16+float(i))*18.0,([422.0,395.0,493.0][i-3] as float))
			size = Vector2(200.0,48.0)
		var clip := Flip.Clip.RIDGE_MIST if i < 3 else Flip.Clip.VERGE_MIST
		var opacity := minf(0.27,fog*(1.85 if i < 3 else 1.57))
		Flip.draw_loop(target,clip,time*(0.13+float(i%3)*0.018)+float(i)*0.31,at,size,Color(haze,opacity))

func draw_rain(target: Node2D, air) -> void:
	var heavy: bool = air.weather == 4
	var t: float = air.elapsed
	var total := 116 if heavy else 64
	for i in range(total):
		var front := i%5 == 0
		var speed := 326.0+float(i%11)*17.0
		var x := fposmod(float(i)*117.0+t*(96.0 if heavy else 55.0),1410.0)-208.0
		var y := fposmod(float(i)*83.0+t*speed,665.0)+32.0
		var length := 20.0+float(i%5)*3.0 if front else 9.0+float(i%6)*2.3
		var p := Vector2(x,y)
		var hue := Color(0.62,0.78,0.95,0.25 if front else 0.15)
		target.draw_line(p,p+Vector2(length*(0.39 if heavy else 0.24),length),hue,1.37 if front else 0.82,true)
	for i in range(18 if heavy else 10):
		var x := 95.0+float(i*129%760)
		var y := 226.0+float(i*67%323)
		var phase := fposmod(t*1.5+float(i)*0.383,1.0)
		var at := Vector2(x,y)
		var color := Color(0.57,0.69,0.82,(1.0-phase)*0.24)
		target.draw_set_transform(at,0.0,Vector2(1.0,0.38))
		target.draw_arc(Vector2.ZERO,2.2+phase*9.0,0,TAU,13,color,0.82,true)
		target.draw_set_transform(Vector2.ZERO)
		if i%4 == 0: soft(target,GLOW,at,Vector2(42,11),Color(1,0.53,0.27,0.16))
	var pulse := storm_flash(air)
	if pulse > 0.01:
		target.draw_rect(VIEW,Color(0.57,0.66,0.93,pulse*0.075))
		var bolt := PackedVector2Array([Vector2(810,69),Vector2(784,94),Vector2(809,91),Vector2(770,135)])
		target.draw_polyline(bolt,Color(0.67,0.77,1.0,pulse*0.42),2.0,true)
		soft(target,GLOW,Vector2(784,103),Vector2(130,80),Color(0.55,0.67,1.0,pulse*0.34))

func draw_wind(target: Node2D, air) -> void:
	var t: float = air.elapsed
	for i in range(29):
		var speed := 51.0+float(i%7)*9.0
		var x := fposmod(float(i)*109.0+t*speed,1380.0)-175.0
		var y := 111.0+float(i*61%449)+sin(t*3.3+float(i))*11.0
		var center := Vector2(x,y)
		var d := Vector2.from_angle(t*4.3+float(i)*0.64)*3.3
		var cross := d.orthogonal()*0.42
		var tone := Color("#efa869").lerp(Color("#886c81"),air.night_amount)
		tone.a = 0.67
		target.draw_colored_polygon(PackedVector2Array([center+d,center+cross,center-d,center-cross]),tone)
		if i%5 == 0:
			target.draw_line(center-Vector2(30,3),center-Vector2(8,1),Color(0.76,0.65,0.62,0.15),0.9,true)

func draw_embers(target: Node2D, air) -> void:
	for i in range(15):
		var t := float(air.elapsed)
		var phase := fposmod(t*(0.25+float(i%4)*0.038)+float(i)*0.373,1.0)
		var direction := -1.0 if i%2==0 else 1.0
		var at := Vector2(480.0+direction*(47.0+float(i%6)*22.0)+sin(t*0.62+float(i))*8.0,413.0-phase*117.0)
		var alpha := sin(PI*phase)*(0.21+float(air.night_amount)*0.31)
		target.draw_circle(at,1.0+float(i%3)*0.31,Color(1.0,0.60,0.27,alpha),true,-1,true)
