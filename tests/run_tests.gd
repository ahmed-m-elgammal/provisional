extends SceneTree
## Headless tests: godot --headless --path . -s tests/run_tests.gd
var fails := 0
var checks := 0

func ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL: ", msg)

func _init() -> void:
	test_fairness()
	test_determinism()
	test_character()
	test_look()
	test_dialogue()
	test_home()
	test_shiftgen()
	test_data_expansion()
	test_bags()
	test_passport_book()
	test_twists()
	test_sfx_data()
	test_tutorial()
	test_i18n()
	test_voices()
	test_session_bots()
	test_ledger_append_only()
	test_save_roundtrip()
	print("checks: %d, failures: %d" % [checks, fails])
	quit(1 if fails > 0 else 0)

func test_home() -> void:
	# every shift has expenses; applying them deducts the balance and flags debt
	var shifts: Array = DB.json("shifts")
	for sh in shifts:
		var ex := Home.expenses(int(sh["id"]))
		ok(not ex.is_empty(), "home expenses for shift %d" % int(sh["id"]))
		for it in ex:
			ok(DB.t(it["label"]) != "" and int(it["cost"]) > 0, "expense shape")
	var c := {"balance": 12}
	var r := Home.apply(c, 1, 15)
	var want := 12 + 15 - 15 - 12
	ok(int(r["after"]) == want and int(c["balance"]) == want, "home math")
	ok(bool(r["debt"]) == (want < 0), "debt flag")

func test_shiftgen() -> void:
	# generated shifts: deterministic, bounded, and structurally valid
	var cfg: Dictionary = DB.json("shifts_gen")
	var total := ShiftGen.total()
	ok(total == DB.json("shifts").size() + int(cfg["generated"]), "total shifts = authored + generated")
	var prev_day := Cal.make(16, 3)  # last authored shift's date
	var rules: Array = DB.json("directives")
	var prev_active := 0
	var beats := {"4": "ferenc", "7": "ferenc", "8": "mirela", "10": "ferenc"}
	for id in range(ShiftGen.authored() + 1, total + 1):
		var a := ShiftGen.shift(id)
		var b := ShiftGen.shift(id)
		ok(JSON.stringify(a) == JSON.stringify(b), "shift %d deterministic" % id)
		ok(int(a["id"]) == id, "shift %d id" % id)
		ok(int(a["count"]) >= 8 and int(a["count"]) <= int(cfg["count_max"]), "shift %d count bounds" % id)
		var rate := float(a["rate"])
		ok(rate >= 0.3 and rate <= 0.65, "shift %d rate bounds" % id)
		ok((a["bulletin"] as Array).size() <= int(cfg["bulletin_max"]), "shift %d bulletin bound" % id)
		var want_active := 0
		for dr in rules:
			if int(dr["from_shift"]) <= id:
				want_active += 1
		ok((a["active"] as Array).size() == want_active, "shift %d progressive rules (%d)" % [id, want_active])
		ok((a["active"] as Array).size() >= prev_active, "shift %d rulebook only grows" % id)
		prev_active = (a["active"] as Array).size()
		if beats.has(str(id)):
			var f: Array = a["forced"]
			ok(f.size() == 1 and String(f[0]["char"]) == beats[str(id)], "shift %d cast beat %s" % [id, beats[str(id)]])
		else:
			ok((a["forced"] as Array).is_empty(), "shift %d no forced beats" % id)
		var day := Cal.make(int(a["today"]["d"]), int(a["today"]["m"]))
		ok(day > prev_day, "shift %d date advances" % id)
		prev_day = day
	# DB falls back to the generator past the authored shifts, and stops at year end
	ok(int(DB.shift(ShiftGen.authored() + 1)["id"]) == ShiftGen.authored() + 1, "DB.shift falls back to generator")
	ok(DB.shift(total + 1).is_empty(), "no shift beyond the year")
	# generated shifts inherit home expenses from the last authored shift
	ok(not Home.expenses(total).is_empty(), "generated shifts inherit home expenses")
	# linear progression: the next shift is the first unfinished one, 0 past the end
	ok(ShiftGen.next_unfinished({}) == 1, "fresh career starts at shift 1")
	ok(ShiftGen.next_unfinished({"shifts": {"1": {"done": true}, "2": {"done": true}}}) == 3, "next is first unfinished")
	ok(ShiftGen.next_unfinished({"shifts": {"1": {"done": false}, "2": {"done": true}}}) == 1, "gaps are replayed first")
	var full := {"shifts": {}}
	for id in range(1, total + 1):
		full["shifts"][str(id)] = {"done": true}
	ok(ShiftGen.next_unfinished(full) == 0, "finished year returns 0")
	# fairness: full queues for every generated shift validate clean
	for id in range(ShiftGen.authored() + 1, total + 1):
		var sh := ShiftGen.shift(id)
		for s in 3:
			var q := Gen.make_queue(s * 31 + id, sh)
			ok(q.size() == int(sh["count"]), "gen shift %d queue size" % id)
			for c in q:
				var errs := Validator.check(c, sh)
				ok(errs.is_empty(), "gen shift %d seed %d: %s" % [id, s, str(errs)])

