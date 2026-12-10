extends RefCounted
## One phase clock is shared by the cue, sunrise and bird entry.
const SUN_APPEARS := 4.0
const FULL_DAY := 13.0
const QUIET_DB := -29.0
const DAY_DB := -7.0

static func disc_visible(seconds: float) -> bool:
	return seconds >= SUN_APPEARS

static func rise(seconds: float) -> float:
	return smoothstep(SUN_APPEARS,FULL_DAY,seconds)

static func light(seconds: float) -> float:
	return smoothstep(0.0,FULL_DAY,seconds)

static func cue_db(seconds: float) -> float:
	return lerpf(QUIET_DB,DAY_DB,light(seconds))
