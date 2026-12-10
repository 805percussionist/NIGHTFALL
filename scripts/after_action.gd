extends RefCounted
var kills := 0
var damage_dealt := 0.0
var damage_received := 0.0
var rewards := 0
var elapsed := 0.0
func snapshot(wave: int) -> Dictionary:
	return {"wave": wave, "kills": kills, "damage_dealt": damage_dealt, "damage_received": damage_received, "rewards": rewards, "elapsed_seconds": elapsed}
func reset() -> void:
	kills = 0
	damage_dealt = 0.0
	damage_received = 0.0
	rewards = 0
	elapsed = 0.0