func test_data_expansion() -> void:
	# the expanded world: five nations, deep name pools, transit purpose, new cast
	var w: Dictionary = DB.json("world")
	ok((w["nations"] as Dictionary).size() == 5, "five nations")
	for nk in w["nations"]:
		var n: Dictionary = w["nations"][nk]
		ok((n["given"] as Array).size() >= 30 and (n["family"] as Array).size() >= 30, "name pool depth for " + nk)
	ok(w["purposes"].has("Transit") and (w["purposes"]["Transit"] as Array).size() >= 8, "transit purpose lines")
	var chars: Dictionary = w["characters"]
	ok(chars.has("ferenc") and chars.has("mirela") and chars.has("lena"), "full cast present")
	# dialogue: pools of 8 per mood, react pools of 10, sponsor question
	var d: Dictionary = DB.json("dialogue")
	var qids := []
	for q in d["questions"]:
		qids.append(q["id"])
	ok(qids.has("sponsor"), "sponsor question exists")
	for pool in ["why", "stay", "declare", "sponsor"]:
		for m in Look.MOODS:
			ok((d[pool][m] as Array).size() >= 8, "%s pool depth for %s" % [pool, m])
	for r in ["admit", "deny", "detain", "walked"]:
		ok((d["react"][r] as Array).size() >= 10, "react pool depth " + r)
	# cast beats land in generated queues and stay fair
	for id in [4, 7, 10]:
		var sh: Dictionary = ShiftGen.shift(id)
		var q := Gen.make_queue(17, sh)
		ok(q[2]["char"] == "ferenc" and String(q[2]["intended"]) == "", "ferenc honest in shift %d" % id)
		ok(Validator.check(q[2], sh).is_empty(), "ferenc fair in shift %d" % id)
	var sh8: Dictionary = ShiftGen.shift(8)
	var q8 := Gen.make_queue(17, sh8)
	ok(q8[4]["char"] == "mirela" and String(q8[4]["intended"]) == "D02", "mirela D02 in shift 8")
	ok(Validator.check(q8[4], sh8).is_empty(), "mirela fair in shift 8")
	# home vignettes for the whole year
	var vg: Dictionary = DB.json("home").get("vignettes", {})
	for id in range(1, ShiftGen.total() + 1):
		ok(DB.t(vg.get(str(id), "")) != "", "vignette for shift %d" % id)
	# ending variants
	for k in ["ending_good", "ending_mid", "ending_bad"]:
		ok(DB.t(DB.json("strings").get(k, "")) != "", "ending string " + k)
	# shift flavor and the wider twist pool
	var cfg: Dictionary = DB.json("shifts_gen")
	ok((cfg["titles"] as Array).size() >= 18 and (cfg["subtitles"] as Array).size() >= 18, "shift titles and subtitles")
	ok((cfg["tips"] as Array).size() >= 14, "shift tips")
	ok((cfg["twist_texts"] as Dictionary).size() == 5, "five twist types")

