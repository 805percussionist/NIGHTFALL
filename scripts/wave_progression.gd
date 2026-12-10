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

## Keep the opening night in four pairs, with less downtime.
func next_spawn_delay(still_pending: int) -> float:
	if wave == 1:
		return 7.5 if still_pending%2 == 0 else 0.72
	var pack_size := mini(7,3+floori(float(wave-2)/9.0))
	var already_sent := 6+wave*2-still_pending
	var intra_pack := maxf(0.24,0.52-0.006*wave)
	if already_sent%pack_size != 0:
		return intra_pack
	return maxf(1.28,3.4-wave*0.049)

func firing_range() -> float:
	# The training wave still grants the original target reach.
	return INF if wave <= 1 else minf(266.0,208.0+2.2*wave)
