extends RefCounted

func run(t) -> void:
	var panel := SafeAreaContainer.new()
	panel.reserve_banner = true
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.add_child(panel)
	await t.get_tree().process_frame
	var previous := AdsService.banner_pixels
	var home_margin := panel.get_theme_constant("margin_bottom")
	AdsService.banner_pixels = maxi(1, DisplayServer.window_get_size().y / 4)
	AdsService.banner_changed.emit()
	t.check(panel.get_theme_constant("margin_bottom") > home_margin,"banner has a separate reserved band")
	var normal := SafeAreaContainer.new()
	t.add_child(normal)
	t.check_eq(normal.get_theme_constant("margin_bottom"),home_margin,"the banner does not reserve space on other screens")
	AdsService.banner_pixels = 0
	AdsService.banner_changed.emit()
	t.check_eq(panel.get_theme_constant("margin_bottom"),home_margin,"the reserved band is recovered when the banner is hidden")
	AdsService.banner_pixels = previous
	panel.queue_free()
	normal.queue_free()
	await t.get_tree().process_frame