func test_bags() -> void:
	# bags appear exactly when the bag rules do, and every item is from the taxonomy
	var pools: Dictionary = DB.json("items")
	var bag_rule_shifts := 0
	for id in range(1, ShiftGen.total() + 1):
		var sh := DB.shift(id)
		var has_rules := false
		for r in ["D15", "D16", "D17", "D18"]:
			if (sh["active"] as Array).has(r):
				has_rules = true
		var q := Gen.make_queue(23, sh)
		for c in q:
			ok((c["docs"] as Dictionary).has("bag") == has_rules, "shift %d bag presence matches bag rules" % id)
			if has_rules:
				var bag: Dictionary = c["docs"]["bag"]
				ok((bag["items"] as Array).size() >= 1, "bag has items")
				for it in bag["items"]:
					var known := false
					for cat in pools:
						if (pools[cat] as Array).has(it):
							known = true
					ok(known, "item from the taxonomy")
		if has_rules:
			bag_rule_shifts += 1
	ok(bag_rule_shifts == 7, "bag rules live in shifts 6-12")
	# today's banned list: present exactly when D18 is, drawn from the bannable categories
	var bannable: Array = DB.json("shifts_gen")["bannable"]
	for id in range(1, ShiftGen.total() + 1):
		var sh := DB.shift(id)
		var banned: Array = sh.get("banned", [])
		if (sh["active"] as Array).has("D18"):
			ok(banned.size() >= 1 and banned.size() <= 2, "shift %d has a banned list" % id)
			for cat in banned:
				ok(bannable.has(cat), "bannable category " + String(cat))
		else:
			ok(banned.is_empty(), "shift %d bans nothing without D18" % id)
	# honest bags never hold a banned article; D18 cases always do
	for id in range(8, ShiftGen.total() + 1):
		var sh := ShiftGen.shift(id)
		var banned: Array = sh.get("banned", [])
		for s in 200:
			var c := Gen.make_case(s * 11 + 7, sh, s % int(sh["count"]))
			var bag: Dictionary = c["docs"]["bag"]
			var held_banned := false
			for it in bag["items"]:
				for cat in banned:
					if (pools[cat] as Array).has(it):
						held_banned = true
			if String(c["intended"]) == "D18":
				ok(held_banned, "D18 case holds a banned article")
			else:
				ok(not held_banned, "non-D18 case holds nothing banned")
	# fairness with bags: every case still clean, one rule max, bag rules exercised
	var counts := {}
	for id in range(6, ShiftGen.total() + 1):
		var sh := ShiftGen.shift(id)
		for s in 300:
			var c := Gen.make_case(s * 7 + 5, sh, s % int(sh["count"]))
			ok(Validator.check(c, sh).is_empty(), "bag shift %d seed %d fair: %s" % [id, s, str(Validator.check(c, sh))])
			var e := Evaluator.evaluate(c, sh["active"], Validator.today_of(sh), sh["bulletin"])
			ok((e["violations"] as Array).size() <= 1, "bag shift %d: at most one rule" % id)
			if c["intended"] != "":
				counts[c["intended"]] = counts.get(c["intended"], 0) + 1
			var bag: Dictionary = c["docs"]["bag"]
			var undeclared_goods := false
			for it in bag["items"]:
				if (pools["goods"] as Array).has(it) and not (bag["declares"] as Array).has(it):
					undeclared_goods = true
			ok(undeclared_goods == (String(c["intended"]) == "D16"), "undeclared goods iff D16 (shift %d seed %d)" % [id, s])
	print("bag rule counts: ", counts)
	for r in ["D15", "D16", "D17", "D18"]:
		ok(counts.get(r, 0) > 5, "rule %s exercised" % r)
	# the declare answer matches the tag: honest traders name their goods, liars say nothing
	for id in range(6, ShiftGen.total() + 1):
		var sh := ShiftGen.shift(id)
		for s in 60:
			var c := Gen.make_case(s * 13 + 1, sh, s % int(sh["count"]))
			var bag: Dictionary = c["docs"]["bag"]
			var a := Dialogue.answer(c, "declare")
			if (bag["declares"] as Array).is_empty():
				ok(not (pools["goods"] as Array).any(func(g): return String(a["text"]).contains(String(g))), "no goods confessed when the tag is empty")
				# a hiding mouth goes vague; an honest one answers plainly
				var hiding := false
				for it in bag["items"]:
					if (pools["goods"] as Array).has(it) or (pools["weapons"] as Array).has(it) or (pools["papers"] as Array).has(it):
						hiding = true
				var dv: Dictionary = DB.json("dialogue")
				var voice := String(c.get("voice", "plain"))
				var vp: Dictionary = dv.get("voices", {}).get(voice, {})
				var sec := "declare_vague" if hiding else "declare"
				var pool: Array = vp[sec] if vp.has(sec) else dv[sec][a["mood"]]
				var texts: Array = pool.map(func(x): return DB.t(x))
				ok(texts.has(String(a["text"])), "declare line from the right pool")
			else:
				ok(String(a["text"]).contains(String(bag["declares"][0]).substr(0, 8)), "declared goods are spoken")
	# clue text names the offending item
	for id in range(6, ShiftGen.total() + 1):
		var sh := ShiftGen.shift(id)
		for s in 300:
			var c := Gen.make_case(s * 7 + 5, sh, s % int(sh["count"]))
			if ["D15", "D16", "D17", "D18"].has(String(c["intended"])):
				var clue := Evaluator.clue_text(String(c["intended"]), c, Validator.today_of(sh))
				ok(not clue.contains("{"), "bag clue placeholders filled")

