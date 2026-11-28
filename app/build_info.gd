class_name BuildInfo
extends RefCounted

const VERSION_CODE := 3
const PRODUCTION_VERSION := "1.0.0"
const PRODUCTION_VERSION_CODE := 1

static func display_version() -> Dictionary:
	if OS.has_feature("production"):
		return {"v": PRODUCTION_VERSION, "c": PRODUCTION_VERSION_CODE}
	return {"v": ProjectSettings.get_setting("application/config/version"), "c": VERSION_CODE}
