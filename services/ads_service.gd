extends Node

signal reward_finished(earned: bool)
signal availability_changed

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
	bridge.stateChanged.connect(_state_changed, CONNECT_DEFERRED)
	bridge.adFinished.connect(_ad_finished, CONNECT_DEFERRED)

func set_safe_menu(value: bool) -> void:
	safe_menu = value
	if bridge != null: bridge.setSafeMenu(value)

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
	return adult and bridge != null and foreground and safe_menu and not locked() and bridge.ready("interstitial")

func show_interstitial() -> void:
	if not interstitial_ready(): return
	pending = "interstitial"
	bridge.showAd(pending)

func _state_changed() -> void:
	consent_busy = false
	availability_changed.emit()

func _ad_finished(kind: String, earned: bool) -> void:
	if pending != kind: return
	pending = ""
	if kind == "rewarded": reward_finished.emit(earned)
	availability_changed.emit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED: foreground = false
	elif what == NOTIFICATION_APPLICATION_RESUMED: foreground = true
