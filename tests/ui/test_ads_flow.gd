extends RefCounted

const MenuTools = preload("res://tests/ui/menu_test_tools.gd")

class LocalBridge extends RefCounted:
	var calls: Array[String] = []
	var adult_calls: Array[bool] = []
	var ad_available := true

	func ready(_kind: String) -> bool:
		return ad_available

	func formShowing() -> bool:
		return false

	func setAdult(value: bool) -> void:
		adult_calls.append(value)

	func setSafeMenu(_value: bool) -> void:
		pass

	func showAd(kind: String) -> void:
		calls.append(kind)

func finish_classic(t, app) -> void:
	app.start_game("classic",true)
	app.router.settle_transition()
	app.session.finish("over")
	app.session_changed()
	t.check_eq(app.router.modals.size(),1,"normal game over preserved")

func run(t) -> void:
	var local := LocalBridge.new()
	AdsService.bridge = local
	AdsService.age_decided = false
	AdsService.adult = false
	t.check(not AdsService.reward_ready(),"unknown age cannot request reward")
	t.check(not AdsService.confirm_age("121"),"invalid age is rejected")
	t.check(AdsService.confirm_age("12"),"child age accepted without requesting ads")
	t.check_eq(local.adult_calls,[false],"child cannot start native ads")
	t.check(not AdsService.confirm_age("30"),"cannot immediately retry the age screen")

	AdsService.age_decided = false
	t.check(AdsService.confirm_age(""),"age can be skipped")
	t.check(not AdsService.reward_ready(),"skip stays ad-free")

	AdsService.age_decided = false
	t.check(AdsService.confirm_age("70"),"adult can use rewarded ads when available")
	var app=MenuTools.fixture(t)
	for index in 4:
		finish_classic(t,app)
		app.session_changed()
		if index == 2:
			local.ad_available = false
		app.leave_game_over()
		app.router.settle_transition()
		if index < 3:
			t.check_eq(local.calls.size(),0,"no early or offline interstitial")
		local.ad_available = true
	t.check_eq(local.calls,["interstitial"],"one interstitial at a later eligible return")
	t.check_eq(SaveService.profile.flags.finished_since_ad,0,"ad budget consumed")
	AdsService._ad_finished("interstitial",false)

	finish_classic(t,app)
	app.session.score = 50
	app.request_second_chance()
	AdsService._ad_finished("rewarded",false)
	t.check_eq(app.session.state,"finished","a dismissal alone has no reward")
	app.request_second_chance()
	AdsService._ad_finished("rewarded",true)
	t.check_eq(app.session.state,"active","earned reward brings back the board")
	t.check_eq(app.session.score,50,"reward preserves existing score")
	t.check_eq(app.router.modals.size(),0,"game-over overlay closes")
	app.router.settle_transition()
	var records: int = SaveService.profile.records.best_classic
	var finishes: int = SaveService.profile.stats.games_finished
	app.session.score += 50
	app.session.finish("over")
	app.session_changed()
	t.check_eq(SaveService.profile.records.best_classic,records,"assisted points excluded from records")
	t.check_eq(SaveService.profile.stats.games_finished,finishes,"assisted finish is not counted twice")
	t.check(not app.session.can_take_second_chance(),"second reward cannot be offered")
	app.queue_free()
	await t.get_tree().process_frame
	AdsService.bridge = null
	AdsService.age_decided = false
	AdsService.adult = false
