extends RefCounted

const GAMES_PER_INTERSTITIAL := 3
const INTERSTITIAL_COOLDOWN := 120
const APP_OPEN_COOLDOWN := 300
const INITIAL_OPEN_GRACE := 3
const AFTER_REWARD_COOLDOWN := 120

static func outside_cooldown(now: int, last: int, interval: int) -> bool:
	return last == 0 or now >= last + interval

static func can_open(launches: int, now: int, last: int, active: bool) -> bool:
	return launches > INITIAL_OPEN_GRACE and not active and outside_cooldown(now, last, APP_OPEN_COOLDOWN)
