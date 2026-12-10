extends RefCounted
## Presentation only. One bounded burst queue, no per-particle nodes.
const SPARK := preload("res://assets/effects/spark_05.png")
const Flip := preload("res://scripts/unity_flipbooks.gd")
const MAX_BURSTS := 6
const IMPACT_TIME := 0.23
const BREACH_TIME := 0.83

var active: Array[Dictionary] = []

func emit(at: Vector2, axis: Vector2, breach: bool = false) -> void:
	if active.size() >= MAX_BURSTS: active.pop_front()
	active.append({"at": at, "angle": axis.angle(), "age": 0.0, "breach": breach})

func tick(delta: float) -> void:
	for i in range(active.size()-1,-1,-1):
		active[i].age += delta
		var duration: float = BREACH_TIME if active[i].breach else IMPACT_TIME
		if active[i].age >= duration: active.remove_at(i)

func draw(layer: Node2D) -> void:
	for burst in active:
		var at: Vector2 = burst.at
		var angle: float = burst.angle
		var breach: bool = burst.breach
		var t: float = burst.age
		var u := t / (BREACH_TIME if breach else IMPACT_TIME)
		if breach:
			var cloud_size := Vector2(41.0,30.0).lerp(Vector2(100.0,68.0),u)
			var center := at+Vector2(0.0,-19.0)*u
			Flip.draw_frame(layer,Flip.Clip.BREACH_DUST,u,center,cloud_size,
				Color(0.87,0.71,0.56,0.53*(1.0-u)))
			if t < 0.22:
				Flip.draw_frame(layer,Flip.Clip.FIRE_PUFF,t/0.22,at-Vector2(0.0,4.0),Vector2(21.0,16.0),
					Color(1.0,0.76,0.57,0.46*(1.0-t/0.22)))
		for i in range(7 if breach else 4):
			var ray := angle + (float(i)-1.5)*0.43 if not breach else angle + float(i)*TAU/7.0
			var travel := (12.0+float(i%3)*8.0)*(1.0-pow(1.0-u,2.0))*(2.0 if breach else 1.0)
			var p := at+Vector2.from_angle(ray)*travel+Vector2(0.0,-t*(15.0 if breach else 5.0))
			var width := (12.0 if breach else 9.0)*(1.0-0.44*u)
			layer.draw_set_transform(p,ray)
			layer.draw_texture_rect(SPARK,Rect2(-width*0.5,-width*0.5,width,width),false,
				Color(1.0,0.73-float(i%2)*0.18,0.39,0.94*(1.0-u)))
			layer.draw_set_transform(Vector2.ZERO)
