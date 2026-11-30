extends RefCounted

const Rules = preload("res://services/ad_frequency.gd")

func run(t) -> void:
	for launches in [0,1,2,3]:
		t.check(not Rules.can_open(launches, 1000, 0, false),"first three launches are free of app-open ads")
	t.check(Rules.can_open(4, 1000, 0, false),"fourth opening can qualify")
	t.check(not Rules.can_open(4, 1000, 0, true),"an active game blocks an opening ad")
	t.check(not Rules.can_open(4, 1299, 1000, false),"opening cooldown before boundary")
	t.check(Rules.can_open(4, 1300, 1000, false),"opening cooldown boundary")
	t.check(not Rules.outside_cooldown(1119,1000,Rules.INTERSTITIAL_COOLDOWN),"interstitial cooldown before boundary")
	t.check(Rules.outside_cooldown(1120,1000,Rules.INTERSTITIAL_COOLDOWN),"interstitial cooldown boundary")
	t.check(not Rules.outside_cooldown(900,1000,Rules.INTERSTITIAL_COOLDOWN),"clock rollback cannot grant a new opportunity")
