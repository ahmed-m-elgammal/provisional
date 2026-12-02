class_name Store
extends RefCounted
## Local saves: career progress, settings, and the append-only ledger.
const CAREER := "user://career.json"
const SETTINGS := "user://settings.json"
const LEDGER := "user://ledger.jsonl"

static func _read(path: String, def: Dictionary) -> Dictionary:
	if not FileAccess.file_exists(path):
		return def
	var f := FileAccess.open(path, FileAccess.READ)
	var v: Variant = JSON.parse_string(f.get_as_text())
	return v if v is Dictionary else def

static func _write(path: String, d: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(d))

static func has_career() -> bool:
	return FileAccess.file_exists(CAREER)

static func new_career() -> Dictionary:
	var c := {"career_id": str(Time.get_unix_time_from_system()), "seed": int(Time.get_ticks_usec() % 100000) + 1, "shifts": {}, "wage": 0,
		"balance": 10, "marks": [], "marks_shown": 0, "tutorial": false}
	_write(CAREER, c)
	Ledger.append(LEDGER, {"event": "career_start", "career_id": c["career_id"]})
	return c

static func load_career() -> Dictionary:
	return _read(CAREER, {})

static func save_career(c: Dictionary) -> void:
	_write(CAREER, c)

static func default_settings() -> Dictionary:
	return {"timer": 0, "text": 0, "grain": true, "sfx": true, "lang": "en"}

static func load_settings() -> Dictionary:
	var d := default_settings()
	d.merge(_read(SETTINGS, {}), true)
	return d

static func save_settings(s: Dictionary) -> void:
	_write(SETTINGS, s)

static func erase_career() -> void:
	if FileAccess.file_exists(CAREER):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CAREER))
