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
	test_session_bots()
	test_ledger_append_only()
	test_save_roundtrip()
	print("checks: %d, failures: %d" % [checks, fails])
	quit(1 if fails > 0 else 0)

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
	ok(String(s3[6]["applicant"]["says"]).begins_with("I only need"), "Lena's shift 3 line")
	ok(String(s1[3]["applicant"]["says"]).begins_with("My sister"), "Lena's shift 1 line")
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