func test_passport_book() -> void:
	# the booklet: every passport carries the full data page, and its machine
	# lines always match the printed page unless D19 scrambled them
	var exercised := {}
	for id in range(4, ShiftGen.total() + 1):
		var sh := ShiftGen.shift(id)
		for s in 150:
			var c := Gen.make_case(s * 13 + 5, sh, s % int(sh["count"]))
			var p: Dictionary = c["docs"]["passport"]
			for f in ["surname", "given", "pob", "sex", "issued", "authority", "mrz", "stamps"]:
				ok(p.has(f), "passport field " + f)
			ok((p["mrz"] as Array).size() == 2, "two machine lines")
			ok(String(p["given"]) + " " + String(p["surname"]) == String(p["name"]), "name splits cleanly")
			ok(int(p["issued"]) < int(p["expiry"]), "issued before expiry")
			var matches: bool = (p["mrz"] as Array) == Evaluator.mrz_lines(p)
			if String(c["intended"]) == "D19":
				ok(not matches, "D19 machine lines do not match")
				exercised["D19"] = true
			else:
				ok(matches, "machine lines match the page")
			# a labor visa is exactly the honest-Work marker
			var labor := false
			for sst in p["stamps"]:
				if sst["kind"] == "labor":
					labor = true
			if String(c["docs"]["permit"]["purpose"]) == "Work":
				if String(c["intended"]) == "D20":
					ok(not labor, "D20 case lacks the labor visa")
					exercised["D20"] = true
				else:
					ok(labor, "honest Work carries a labor visa")
			else:
				ok(not labor, "no labor visa without Work")
	ok(exercised.has("D19") and exercised.has("D20"), "D19 and D20 exercised")
	ok((ShiftGen.shift(4)["active"] as Array).has("D19"), "D19 active from shift 4")
	ok((ShiftGen.shift(12)["active"] as Array).has("D20"), "D20 active from shift 12")

func test_sfx_data() -> void:
	# every sound event has playable tone parameters
	var ev: Dictionary = DB.json("sfx")
	ok(ev.size() >= 6, "sfx events defined")
	for k in ev:
		ok(float(ev[k]["d"]) > 0.02 and float(ev[k]["f"]) > 20.0, "sfx %s shape" % k)

