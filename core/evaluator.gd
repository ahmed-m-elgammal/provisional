class_name Evaluator
extends RefCounted
## Deterministic rule evaluator. Shared by the generator, the validator and the desk.

static func photo_diff(a: Dictionary, b: Dictionary) -> int:
	var n := 0
	for k in ["face", "hair", "hat", "body", "glasses", "skin"]:
		if a.get(k, -1) != b.get(k, -1):
			n += 1
	return n

static func _fire(id: String, c: Dictionary, today: int, bulletin: Array) -> bool:
	var p: Dictionary = c["docs"]["passport"]
	var pm: Dictionary = c["docs"]["permit"]
	var h: Variant = c["docs"].get("health", null)
	match id:
		"D01": return int(p["expiry"]) < today
		"D02": return p["name"] != pm["name"]
		"D03": return p["number"] != pm["passport_no"]
		"D04": return int(pm["valid_until"]) < today
		"D05": return int(pm["valid_from"]) > today
		"D06": return p["nation"] == "torrek" and h == null
		"D07": return h != null and today - int(h["date"]) > 3
		"D08": return bulletin.has(p["name"])
		"D09": return photo_diff(c["applicant"]["portrait"], p["photo"]) >= 2
		"D10": return pm["purpose"] == "Visit" and int(pm["duration"]) > 30
		"D11": return int(pm["duration"]) > 90
		"D12": return pm["purpose"] == "Work" and (today - int(p["dob"])) / 360 < 18
		"D13": return p["nation"] == "cantons"
		"D14": return not String(p["number"]).begins_with(String(DB.json("world")["nations"][p["nation"]]["prefix"]))
		"D19": return p.has("mrz") and (p["mrz"] as Array) != mrz_lines(p)
		"D20": return pm["purpose"] == "Work" and not _has_labor(p)
		"D15": return _bag_has(c, "weapons")
		"D16":
			var b: Variant = c["docs"].get("bag", null)
			if b == null:
				return false
			var goods: Array = DB.json("items")["goods"]
			for it in b["items"]:
				if goods.has(it) and not (b["declares"] as Array).has(it):
					return true
			return false
		"D17": return _bag_has(c, "papers")
		"D18":
			var b: Variant = c["docs"].get("bag", null)
			var banned: Array = c.get("banned", [])
			if b == null or banned.is_empty():
				return false
			var pools: Dictionary = DB.json("items")
			for it in b["items"]:
				for cat in banned:
					if (pools[cat] as Array).has(it):
						return true
			return false
	return false

## Machine-readable date fragment: two-digit year + day-of-year (0-359), e.g. 41137.
static func yyddd(o: int) -> String:
	return "%02d%03d" % [posmod(o / 360, 100), posmod(o, 360)]

## The two machine-readable lines a correct passport would carry, derived from
## its printed fields. Anything on the paper that disagrees is a forgery.
static func mrz_lines(p: Dictionary) -> Array:
	var n: Dictionary = DB.json("world")["nations"][p["nation"]]
	var prefix := String(n["prefix"])
	var fam := String(p.get("surname", "")).to_upper().replace(" ", "<")
	var giv := String(p.get("given", "")).to_upper().replace(" ", "<")
	var l1 := ("P<" + prefix + "<" + fam + "<<" + giv + "<<<<<<<<<<<<<<<<").substr(0, 30)
	var tail := String(p["number"]).substr(prefix.length())
	var check := 0
	for i in tail.length():
		check = (check + int(tail.substr(i, 1))) % 10
	var l2 := "%s%d<%s<%s<%s<<<" % [p["number"], check, yyddd(int(p["dob"])), yyddd(int(p["expiry"])), String(p.get("sex", "M"))]
	return [l1, l2]

static func _has_labor(p: Dictionary) -> bool:
	for s in p.get("stamps", []):
		if s.get("kind") == "labor":
			return true
	return false

static func _bag_has(c: Dictionary, pool: String) -> bool:
	var b: Variant = c["docs"].get("bag", null)
	if b == null:
		return false
	var items: Array = DB.json("items")[pool]
	for it in b["items"]:
		if items.has(it):
			return true
	return false

## First item in the bag that trips the given rule, for the clue text.
static func _bag_offense(id: String, c: Dictionary) -> String:
	var b: Variant = c["docs"].get("bag", null)
	if b == null:
		return ""
	var pools: Dictionary = DB.json("items")
	for it in b["items"]:
		if id == "D15" and (pools["weapons"] as Array).has(it):
			return String(it)
		if id == "D16" and (pools["goods"] as Array).has(it) and not (b["declares"] as Array).has(it):
			return String(it)
		if id == "D17" and (pools["papers"] as Array).has(it):
			return String(it)
		if id == "D18":
			for cat in c.get("banned", []):
				if (pools[cat] as Array).has(it):
					return String(it)
	return ""

static func clue_text(id: String, c: Dictionary, today: int) -> String:
	var d := DB.directive(id)
	var t: String = DB.t(d["clue"])
	var p: Dictionary = c["docs"]["passport"]
	var pm: Dictionary = c["docs"]["permit"]
	var h: Dictionary = c["docs"].get("health", {})
	t = t.replace("{today}", Cal.fmt(today))
	t = t.replace("{passport.expiry}", Cal.fmt(int(p["expiry"])))
	t = t.replace("{passport.name}", str(p["name"]))
	t = t.replace("{passport.number}", str(p["number"]))
	t = t.replace("{permit.name}", str(pm["name"]))
	t = t.replace("{permit.passport_no}", str(pm["passport_no"]))
	t = t.replace("{permit.valid_until}", Cal.fmt(int(pm["valid_until"])))
	t = t.replace("{permit.valid_from}", Cal.fmt(int(pm["valid_from"])))
	t = t.replace("{permit.duration}", str(pm["duration"]))
	t = t.replace("{passport.dob}", Cal.fmt(int(p["dob"])))
	var nat_disp := String(p["nation"]).to_upper()
	if DB.lang == "ar":
		nat_disp = String(DB.json("world")["nations"][p["nation"]].get("adj_ar", nat_disp))
	t = t.replace("{passport.nation}", nat_disp)
	if not h.is_empty():
		t = t.replace("{health.date}", Cal.fmt(int(h["date"])))
	var b: Dictionary = c["docs"].get("bag", {})
	if not b.is_empty():
		var dec: Array = b["declares"]
		t = t.replace("{bag.item}", DB.item(_bag_offense(id, c)))
		var dec_txt := ""
		if dec.is_empty():
			dec_txt = "لا شيء" if DB.lang == "ar" else "nothing"
		else:
			dec_txt = ", ".join(dec.map(func(x): return DB.item(String(x))))
		t = t.replace("{bag.declares}", dec_txt)
	return t

## Returns {ruling: admit|deny|detain, code: String, violations: [{id, code, clue, fields}]}
static func evaluate(c: Dictionary, active: Array, today: int, bulletin: Array) -> Dictionary:
	var v: Array = []
	for id in active:
		if _fire(id, c, today, bulletin):
			var d := DB.directive(id)
			v.append({"id": id, "code": d["code"], "ruling": d["ruling"], "clue": clue_text(id, c, today), "fields": d["fields"]})
	var ruling := "admit"
	var code := ""
	for x in v:
		if x["ruling"] == "detain":
			ruling = "detain"; code = x["code"]; break
	if ruling == "admit" and not v.is_empty():
		ruling = "deny"; code = v[0]["code"]
	return {"ruling": ruling, "code": code, "violations": v}
