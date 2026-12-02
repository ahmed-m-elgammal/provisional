class_name Dialogue
extends RefCounted
## Applicant speech, generated from the truth record and the applicant's mood. Deterministic per case.
## Answers never carry information the documents do not already hold: questions add tells, not new rules.

static func _pick(pool: Array, key: String) -> Variant:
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
	# a voiced traveller overrides the mood pools with their own way of speaking
	var voice := String(c.get("voice", "plain"))
	var vp: Dictionary = d.get("voices", {}).get(voice, {})
	var text := ""
	match qid:
		"why":
			var pool: Array = vp["why"] if vp.has("why") else d["why"][m]
			text = DB.t(_pick(pool, key))
		"stay":
			var days: int = int(c["docs"]["permit"]["duration"])
			var pool: Array = vp["stay"] if vp.has("stay") else d["stay"][m]
			text = DB.t(_pick(pool, key)).replace("{d}", str(days))
		"declare":
			if c["char"] == "lena":
				text = DB.t({"en": "Only my insulin. It is in the bag.", "ar": "الأنسولين فقط. إنه في الحقيبة."})
			elif c["docs"].has("bag") and not (c["docs"]["bag"]["declares"] as Array).is_empty():
				var pool: Array = vp["declare_goods"] if vp.has("declare_goods") else d["declare_goods"][m]
				var goods: Array = (c["docs"]["bag"]["declares"] as Array).map(func(x): return DB.item(String(x)))
				text = DB.t(_pick(pool, key)).replace("{g}", ", ".join(goods))
			elif c["docs"].has("bag"):
				# an empty tag: honest mouths say "nothing", hiding mouths go vague
				var hiding := false
				var pools: Dictionary = DB.json("items")
				for it in c["docs"]["bag"]["items"]:
					if (pools["goods"] as Array).has(it) or (pools["weapons"] as Array).has(it) or (pools["papers"] as Array).has(it):
						hiding = true
				var sec := "declare_vague" if hiding else "declare"
				var pool: Array = vp[sec] if vp.has(sec) else d[sec][m]
				text = DB.t(_pick(pool, key))
			else:
				var pool: Array = vp["declare"] if vp.has("declare") else d["declare"][m]
				text = DB.t(_pick(pool, key))
		"sponsor":
			var pool: Array = vp["sponsor"] if vp.has("sponsor") else d["sponsor"][m]
			text = DB.t(_pick(pool, key))
	return {"text": text, "mood": m}

## The applicant's reaction to the ruling. Characters can have their own lines.
static func reaction(c: Dictionary, ruling: String) -> Dictionary:
	var d: Dictionary = DB.json("dialogue")
	var m: String = c["mood"]
	if c["char"] != "":
		var own: Dictionary = DB.json("world")["characters"][c["char"]].get("react", {})
		if own.has(ruling) and ruling != "walked":
			var mm := "happy" if ruling == "admit" else "sad"
			return {"text": DB.t(own[ruling]), "mood": mm}
	var shown := m
	if ruling == "deny" and m == "neutral":
		shown = "sad"
	if ruling == "detain" and (m == "neutral" or m == "happy"):
		shown = "scared"
	if ruling == "admit" and m != "happy":
		shown = "happy" if m == "neutral" else m
	var key := "%s|%s|react|%s" % [str(c.get("seed", 0)), c["id"] if c.has("id") else "", ruling]
	var voice := String(c.get("voice", "plain"))
	var vp: Dictionary = d.get("voices", {}).get(voice, {})
	var vpool: Array = ((vp["react"] as Dictionary)[ruling]) if vp.has("react") else d["react"][ruling]
	return {"text": DB.t(_pick(vpool, key)), "mood": shown}