func test_twists() -> void:
	# every twist fires once, keeps every case fair, and a perfect bot still scores 100%
	var with_twist := 0
	for id in range(1, ShiftGen.total() + 1):
		var sh := DB.shift(id)
		if (sh.get("twist", {}) as Dictionary).is_empty():
			continue
		with_twist += 1
		var se := Session.new(id, 11, "test", "user://test_twist.jsonl")
		var seen := false
		while not se.done():
			var tw := se.check_twist()
			if not tw.is_empty():
				ok(not seen, "twist fires once on shift %d" % id)
				seen = true
			var c := se.current()
			var errs := Validator.check(c, se.shift)
			ok(errs.is_empty(), "twist shift %d case fair: %s" % [id, str(errs)])
			var e := se.expected()
			se.rule(e["ruling"], e["code"])
		ok(seen, "twist fired on shift %d" % id)
		ok(se.queue.size() == int(se.shift["count"]), "queue matches count after twist on shift %d" % id)
		ok(se.summary()["accuracy"] == 100.0, "perfect bot survives twist on shift %d" % id)
	ok(with_twist >= 6, "most shifts have a twist (%d of %d)" % [with_twist, ShiftGen.total()])
	# determinism: same seed, same twist, same queue after it fires
	var a := Session.new(2, 5, "test", "user://test_twa.jsonl")
	var b := Session.new(2, 5, "test", "user://test_twb.jsonl")
	for i in 5:
		var ea := a.expected(); a.rule(ea["ruling"], ea["code"])
		var eb := b.expected(); b.rule(eb["ruling"], eb["code"])
	ok(a.check_twist()["type"] == "bulletin" and b.check_twist()["type"] == "bulletin", "shift 2 twist is the late bulletin")
	ok(JSON.stringify(a.queue) == JSON.stringify(b.queue), "same seed, same queue after twist")
	ok((a.shift["bulletin"] as Array).has("Oskar Rehn"), "bulletin grew")
	# inspection: mistakes before the twist cost a warning, after it a citation
	var s3 := Session.new(3, 11, "test", "user://test_tw3.jsonl")
	for i in 6:
		s3.check_twist()
		var e1 := s3.expected()
		s3.rule(e1["ruling"], e1["code"])
	ok(s3.check_twist()["type"] == "inspection" and s3.strict, "shift 3 inspection fired")
	var e2 := s3.expected()
	var wrong := s3.rule("admit" if e2["ruling"] != "admit" else "deny", "X")
	ok(not wrong["correct"] and wrong["penalty"] == "citation" and s3.warnings == 0, "strict: mistake is a citation, no warnings")

func test_tutorial() -> void:
	# tutorial steps: known advance conditions, non-empty text, last one ends it
	var steps: Array = DB.json("tutorial")
	ok(steps.size() >= 3, "tutorial has steps")
	for st in steps:
		ok(["binder", "time", "ruling"].has(String(st["on"])), "tutorial condition known")
		ok(DB.t(st["text"]).length() > 10, "tutorial text")
		if String(st["on"]) == "time":
			ok(float(st["t"]) > 0.0, "tutorial time positive")
	ok(bool(steps[steps.size() - 1].get("end", false)), "tutorial ends")

func test_fairness() -> void:
	var counts := {}
	var flawed := 0
	var rejected := 0
	for sh in DB.json("shifts"):
		for s in 700:
			var c := Gen.make_case(s * 7 + 13, sh, s % int(sh["count"]))
			var errs := Validator.check(c, sh)
			ok(errs.is_empty(), "shift %d seed %d: %s" % [sh["id"], s, str(errs)])
			if c["attempts"] > 1:
				rejected += 1
			var e := Evaluator.evaluate(c, sh["active"], Validator.today_of(sh), sh["bulletin"])
			ok(e["violations"].size() <= 1, "more than one rule fires")
			ok(e["ruling"] == ("admit" if c["intended"] == "" else DB.directive(c["intended"])["ruling"]), "ruling matches intent")
			if c["intended"] != "":
				flawed += 1
				counts[c["intended"]] = counts.get(c["intended"], 0) + 1
	print("flawed cases: ", flawed, " rejected-then-regenerated: ", rejected, " by rule: ", counts)
	for id in ["D01","D02","D03","D04","D05","D06","D07","D08","D09","D10"]:
		ok(counts.get(id, 0) > 20, "rule %s is exercised" % id)
	# the four late rules only live in generated shifts: exercise them there
	var gcounts := {}
	for gid in range(ShiftGen.authored() + 1, ShiftGen.total() + 1):
		var gsh := ShiftGen.shift(gid)
		for s in 300:
			var gc := Gen.make_case(s * 7 + 13, gsh, s % int(gsh["count"]))
			ok(Validator.check(gc, gsh).is_empty(), "gen shift %d seed %d fair: %s" % [gid, s, str(Validator.check(gc, gsh))])
			var ge := Evaluator.evaluate(gc, gsh["active"], Validator.today_of(gsh), gsh["bulletin"])
			ok((ge["violations"] as Array).size() <= 1, "gen shift %d: at most one rule fires" % gid)
			if gc["intended"] != "":
				gcounts[gc["intended"]] = gcounts.get(gc["intended"], 0) + 1
	print("generated-shift rule counts: ", gcounts)
	for id in ["D11","D12","D13","D14"]:
		ok(gcounts.get(id, 0) > 5, "rule %s exercised in generated shifts" % id)

