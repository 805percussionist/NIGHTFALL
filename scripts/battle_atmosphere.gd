extends RefCounted
const Dawn := preload("res://scripts/dawn_timing.gd")
var dawn_elapsed := Dawn.FULL_DAY

const WEATHER := ["CLEAR","LOW MIST","LIGHT RAIN","CEDAR WIND","HEAVY RAIN"]
var elapsed := 0.0
var night_amount := 0.0
var weather := 0
var in_siege := false

func set_wave(number: int, active: bool, time_in_wave: float, clock: float, dawn_seconds: float = Dawn.FULL_DAY) -> void:
	dawn_elapsed = dawn_seconds
	in_siege = active
	weather = (maxi(1,number)-1)%WEATHER.size()
	night_amount = smoothstep(3.0,22.0 if number == 1 else 24.0,time_in_wave) if active else 0.0
	elapsed = clock

func label_text() -> String:
	var phase := ("SUNSET" if night_amount < 0.36 else ("DUSK" if night_amount < 0.87 else "NIGHT")) if in_siege else ("DAWN" if dawn_elapsed < Dawn.FULL_DAY else "DAYLIGHT")
	return phase+"  ·  "+WEATHER[weather]
