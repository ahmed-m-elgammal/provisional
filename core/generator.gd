class_name Gen
extends RefCounted
## Applicant generator: ground-truth record first, then documents, then one injected flaw.

static func _pick(rng: RandomNumberGenerator, a: Array) -> Variant:
	return a[rng.randi() % a.size()]

static func random_portrait(rng: RandomNumberGenerator, age: int = 40) -> Dictionary:
	var p := Look.decode(rng.randi() % Look.TOTAL)  # O(1): one integer picks face, hair, glasses and body
	p["skin"] = rng.randi() % 4
	p["hair_col"] = 3 if age >= 60 else rng.randi() % 3
	p["hat"] = rng.randi() % 5 - 1
	p["eyes"] = rng.randi() % 3
	p["brows"] = rng.randi() % 3
	p["age"] = 0 if age < 35 else (1 if age < 58 else 2)
	p["mood"] = "neutral"
	return p

static func _mood(rng: RandomNumberGenerator, violation: String) -> String:
	var nervous := rng.randf() < (0.65 if violation != "" else 0.25)
	if nervous:
		return "worried" if rng.randf() < 0.6 else "scared"
	var r := rng.randf()
	return "neutral" if r < 0.7 else ("happy" if r < 0.85 else "sad")

static func _number(rng: RandomNumberGenerator, prefix: String) -> String:
	return "%s%06d" % [prefix, rng.randi() % 1000000]

static func _name(rng: RandomNumberGenerator, nation: String, avoid: Array) -> String:
	var n: Dictionary = DB.json("world")["nations"][nation]
	for i in 40:
		var s: String = "%s %s" % [_pick(rng, n["given"]), _pick(rng, n["family"])]
		if not avoid.has(s):
			return s
	return "%s %s" % [n["given"][0], n["family"][0]]

static func _alter_name(rng: RandomNumberGenerator, nm: String, nation: String) -> String:
	var parts := nm.split(" ")
	var n: Dictionary = DB.json("world")["nations"][nation]
	for i in 20:
		var g: String = _pick(rng, n["given"]) if rng.randf() < 0.5 else parts[0]
		var f: String = parts[1] if g != parts[0] else _pick(rng, n["family"])
		var s: String = "%s %s" % [g, f]
		if s != nm:
			return s
	return nm + "e"

## Corrupts exactly one element of the machine lines so they stop matching the page.
static func _scramble_mrz(rng: RandomNumberGenerator, lines: Array) -> Array:
	var out: Array = lines.duplicate()
	match rng.randi() % 3:
		0:
			# a birth-date digit drifts
			var l2a := String(out[1])
			var alt := int(l2a.substr(13, 1))
			out[1] = l2a.substr(0, 13) + str((alt + 1 + rng.randi() % 9) % 10) + l2a.substr(14)
		1:
			# a letter in the name is swapped
			var l1a := String(out[0])
			var i := 5 + rng.randi() % mini(6, l1a.length() - 6)
			while String(l1a.substr(i, 1)) == "<" and i < l1a.length() - 1:
				i += 1
			var code: int = ((l1a.unicode_at(i) - 65 + 1 + rng.randi() % 25) % 26 + 26) % 26
			out[0] = l1a.substr(0, i) + String.chr(65 + code) + l1a.substr(i + 1)
		2:
			# the check digit is wrong
			var l2b := String(out[1])
			var cd := int(l2b.substr(8, 1))
			out[1] = l2b.substr(0, 8) + str((cd + 1 + rng.randi() % 9) % 10) + l2b.substr(9)
	return out