func test_determinism() -> void:
	var sh := DB.shift(3)
	for s in 50:
		var a := Gen.make_case(s, sh, 2)
		var b := Gen.make_case(s, sh, 2)
		ok(JSON.stringify(a) == JSON.stringify(b), "same seed gives same case")
	var q1 := Gen.make_queue(7, sh)
	var q2 := Gen.make_queue(7, sh)
	ok(JSON.stringify(q1) == JSON.stringify(q2), "same queue")

func test_character() -> void:
	var s1 := Gen.make_queue(5, DB.shift(1))
	ok(s1[3]["char"] == "lena" and s1[3]["intended"] == "", "Lena admitted-case in shift 1 slot 4")
	var s3 := Gen.make_queue(5, DB.shift(3))
	ok(s3[6]["char"] == "lena" and s3[6]["intended"] == "D04", "Lena expired permit in shift 3 slot 7")
	ok(String(DB.t(s3[6]["applicant"]["says"])).begins_with("I only need"), "Lena's shift 3 line")
	ok(String(DB.t(s1[3]["applicant"]["says"])).begins_with("My sister"), "Lena's shift 1 line")
	ok(s1[3]["docs"]["passport"]["name"] == s3[6]["docs"]["passport"]["name"], "same name")
	ok(JSON.stringify(s1[3]["applicant"]["portrait"]) == JSON.stringify(s3[6]["applicant"]["portrait"]), "same face")

func test_session_bots() -> void:
	for sid in [1, 2, 3]:
		var path := "user://test_bot_%d.jsonl" % sid
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		var se := Session.new(sid, 11, "test", path)
		while not se.done():
			var e := se.expected()
			se.rule(e["ruling"], e["code"])
		var sm := se.summary()
		ok(sm["accuracy"] == 100.0 and sm["grade"] == "A" and sm["citations"] == 0, "perfect bot gets A on shift %d" % sid)
		ok(Ledger.read_all(path).size() == se.queue.size(), "ledger has one line per ruling")
		var good := 0
		var total := 0
		var worst_warn := 0
		var max_cit := 0
		for seed_v in 30:
			var lazy := Session.new(sid, seed_v + 100, "test", "user://test_lazy.jsonl")
			while not lazy.done():
				lazy.rule("admit")
			var ls := lazy.summary()
			good += int(ls["correct"]); total += int(ls["total"])
			worst_warn = maxi(worst_warn, lazy.warnings); max_cit = maxi(max_cit, lazy.citations)
		ok(100.0 * good / total < 75.0, "admit-everything bot does badly on shift %d (%.0f%%)" % [sid, 100.0 * good / total])
		ok(worst_warn == 2 and max_cit > 0, "two free warnings then citations")

func test_ledger_append_only() -> void:
	var p := "user://test_ledger.jsonl"
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	Ledger.append(p, {"n": 1})
	var first := Ledger.read_all(p)
	Ledger.append(p, {"n": 2})
	var second := Ledger.read_all(p)
	ok(second.size() == 2 and int(second[0]["n"]) == 1 and JSON.stringify(first[0]) == JSON.stringify(second[0]), "ledger only grows")

func test_save_roundtrip() -> void:
	var s := Store.default_settings()
	s["timer"] = 1
	Store.save_settings(s)
	ok(int(Store.load_settings()["timer"]) == 1, "settings roundtrip")
	var c := Store.new_career()
	c["wage"] = 55
	Store.save_career(c)
	ok(int(Store.load_career()["wage"]) == 55, "career roundtrip")
	Store.erase_career()
	ok(not Store.has_career(), "erase career")
	Store.save_settings(Store.default_settings())

