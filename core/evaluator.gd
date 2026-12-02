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
	return false

static func clue_text(id: String, c: Dictionary, today: int) -> String:
	var d := DB.directive(id)
	var t: String = d["clue"]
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
	t = t.replace("{passport.nation}", str(p["nation"]).to_upper())
	if not h.is_empty():
		t = t.replace("{health.date}", Cal.fmt(int(h["date"])))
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
