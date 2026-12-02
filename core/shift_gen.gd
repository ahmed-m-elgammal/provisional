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
	var tip: Dictionary = tips[rng.randi() % tips.size()]
	if not bulletin.is_empty():
		var bt: Dictionary = cfg["bulletin_tip"]
		tip = {"en": String(tip["en"]) + String(bt["en"]), "ar": String(tip["ar"]) + String(bt["ar"])}
	var m := posmod(today, 360) / 30 + 1
	var d := posmod(today, 30) + 1
	# the rulebook grows through the year: a rule is active from its from_shift on
	var active: Array = []
	for dr in DB.json("directives"):
		if int(dr["from_shift"]) <= id:
			active.append(dr["id"])
	var tools: Array = cfg["tools"].duplicate()
	for r in ["D15", "D16", "D17", "D18"]:
		if active.has(r) and not tools.has("search"):
			tools.append("search")
	# today's banned articles: ordinary things that are contraband until further notice
	var banned: Array = []
	if active.has("D18"):
		var bannable: Array = cfg["bannable"].duplicate()
		var nb := 1 + (1 if rng.randf() < 0.4 else 0)
		for i in nb:
			var j := rng.randi() % bannable.size()
			banned.append(bannable[j])
			bannable.remove_at(j)
	var out := {
		"id": id,
		"title": titles[(g - 1) % titles.size()],
		"subtitle": subtitles[rng.randi() % subtitles.size()],
		"today": {"d": d, "m": m},
		"count": count,
		"rate": rate,
		"active": active,
		"tools": tools,
		"tip": tip,
		"forced": cfg.get("cast_beats", {}).get(str(id), []),
		"bulletin": bulletin,
		"banned": banned,
	}
	var twist := _twist(rng, cfg, count, world, nations)
	if not twist.is_empty():
		out["twist"] = twist
	return out

## Most generated shifts get one mid-shift twist. All rule-changing twists are
## safe by construction: Session regenerates the rest of the queue when one fires.
static func _twist(rng: RandomNumberGenerator, cfg: Dictionary, count: int, world: Dictionary, nations: Array) -> Dictionary:
	if rng.randf() >= float(cfg["twist_rate"]):
		return {}
	var at := 3 + rng.randi() % maxi(1, count - 6)
	var texts: Dictionary = cfg["twist_texts"]
	match rng.randi() % 5:
		0:  # late bulletin: more names to catch
			var extra: Array = []
			for i in 1 + rng.randi() % 2:
				var n: Dictionary = world["nations"][nations[rng.randi() % nations.size()]]
				extra.append("%s %s" % [n["given"][rng.randi() % n["given"].size()], n["family"][rng.randi() % n["family"].size()]])
			return {"type": "bulletin", "at": at, "names": extra, "text": texts["bulletin"]}
		1:  # surge: the queue grows mid-shift
			return {"type": "surge", "at": at, "add": 2 + rng.randi() % 3, "text": texts["surge"]}
		2:  # inspection: no more free warnings
			return {"type": "inspection", "at": at, "text": texts["inspection"]}
		3:  # rush: the queue's patience runs shorter
			return {"type": "rush", "at": at, "text": texts["rush"]}
		_:  # blackout: the magnifier lamp dies
			return {"type": "blackout", "at": at, "text": texts["blackout"]}