func test_look() -> void:
	var seen := {}
	for i in Look.TOTAL:
		var p := Look.decode(i)
		ok(Look.encode(p["face"], p["hair"], p["glasses"], p["body"]) == i, "look roundtrip %d" % i)
		ok(p["face"] < 10 and p["hair"] < 10 and p["glasses"] < 10 and p["body"] < 10, "look ranges")
		seen[i] = true
	ok(seen.size() == 10000, "10000 distinct looks")
	ok(Look.decode(10007) == Look.decode(7), "decode wraps")

func test_dialogue() -> void:
	var nervous_flawed := 0
	var flawed := 0
	var nervous_honest := 0
	var honest := 0
	var moods := {}
	for sh in DB.json("shifts"):
		for s in 400:
			var c := Gen.make_case(s * 3 + 1, sh, s % int(sh["count"]))
			ok(Look.MOODS.has(c["mood"]), "valid mood")
			ok(c["applicant"]["portrait"]["mood"] == c["mood"], "portrait mood matches case mood")
			moods[c["mood"]] = moods.get(c["mood"], 0) + 1
			for q in Dialogue.questions():
				var a := Dialogue.answer(c, q["id"])
				ok(String(a["text"]) != "" and Look.MOODS.has(a["mood"]), "answer text for " + q["id"])
				ok(JSON.stringify(a) == JSON.stringify(Dialogue.answer(c, q["id"])), "answers deterministic")
			var st := Dialogue.answer(c, "stay")
			ok(String(st["text"]).contains(str(c["docs"]["permit"]["duration"])), "stay answer matches the permit")
			for r in ["admit", "deny", "detain", "walked"]:
				var rc := Dialogue.reaction(c, r)
				ok(String(rc["text"]) != "" and Look.MOODS.has(rc["mood"]), "reaction " + r)
			var nervous: bool = c["mood"] == "worried" or c["mood"] == "scared"
			if c["intended"] != "":
				flawed += 1
				if nervous: nervous_flawed += 1
			elif c["char"] == "":
				honest += 1
				if nervous: nervous_honest += 1
	var pf := float(nervous_flawed) / flawed
	var ph := float(nervous_honest) / honest
	print("nervous: flawed %.2f honest %.2f moods %s" % [pf, ph, str(moods)])
	ok(pf > ph + 0.2, "nervous tells are more common in flawed cases but not reliable")
	ok(ph > 0.1 and pf < 0.9, "tells stay ambiguous")
	for m in Look.MOODS:
		ok(moods.get(m, 0) > 0, "mood %s occurs" % m)

func _is_bilingual(v: Variant) -> bool:
	if typeof(v) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = v
	if not (d.has("en") and d.has("ar")):
		return false
	return String(d["en"]) != "" and String(d["ar"]) != ""

func _has_arabic(s: String) -> bool:
	for i in s.length():
		var u := s.unicode_at(i)
		if (u >= 0x0600 and u <= 0x06FF) or (u >= 0xFB50 and u <= 0xFEFF):
			return true
	return false

