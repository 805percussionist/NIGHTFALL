extends RefCounted
const WEATHER := ["CLEAR","LOW MIST","LIGHT RAIN","CEDAR WIND","HEAVY RAIN"]
const SKY_SUNSET := [Color("#47254c"),Color("#783356"),Color("#c65159"),Color("#f5795a"),Color("#ffb575")]
const SKY_NIGHT := [Color("#141b30"),Color("#1d2840"),Color("#2c3854"),Color("#3d475e"),Color("#52576a")]
const SKY_DAY := [Color("#2e5770"),Color("#42798b"),Color("#6b9ba5"),Color("#92b5ba"),Color("#b4cbc7")]
var elapsed := 0.0
var night_amount := 0.0
var weather := 0
var in_siege := false

func set_wave(number: int, active: bool, time_in_wave: float, clock: float) -> void:
	in_siege = active
	weather = (maxi(1,number)-1)%WEATHER.size()
	night_amount = smoothstep(2.0,27.0,time_in_wave) if active else 0.0
	elapsed = clock

func label_text() -> String:
	var phase := ("SUNSET" if night_amount < 0.36 else ("DUSK" if night_amount < 0.87 else "NIGHT")) if in_siege else "DAYLIGHT"
	return phase+"  ·  "+WEATHER[weather]

func sky(target: Node2D) -> void:
	var col: Color
	for i in range(30):
		var sample := float(i)/29*4.0
		var a := mini(floori(sample),3)
		var low: Color = SKY_SUNSET[a].lerp(SKY_NIGHT[a],night_amount) if in_siege else SKY_DAY[a]
		var high: Color = SKY_SUNSET[a+1].lerp(SKY_NIGHT[a+1],night_amount) if in_siege else SKY_DAY[a+1]
		col = low.lerp(high,sample-a)
		target.draw_rect(Rect2(-1250,-650+i*25,3460,26),col)
	if in_siege and night_amount < 0.96:
		var center := Vector2(682,-48+night_amount*115)
		for i in range(6,0,-1):
			target.draw_circle(center,22+8*i,Color(1,0.34,0.17,0.065*(1-night_amount)))
		target.draw_circle(center,21,Color(1,0.72,0.43,1-night_amount))
	if night_amount > 0.20:
		for i in range(38):
			var pos := Vector2(8+(i*121)%955,-155+(i*83)%166)
			target.draw_circle(pos,0.9+(i%3)*0.28,Color(0.77,0.83,1.0,night_amount*0.75))

func foreground(target: Node2D) -> void:
	if not in_siege: return
	var tint := Color(0.33,0.11,0.21,0.13).lerp(Color(0.046,0.10,0.24,0.36),night_amount)
	target.draw_rect(Rect2(-1150,74,3280,1240),tint)
	if weather == 1:
		for i in range(25):
			var x := fposmod(i*131.0+elapsed*(12+i%5),1260.0)-110.0
			var y := 126.0+(i*63)%402
			var alpha := 0.03+float(i%4)*0.013
			target.draw_line(Vector2(x,y),Vector2(x+64+i%8*11,y+4),Color(0.58,0.70,0.76,alpha),6.0+float(i%3)*3.0,true)
	elif weather == 2 or weather == 4:
		var count := 80 if weather == 4 else 44
		for i in range(count):
			var x := fposmod(i*117.0-elapsed*86,1350.0)-185.0
			var y := fposmod(i*83.0+elapsed*(316.0+i%11*18),740.0)-115.0
			target.draw_line(Vector2(x,y),Vector2(x-5,y+12+(i%4)*3),Color(0.63,0.73,0.84,0.24),1.0,true)
	elif weather == 3:
		for i in range(25):
			var x := fposmod(i*127.0+elapsed*(43+i%4*7),1330.0)-175.0
			var y := 100+i*61%467+sin(elapsed*2.8+i)*10
			target.draw_line(Vector2(x,y),Vector2(x+5,y+2),Color(0.86,0.55,0.29,0.45),1.3,true)