## One attempt at building a case. `violation` is "" for an honest applicant.
static func build(rng: RandomNumberGenerator, shift: Dictionary, violation: String, char_id: String) -> Dictionary:
	var today := Cal.make(int(shift["today"]["d"]), int(shift["today"]["m"]))
	var world: Dictionary = DB.json("world")
	var bulletin: Array = shift.get("bulletin", [])
	var active: Array = shift["active"]
	var nation: String = _pick(rng, ["halvane", "torrek", "cantons", "venn", "ostra"])
	if violation == "D06" or violation == "D07":
		nation = "torrek"
	if violation == "D13":
		nation = "cantons"
	elif active.has("D13") and nation == "cantons":
		nation = "halvane"  # never let an honest applicant trip the detention rule
	var age := 20 + rng.randi() % 50
	var portrait := random_portrait(rng, age)
	var nm := ""
	var purpose: String = _pick(rng, ["Visit", "Visit", "Trade", "Family", "Work", "Transit"])
	var line: Variant = ""
	var ch: Dictionary = {}
	if char_id != "":
		ch = world["characters"][char_id]
		nation = ch["nation"]; nm = ch["name"]; purpose = ch["purpose"]; age = int(ch["age"]); portrait = ch["portrait"].duplicate()
		portrait["age"] = 0 if age < 35 else (1 if age < 58 else 2)
		line = ch["lines"].get(str(int(shift["id"])), "")
	else:
		nm = _name(rng, nation, bulletin)
	if violation == "D08":
		nm = _pick(rng, bulletin)
		# the bulletin names read as people from any nation; keep nation as rolled
	var dob := today - (age * 360 + rng.randi() % 360)
	var duration := 5 + rng.randi() % 26 if purpose == "Visit" else 10 + rng.randi() % 81
	if purpose == "Transit":
		duration = 1 + rng.randi() % 3
	if violation == "D10":
		purpose = "Visit"; duration = 31 + rng.randi() % 30
	var vfrom := today - rng.randi() % mini(10, duration)
	var vuntil := vfrom + duration
	var expiry := today + 200 + rng.randi() % 1300
	var pnum := _number(rng, world["nations"][nation]["prefix"])
	var parts := nm.split(" ")
	var given := String(parts[0])
	var surname := String(parts[1]) if parts.size() > 1 else given
	var sex := "M" if rng.randf() < 0.5 else "F"
	var pob := String(_pick(rng, world["nations"][nation]["cities"]))
	var authority := String(world["nations"][nation]["authority"])
	var permit_name := nm
	var permit_pno := pnum
	var photo := portrait.duplicate()
	var health: Variant = null
	if active.has("D06") and nation == "torrek":
		health = {"name": nm, "date": today - rng.randi() % 4}
	match violation:
		"D01": expiry = today - (1 + rng.randi() % 400)
		"D02": permit_name = _alter_name(rng, nm, nation)
		"D03":
			permit_pno = pnum.substr(0, 2) + ("%06d" % ((int(pnum.substr(2)) + 1 + rng.randi() % 8) % 1000000))
		"D04":
			vuntil = today - (1 + rng.randi() % 5); vfrom = vuntil - duration
		"D05":
			vfrom = today + 1 + rng.randi() % 6; vuntil = vfrom + duration
		"D06": health = null
		"D11":
			purpose = "Work"; duration = 91 + rng.randi() % 40; vuntil = vfrom + duration
		"D12":
			purpose = "Work"; age = 15 + rng.randi() % 3; dob = today - (age * 360 + rng.randi() % 360); portrait["age"] = 0; photo["age"] = 0
		"D14":
			var prefixes: Array = []
			for nk in world["nations"]:
				prefixes.append(String(world["nations"][nk]["prefix"]))
			prefixes.erase(String(world["nations"][nation]["prefix"]))
			pnum = _pick(rng, prefixes) + pnum.substr(2)
			permit_pno = pnum  # keep the permit in step so only the prefix rule fires
		"D19":
			pass  # applied below, once the machine lines are computed
		"D20":
			purpose = "Work"; duration = 10 + rng.randi() % 70; vuntil = vfrom + duration
		"D07": health = {"name": nm, "date": today - (4 + rng.randi() % 6)}
		"D09":
			var mods := {"face": 10, "hair": 10, "hat": 5, "body": 10, "glasses": 10, "skin": 4}
			var keys: Array = mods.keys()
			var changed := 0
			var start := rng.randi() % keys.size()
			for i in keys.size():
				var k: String = keys[(start + i) % keys.size()]
				if changed >= 2 and rng.randf() < 0.6:
					continue
				var off := 1 if k != "hat" else 0
				var m: int = mods[k]
				photo[k] = (((int(photo[k]) + off + 1 + rng.randi() % 2) % m) + m) % m - off
				changed += 1
	# voice: most travellers are plain; some are gruff, funny or chronically online
	var voice := "plain"
	if char_id == "":
		var vr := rng.randf()
		if vr < 0.15:
			voice = "gruff"
		elif vr < 0.30:
			voice = "comic"
		elif vr < 0.45:
			voice = "meme"
	if typeof(line) == TYPE_STRING and String(line) == "":
		var pv: Dictionary = world.get("purposes_voiced", {})
		if voice != "plain" and pv.has(voice) and (pv[voice] as Dictionary).has(purpose):
			line = _pick(rng, pv[voice][purpose])
		else:
			line = _pick(rng, world["purposes"][purpose])
	# visa page: old entry stamps from elsewhere, plus a labor visa when work is honest
	var issued: int = mini(expiry - 720, today) - rng.randi() % 720
	var stamps: Array = []
	var others: Array = []
	for nk in world["nations"]:
		if nk != nation:
			others.append(String(nk))
	for i in rng.randi() % 3:
		stamps.append({"kind": "entry", "nation": _pick(rng, others), "day": today - 40 - rng.randi() % 600})
	if purpose == "Work" and violation != "D20":
		stamps.append({"kind": "labor", "day": vfrom - rng.randi() % 25})
	var pdoc := {
		"name": nm, "surname": surname, "given": given, "dob": dob, "pob": pob, "sex": sex,
		"number": pnum, "issued": issued, "expiry": expiry, "authority": authority,
		"nation": nation, "photo": photo, "stamps": stamps,
	}
	pdoc["mrz"] = Evaluator.mrz_lines(pdoc)
	if violation == "D19":
		pdoc["mrz"] = _scramble_mrz(rng, pdoc["mrz"])
	var docs := {
		"passport": pdoc,
		"permit": {"name": permit_name, "passport_no": permit_pno, "purpose": purpose, "valid_from": vfrom, "valid_until": vuntil, "duration": duration},
	}
	if health != null:
		docs["health"] = {"name": nm, "date": int(health["date"])}
	# luggage appears once the bag rules do; humane items carry no rule weight
	var bag_rules := false
	for r in ["D15", "D16", "D17", "D18"]:
		if active.has(r):
			bag_rules = true
	if bag_rules:
		var pools: Dictionary = DB.json("items")
		var banned: Array = shift.get("banned", [])
		# the harmless pool: keepsakes plus whatever ordinary things today has not banned
		var humane: Array = (pools["keepsakes"] as Array).duplicate()
		for cat in ["toys", "books", "radios", "food", "medicine", "photos"]:
			if not banned.has(cat) or violation == "D18":
				humane.append_array(pools[cat])
		var bag_items: Array = []
		var declares: Array = []
		var first: String = _pick(rng, humane)
		bag_items.append(first)
		if rng.randf() < 0.5:
			var second := first
			while second == first:
				second = _pick(rng, humane)
			bag_items.append(second)
		if violation != "D16" and rng.randf() < 0.25:
			# honest trader: goods on the tag, rule satisfied
			var g: String = _pick(rng, pools["goods"])
			bag_items.append(g)
			declares.append(g)
		match violation:
			"D15": bag_items.append(_pick(rng, pools["weapons"]))
			"D16":
				# a liar's tag: some goods listed, at least one left off
				var hidden: String = _pick(rng, pools["goods"])
				bag_items.append(hidden)
				if rng.randf() < 0.5:
					var shown := hidden
					while shown == hidden:
						shown = _pick(rng, pools["goods"])
					bag_items.append(shown)
					declares.append(shown)
			"D17": bag_items.append(_pick(rng, pools["papers"]))
			"D18":
				var cat: String = _pick(rng, banned)
				var article: String = _pick(rng, pools[cat])
				bag_items.append(article)
				if rng.randf() < 0.5:
					declares.append(article)  # they do not know today's notice
		# the careful over-declarer: legal items on the tag too
		if violation == "" and not declares.is_empty() and rng.randf() < 0.3:
			declares.append(bag_items[rng.randi() % bag_items.size()])
		docs["bag"] = {"items": bag_items, "declares": declares}
	var mood := "sad" if char_id == "lena" else _mood(rng, violation)
	portrait["mood"] = mood
	return {"char": char_id, "mood": mood, "voice": voice, "applicant": {"portrait": portrait, "says": line}, "docs": docs, "intended": violation, "banned": shift.get("banned", [])}

