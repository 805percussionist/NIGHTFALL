extends Node
signal wave_started(number: int, enemies: int)
signal wave_completed(number: int, reward: int)
signal campaign_completed
const MAX_WAVES := 50
var wave := 0
var remaining := 0
var active := false
func start_next_wave() -> bool:
	if active or wave >= MAX_WAVES:
		return false
	wave += 1
	remaining = 6 + wave * 2
	active = true
	wave_started.emit(wave, remaining)
	return true
func register_defeat() -> void:
	if not active:
		return
	remaining -= 1
	if remaining <= 0:
		active = false
		wave_completed.emit(wave, 25 + wave * 10)
		if wave == MAX_WAVES:
			campaign_completed.emit()
