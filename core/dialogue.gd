class_name Dialogue
extends RefCounted
## Applicant speech, generated from the truth record and the applicant's mood. Deterministic per case.
## Answers never carry information the documents do not already hold: questions add tells, not new rules.

static func _pick(pool: Array, key: String) -> String:
	return pool[absi(hash(key)) % pool.size()]

static func questions() -> Array:
	return DB.json("dialogue")["questions"]

## Mood shown while answering: nervous applicants get more nervous, calm ones stay calm.
static func answer_mood(c: Dictionary, qid: String) -> String:
	var m: String = c["mood"]
	if qid == "declare" and m == "worried":
		return "scared" if c["intended"] != "" else "worried"
	if qid == "why" and m == "neutral":
		return "neutral"
	return m

static func answer(c: Dictionary, qid: String) -> Dictionary:
	var d: Dictionary = DB.json("dialogue")
	var m := answer_mood(c, qid)
	var key := "%s|%s|%s" % [str(c.get("seed", 0)), c["id"] if c.has("id") else "", qid]
	var text := ""
	match qid:
		"why":
			text = _pick(d["why"][m], key)
		"stay":
			var days: int = int(c["docs"]["permit"]["duration"])
			text = String(_pick(d["stay"][m], key)).replace("{d}", str(days))
		"declare":
			if c["char"] == "lena":
				text = "Only my insulin. It is in the bag."
			elif c["docs"].has("bag") and not (c["docs"]["bag"]["declares"] as Array).is_empty():
				text = String(_pick(d["declare_goods"][m], key)).replace("{g}", ", ".join(c["docs"]["bag"]["declares"]))
			elif c["docs"].has("bag"):
				# an empty tag: honest mouths say "nothing", hiding mouths go vague
				var hiding := false
				var pools: Dictionary = DB.json("items")
				for it in c["docs"]["bag"]["items"]:
					if (pools["goods"] as Array).has(it) or (pools["weapons"] as Array).has(it) or (pools["papers"] as Array).has(it):
						hiding = true
				text = _pick(d["declare_vague" if hiding else "declare"][m], key)
			else:
				text = _pick(d["declare"][m], key)
		"sponsor":
			text = _pick(d["sponsor"][m], key)
	return {"text": text, "mood": m}

## The applicant's reaction to the ruling. Characters can have their own lines.
static func reaction(c: Dictionary, ruling: String) -> Dictionary:
	var d: Dictionary = DB.json("dialogue")
	var m: String = c["mood"]
	if c["char"] != "":
		var own: Dictionary = DB.json("world")["characters"][c["char"]].get("react", {})
		if own.has(ruling) and ruling != "walked":
			var mm := "happy" if ruling == "admit" else "sad"
			return {"text": own[ruling], "mood": mm}
	var shown := m
	if ruling == "deny" and m == "neutral":
		shown = "sad"
	if ruling == "detain" and (m == "neutral" or m == "happy"):
		shown = "scared"
	if ruling == "admit" and m != "happy":
		shown = "happy" if m == "neutral" else m
	var key := "%s|%s|react|%s" % [str(c.get("seed", 0)), c["id"] if c.has("id") else "", ruling]
	var line: String = _pick(d["react"][ruling], key)
	return {"text": line, "mood": shown}
