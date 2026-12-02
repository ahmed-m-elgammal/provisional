class_name DB
extends RefCounted
## Loads the JSON data files. All game content lives in res://data.
static var _cache: Dictionary = {}
static var lang := "en"

## Localized string for a value that is either a plain string or {"en": "...", "ar": "..."}.
static func t(v: Variant) -> String:
	if v is Dictionary:
		return String(v.get(lang, v.get("en", "")))
	return String(v)

## Display name of a bag item (taxonomy ids stay English; this is what the officer reads).
static func item(name: String) -> String:
	if lang == "ar":
		return String(json("items_ar")["items"].get(name, name))
	return name

## Display name of a bannable category.
static func cat(name: String) -> String:
	if lang == "ar":
		return String(json("items_ar")["cats"].get(name, name))
	return name

static func json(name: String) -> Variant:
	if _cache.has(name):
		return _cache[name]
	var f := FileAccess.open("res://data/%s.json" % name, FileAccess.READ)
	assert(f != null, "missing data file " + name)
	var v: Variant = JSON.parse_string(f.get_as_text())
	_cache[name] = v
	return v

static func directive(id: String) -> Dictionary:
	for d in json("directives"):
		if d["id"] == id:
			return d
	return {}

static func shift(id: int) -> Dictionary:
	for s in json("shifts"):
		if int(s["id"]) == id:
			return s
	return ShiftGen.shift(id)  # past the authored shifts, the generator fills the year

static func s(key: String) -> String:
	var tab: Dictionary = json("strings")
	return t(tab.get(key, key))