func test_i18n() -> void:
	# every UI string has a real English and Arabic value, and the Arabic is Arabic script
	var bad := 0
	for k in DB.json("strings"):
		var v: Dictionary = DB.json("strings")[k]
		# language names stay in their own tongue in both languages
		var need_ar: bool = not ["lang_en", "lang_ar"].has(k)
		if not _is_bilingual(v) or (need_ar and not _has_arabic(String(v["ar"]))):
			bad += 1
			print("i18n strings gap: ", k)
	ok(bad == 0, "strings.json fully bilingual (%d keys)" % DB.json("strings").size())
	# directives: name, rule and clue bilingual
	bad = 0
	for d in DB.json("directives"):
		for f in ["name", "rule", "clue"]:
			if not _is_bilingual(d[f]) or not _has_arabic(String(d[f]["ar"])):
				bad += 1
				print("i18n directive gap: ", d["id"], " ", f)
	ok(bad == 0, "directives bilingual (%d rules)" % DB.json("directives").size())
	# item and category display names bilingual
	bad = 0
	var ia: Dictionary = DB.json("items_ar")
	for sec in ia:
		for k in ia[sec]:
			# items_ar maps the English display name to its Arabic display name
			if not _has_arabic(String(ia[sec][k])):
				bad += 1
				print("i18n item gap: ", sec, ".", k)
	ok(bad == 0, "items_ar bilingual")
	# dialogue: every mood pool and every voice pool fully bilingual
	bad = 0
	var d: Dictionary = DB.json("dialogue")
	for sec in ["why", "stay", "declare", "sponsor", "declare_goods", "declare_vague"]:
		for m in d[sec]:
			for line in d[sec][m]:
				if not _is_bilingual(line) or not _has_arabic(String(line["ar"])):
					bad += 1
					print("i18n dialogue gap: ", sec, "/", m)
	for v in d["voices"]:
		for sec in d["voices"][v]:
			if sec == "react":
				for r in d["voices"][v]["react"]:
					for line2 in d["voices"][v]["react"][r]:
						if not _is_bilingual(line2) or not _has_arabic(String(line2["ar"])):
							bad += 1
							print("i18n voice react gap: ", v, "/", r)
			else:
				for line in d["voices"][v][sec]:
					if not _is_bilingual(line) or not _has_arabic(String(line["ar"])):
						bad += 1
						print("i18n voice gap: ", v, "/", sec)
	ok(bad == 0, "dialogue bilingual incl. voices")
	# language switch actually flips resolution
	var old := DB.lang
	DB.lang = "ar"
	var ar := DB.s("title")
	DB.lang = "en"
	var en := DB.s("title")
	DB.lang = old
	ok(en != ar and _has_arabic(ar), "DB.lang switch resolves Arabic")
	ok(DB.item("bread") != "bread" or DB.lang == "en", "DB.item resolves")

func test_voices() -> void:
	# non-character travellers pick up voices; voiced pools answer and react
	var counts := {}
	for seed_v in 60:
		var q := Gen.make_queue(seed_v, DB.shift(5))
		for c in q:
			if String(c["char"]) == "":
				var v := String(c.get("voice", "plain"))
				counts[v] = counts.get(v, 0) + 1
	ok(counts.get("plain", 0) > counts.get("gruff", 0), "plain is the common voice")
	ok(counts.get("gruff", 0) > 0 and counts.get("comic", 0) > 0 and counts.get("meme", 0) > 0, "gruff/comic/meme all appear: %s" % str(counts))
	# a voiced traveller answers from their own pool, not the mood pool
	var c2: Dictionary = {}
	for seed_v in 60:
		var q := Gen.make_queue(seed_v, DB.shift(5))
		for c in q:
			if String(c["char"]) == "" and String(c.get("voice", "plain")) == "meme":
				c2 = c
				break
		if not c2.is_empty():
			break
	ok(not c2.is_empty(), "found a meme-voiced traveller")
	if not c2.is_empty():
		var a: Dictionary = Dialogue.answer(c2, "why")
		var pool: Array = DB.json("dialogue")["voices"]["meme"]["why"]
		var hit := false
		for line in pool:
			if String(a["text"]) == String(line["en"]):
				hit = true
		ok(hit, "meme voice answers from the meme pool")
		var r: Dictionary = Dialogue.reaction(c2, "admit")
		var rp: Array = DB.json("dialogue")["voices"]["meme"]["react"]["admit"]
		var rhit := false
		for line3 in rp:
			if String(r["text"]) == String(line3["en"]):
				rhit = true
		ok(rhit, "meme voice reacts from the meme pool")
	# characters keep their own lines regardless of voice rolls
	var s1 := Gen.make_queue(5, DB.shift(1))
	ok(String(DB.t(s1[3]["applicant"]["says"])).begins_with("My sister"), "Lena keeps her own line")
	var r2: Dictionary = Dialogue.reaction(s1[3], "admit")
	ok(String(r2["text"]) == String(DB.json("world")["characters"]["lena"]["react"]["admit"]["en"]), "Lena keeps her own reaction")