## Builds a valid case: regenerates until the validator accepts it. Deterministic by seed.
static func make_case(seed_value: int, shift: Dictionary, index: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var forced := {}
	for f in shift.get("forced", []):
		if int(f["index"]) == index:
			forced = f
	var violation := ""
	if forced.has("violation"):
		violation = forced["violation"]
	elif rng.randf() < float(shift["rate"]):
		var pool: Array = (shift["active"] as Array).duplicate()
		if (shift.get("bulletin", []) as Array).is_empty():
			pool = pool.filter(func(r: String) -> bool: return r != "D08")  # no bulletin, no bulletin-name violation
		# once the search tool exists the queue carries more luggage crime (bot
		# playtests showed skipping the search was nearly free otherwise)
		for r in ["D15", "D16", "D17", "D18"]:
			if (shift["active"] as Array).has(r):
				pool.append(r)
		violation = _pick(rng, pool)
	var char_id: String = forced.get("char", "")
	var c: Dictionary = {}
	var attempts := 0
	while attempts < 30:
		attempts += 1
		c = build(rng, shift, violation, char_id)
		if Validator.check(c, shift).is_empty():
			break
	c["attempts"] = attempts
	c["index"] = index
	c["seed"] = seed_value
	c["id"] = "A-%d-%02d" % [int(shift["id"]), index + 1]
	return c

static func make_queue(base_seed: int, shift: Dictionary) -> Array:
	var q: Array = []
	for i in int(shift["count"]):
		q.append(make_case(base_seed * 1000 + int(shift["id"]) * 100 + i, shift, i))
	return q
