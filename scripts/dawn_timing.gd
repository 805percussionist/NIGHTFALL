extends RefCounted
## One phase clock is shared by the cue, sunrise and bird entry.
const SUN_APPEARS := 14.0
const BIRDS_ENTER := 27.0
const FULL_DAY := 52.0
const QUIET_DB := -36.0
const DAY_DB := -7.0

static func disc_visible(seconds: float) -> bool:
	return seconds >= SUN_APPEARS

static func rise(seconds: float) -> float:
	return smoothstep(SUN_APPEARS,FULL_DAY,seconds)

static func light(seconds: float) -> float:
	return smoothstep(0.0,FULL_DAY,seconds)

static func bird_db(seconds: float) -> float:
	return lerpf(-29.0,-5.0,smoothstep(BIRDS_ENTER,FULL_DAY,seconds))

static func wind_db(seconds: float) -> float:
	return lerpf(-26.0,-80.0,smoothstep(3.0,33.0,seconds))

static func cue_db(seconds: float) -> float:
	return lerpf(QUIET_DB,DAY_DB,1.0-pow(1.0-light(seconds),1.6))
