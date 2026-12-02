class_name ShiftGen
extends RefCounted
## Procedural shifts after the authored ones. Deterministic by shift id: the same
## id always generates the same shift, so saves, replays and tests stay stable.
## Authored shifts (the story beats, Lena) always win; this fills out the year.

static func _cfg() -> Dictionary:
	return DB.json("shifts_gen")

static func authored() -> int:
	return (DB.json("shifts") as Array).size()

static func generated() -> int:
	return int(_cfg()["generated"])

static func total() -> int:
	return authored() + generated()

static func has(id: int) -> bool:
	return id >= 1 and id <= total()

## First shift the career has not finished. 0 when the year is complete.
static func next_unfinished(career: Dictionary) -> int:
	var shifts: Dictionary = career.get("shifts", {})
	for id in range(1, total() + 1):
		if not bool(shifts.get(str(id), {}).get("done", false)):
			return id
	return 0

## Builds shift `id`. Only valid for ids past the authored ones; returns {} otherwise.
static func shift(id: int) -> Dictionary:
	if id <= authored() or not has(id):
		return {}
	var cfg := _cfg()
	var rng := RandomNumberGenerator.new()
	rng.seed = int(cfg["seed"]) * 100003 + id * 7919
	var g := id - authored()  # 1..generated
	var base: Dictionary = cfg["base"]
	var today := Cal.make(int(base["d"]), int(base["m"])) + (g - 1) * int(cfg["day_step"])
	var count: int = mini(int(cfg["count_first"]) + ((g - 1) / int(cfg["count_step_shifts"])) * int(cfg["count_step"]), int(cfg["count_max"]))
	var rate: float = minf(float(cfg["rate_first"]) + float(g - 1) / float(cfg["rate_rise_shifts"]) * (float(cfg["rate_max"]) - float(cfg["rate_first"])), float(cfg["rate_max"]))
	var world: Dictionary = DB.json("world")
	var nations := ["halvane", "torrek", "cantons"]
	var bulletin: Array = []
	for i in rng.randi() % (int(cfg["bulletin_max"]) + 1):
		var n: Dictionary = world["nations"][nations[rng.randi() % nations.size()]]
		bulletin.append("%s %s" % [n["given"][rng.randi() % n["given"].size()], n["family"][rng.randi() % n["family"].size()]])
	var titles: Array = cfg["titles"]
	var subtitles: Array = cfg["subtitles"]
	var tips: Array = cfg["tips"]
	var tip: String = tips[rng.randi() % tips.size()]
	if not bulletin.is_empty():
		tip += String(cfg["bulletin_tip"])
	var m := posmod(today, 360) / 30 + 1
	var d := posmod(today, 30) + 1
	return {
		"id": id,
		"title": titles[(g - 1) % titles.size()],
		"subtitle": subtitles[rng.randi() % subtitles.size()],
		"today": {"d": d, "m": m},
		"count": count,
		"rate": rate,
		"active": cfg["active"],
		"tools": cfg["tools"],
		"tip": tip,
		"forced": [],
		"bulletin": bulletin,
	}
