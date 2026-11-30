extends Node

signal reward_finished(earned: bool)
signal availability_changed
signal banner_changed

const Frequency = preload("res://services/ad_frequency.gd")
var banner_pixels := 0
var home_eligible := false
var suspended := false
var suppress_next_resume := false
var last_fullscreen_at := 0
var open_cover: CanvasLayer
var usage := ConfigFile.new()
var foreground_started_ms := 0

func _start_usage_session(count_session: bool = true) -> void:
	if foreground_started_ms > 0: return
	foreground_started_ms = Time.get_ticks_msec() + 1
	if not count_session: return
	var day := Time.get_date_string_from_system()
	if not usage.has_section("summary"): usage.set_value("summary","first_use",day)
	usage.set_value("days",day,int(usage.get_value("days",day,0)) + 1)
	var days := usage.get_section_keys("days")
	days.sort()
	while days.size() > 31:
		usage.erase_section_key("days",days[0])
		days.remove_at(0)
	usage.save("user://lumi_usage.cfg")

func _finish_usage_session() -> void:
	if foreground_started_ms == 0: return
	var elapsed := maxi(0, Time.get_ticks_msec() + 1 - foreground_started_ms)
	usage.set_value("summary","foreground_ms",int(usage.get_value("summary","foreground_ms",0)) + elapsed)
	foreground_started_ms = 0
	usage.save("user://lumi_usage.cfg")


var bridge: Object
var pending := ""
var foreground := true
var safe_menu := false
var consent_busy := false
var age_decided := false
var adult := false

func confirm_age(input: String) -> bool:
	if age_decided: return false
	var value := input.strip_edges()
	if not value.is_empty() and (not value.is_valid_int() or value.to_int() < 0 or value.to_int() > 120): return false
	age_decided = true
	adult = not value.is_empty() and value.to_int() >= 18
	if bridge != null: bridge.setAdult(adult)
	return true

func _ready() -> void:
	if not Engine.has_singleton("LumiAds"): return
	bridge = Engine.get_singleton("LumiAds")
	usage.load("user://lumi_usage.cfg")
	_start_usage_session()
	bridge.stateChanged.connect(_state_changed, CONNECT_DEFERRED)
	bridge.adFinished.connect(_ad_finished, CONNECT_DEFERRED)
	bridge.bannerSpace.connect(_banner_space, CONNECT_DEFERRED)
	SaveService.profile.flags.ad_launches = int(SaveService.profile.flags.get("ad_launches",0)) + 1
	SaveService.save_game(SaveService.profile,true)

func set_safe_menu(value: bool) -> void:
	safe_menu = value
	if bridge != null: bridge.setSafeMenu(value)

func games_per_interstitial() -> int:
	return Frequency.GAMES_PER_INTERSTITIAL

func set_screen(id: String, modal: bool) -> void:
	set_safe_menu(not modal and id in ["home","settings","privacy"])
	home_eligible = id == "home" and not modal
	if bridge != null and bridge.has_method("setBannerAllowed"):
		bridge.setBannerAllowed(home_eligible)
		if not home_eligible: _banner_space(0)

func _banner_space(pixels: int) -> void:
	banner_pixels = pixels if home_eligible else 0
	banner_changed.emit()
	if banner_pixels > 0 and bridge != null:
		bridge.confirmBannerSpace.call_deferred(banner_pixels)

func _open_if_eligible() -> void:
	if not adult or not foreground or not home_eligible or bridge == null or locked(): return
	var active := false
	for entry in SaveService.profile.sessions.values():
		if entry is Dictionary and entry.get("state") == "active": active = true
	var now := int(Time.get_unix_time_from_system())
	var flags: Dictionary = SaveService.profile.flags
	if not Frequency.can_open(int(flags.get("ad_launches",0)),now,int(flags.get("last_app_open_ad",0)),active): return
	if not Frequency.outside_cooldown(now,last_fullscreen_at,Frequency.AFTER_REWARD_COOLDOWN): return
	if not bridge.ready("app_open"): return
	flags.last_app_open_ad = now
	if not SaveService.save_game(SaveService.profile,true): return
	pending = "app_open"
	open_cover = CanvasLayer.new()
	open_cover.layer = 90
	add_child(open_cover)
	var background := ColorRect.new()
	background.color = Tokens.BG_0
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	open_cover.add_child(background)
	await get_tree().process_frame
	if not foreground or not home_eligible:
		_ad_finished("app_open",false)
	else:
		bridge.showAd("app_open")

func locked() -> bool:
	return not pending.is_empty() or consent_busy or (bridge != null and bridge.formShowing())

func reward_ready() -> bool:
	return adult and bridge != null and foreground and not locked() and bridge.ready("rewarded")

func privacy_required() -> bool:
	return adult and bridge != null and bridge.privacyRequired()

func open_privacy() -> void:
	if not adult or bridge == null or locked() or not safe_menu: return
	consent_busy = true
	bridge.openPrivacy()

func show_reward() -> bool:
	if not reward_ready(): return false
	pending = "rewarded"
	bridge.showAd(pending)
	return true

func interstitial_ready() -> bool:
	var now := int(Time.get_unix_time_from_system())
	return adult and bridge != null and foreground and safe_menu and not locked() and bridge.ready("interstitial") \
		and Frequency.outside_cooldown(now,int(SaveService.profile.flags.get("last_interstitial_ad",0)),Frequency.INTERSTITIAL_COOLDOWN) \
		and Frequency.outside_cooldown(now,last_fullscreen_at,Frequency.AFTER_REWARD_COOLDOWN)

func show_interstitial() -> void:
	if not interstitial_ready(): return
	SaveService.profile.flags.last_interstitial_ad = int(Time.get_unix_time_from_system())
	if not SaveService.save_game(SaveService.profile,true): return
	pending = "interstitial"
	bridge.showAd(pending)

func _state_changed() -> void:
	consent_busy = false
	availability_changed.emit()

func _ad_finished(kind: String, earned: bool) -> void:
	if pending != kind: return
	pending = ""
	last_fullscreen_at = int(Time.get_unix_time_from_system())
	if is_instance_valid(open_cover):
		open_cover.queue_free()
		open_cover = null
	if kind == "rewarded": reward_finished.emit(earned)
	availability_changed.emit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		foreground = false
		_finish_usage_session()
		suspended = true
		suppress_next_resume = locked()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		foreground = true
		if bridge != null: _start_usage_session(not suppress_next_resume)
		if suspended and not suppress_next_resume: _open_if_eligible.call_deferred()
		suspended = false
		suppress_next_resume = false
