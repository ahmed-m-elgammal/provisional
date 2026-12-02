class_name DB
extends RefCounted
## Loads the JSON data files. All game content lives in res://data.
static var _cache: Dictionary = {}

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
	var t: Dictionary = json("strings")
	return t.get(key, key)
