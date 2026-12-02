extends SceneTree
## Bot playtest: headless desk economics over generated careers.
## godot --headless --path . -s tools/simulate.gd
## Styles model how different players gather information and rule; Session
## scores them exactly as the desk does. Writes docs/sim_report.md.

const STYLES := ["perfect", "careful", "always_search", "casual", "rushed", "never_search", "mood_follower"]
const CAREERS := 60

var rng := RandomNumberGenerator.new()
var acc_by_shift := {}   # style -> {id: [sum, n]}
var overall := {}        # style -> [sum, n]
var walkouts := {}
var citations := {}
var warnings := {}
var endings := {}
var err_by_rule := {}    # intended rule (or "honest") -> missed count (non-perfect styles)
var twist_acc := {}      # style -> {"twist": [sum,n], "plain": [sum,n]}
var debts := {}
var searches := {}
var style_shift_acc := {}  # per style per shift list, for spike detection

func _initialize() -> void:
	rng.seed = 4242
	for st in STYLES:
		acc_by_shift[st] = {}
		overall[st] = [0.0, 0]
		walkouts[st] = 0
		citations[st] = 0
		warnings[st] = 0
		endings[st] = {"good": 0, "mid": 0, "bad": 0}
		twist_acc[st] = {"twist": [0.0, 0], "plain": [0.0, 0]}
		debts[st] = 0
		searches[st] = 0
		style_shift_acc[st] = {}
	for career in CAREERS:
		var career_seed := 1000 + career * 17
		var acc_sum := {}
		var acc_n := {}
		var wallet := {}
		for st in STYLES:
			acc_sum[st] = 0.0
			acc_n[st] = 0
			wallet[st] = {"balance": 10}
		for id in range(1, ShiftGen.total() + 1):
			var sh := DB.shift(id)
			var has_twist: bool = not (sh.get("twist", {}) as Dictionary).is_empty()
			for st in STYLES:
				var se := Session.new(id, career_seed, "sim", "user://sim.jsonl")
				var stats := {"walk": 0, "search": 0, "missed": {}}
				while not se.done():
					se.check_twist()
					_play_case(st, se, stats)
				var sm := se.summary()
				var acc := float(sm["accuracy"])
				overall[st][0] += acc
				overall[st][1] += 1
				acc_sum[st] += acc
				acc_n[st] += 1
				if not acc_by_shift[st].has(id):
					acc_by_shift[st][id] = [0.0, 0]
				acc_by_shift[st][id][0] += acc
				acc_by_shift[st][id][1] += 1
				var tk := "twist" if has_twist else "plain"
				twist_acc[st][tk][0] += acc
				twist_acc[st][tk][1] += 1
				walkouts[st] += stats["walk"]
				searches[st] += stats["search"]
				citations[st] += int(sm["citations"])
				warnings[st] += int(sm["warnings"])
				for k in stats["missed"]:
					err_by_rule[k] = err_by_rule.get(k, 0) + stats["missed"][k]
				var home: Dictionary = Home.apply(wallet[st], id, int(sm["wage"]))
				if int(home["after"]) < 0:
					debts[st] += 1
		for st in STYLES:
			var avg: float = acc_sum[st] / maxf(1.0, float(acc_n[st]))
			endings[st]["good" if avg >= 85.0 else ("bad" if avg < 60.0 else "mid")] += 1
	_write_report()

func _play_case(st: String, se, stats: Dictionary) -> void:
	var c: Dictionary = se.current()
	var budget: float = 45.0 * se.patience_factor
	var dwell: float = {"perfect": 12.0, "careful": 16.0, "always_search": 16.0, "casual": 12.0, "rushed": 7.0, "never_search": 10.0, "mood_follower": 8.0}[st]
	var t: float = dwell * (0.8 + rng.randf() * 0.4)
	t += 2.0  # flipping the passport booklet open on the desk
	var searched := false
	match st:
		"perfect", "careful", "always_search":
			searched = (c["docs"] as Dictionary).has("bag")
		"casual":
			searched = (c["docs"] as Dictionary).has("bag") and rng.randf() < 0.5
	var asks := 0
	match st:
		"careful":
			asks = 1
		"casual":
			asks = 1 if rng.randf() < 0.3 else 0
		"mood_follower":
			asks = 1
	if searched:
		t += 8.0
	t += asks * 5.0
	if t > budget:
		stats["walk"] += 1
		se.rule("walked")
		return
	if searched:
		stats["search"] += 1
	# what the bot can see: an unsearched bag simply does not exist for them
	var vis: Dictionary = c
	if not searched and (c["docs"] as Dictionary).has("bag"):
		vis = c.duplicate()
		var vd: Dictionary = c["docs"].duplicate()
		vd.erase("bag")
		vis["docs"] = vd
	var e := Evaluator.evaluate(vis, se.shift["active"], se.today, se.shift.get("bulletin", []))
	var ruling: String = e["ruling"]
	var code: String = e["code"]
	if st == "mood_follower":
		# rules by the face and the voice, not the papers
		var m: String = c["mood"]
		if m == "scared":
			ruling = "detain"
		elif m == "worried" and rng.randf() < 0.5:
			ruling = "deny"
		else:
			ruling = "admit"
		code = _guess_code(se, ruling)
	else:
		var err: float = {"perfect": 0.0, "careful": 0.02, "always_search": 0.03, "casual": 0.08, "rushed": 0.15, "never_search": 0.05}[st]
		if rng.randf() < float(err):
			if ruling == "admit":
				ruling = "deny"
			elif ruling == "deny":
				ruling = "admit"
			else:
				ruling = "deny"
			code = _guess_code(se, ruling)
	var res: Dictionary = se.rule(ruling, code)
	if not res["correct"]:
		var k: String = String(c["intended"]) if String(c["intended"]) != "" else "honest"
		stats["missed"][k] = stats["missed"].get(k, 0) + 1

func _guess_code(se, ruling: String) -> String:
	if ruling == "admit":
		return ""
	var opts: Array = []
	for id in se.shift["active"]:
		var d := DB.directive(id)
		if d["ruling"] == ruling:
			opts.append(d["code"])
	if opts.is_empty():
		return ""
	return String(opts[rng.randi() % opts.size()])

func _pct(sum_n: Array) -> float:
	return sum_n[0] / maxf(1.0, float(sum_n[1]))

func _write_report() -> void:
	var L: Array = []
	L.append("# Provisional - bot playtest report")
	L.append("")
	L.append("%d careers x %d styles x %d shifts. Desk economics modeled: patience 45s per applicant (x0.6 in a rush twist), search +8s, ask +5s, booklet +2s, over budget = walk-out. Scoring is the real Session." % [CAREERS, STYLES.size(), ShiftGen.total()])
	L.append("")
	L.append("## Overall")
	L.append("")
	L.append("| style | accuracy | walk-outs | searches | warnings | citations | debts | endings (G/M/B) |")
	L.append("|---|---|---|---|---|---|---|---|")
	for st in STYLES:
		L.append("| %s | %.1f%% | %d | %d | %d | %d | %d | %d/%d/%d |" % [st, _pct(overall[st]), walkouts[st], searches[st], warnings[st], citations[st], debts[st], endings[st]["good"], endings[st]["mid"], endings[st]["bad"]])
	L.append("")
	L.append("## Accuracy by shift")
	L.append("")
	var hdr := "| shift |"
	var sep := "|---|"
	for st in STYLES:
		hdr += " %s |" % st
		sep += "---|"
	L.append(hdr)
	L.append(sep)
	for id in range(1, ShiftGen.total() + 1):
		var row := "| %d |" % id
		for st in STYLES:
			row += " %.0f |" % _pct(acc_by_shift[st][id])
		L.append(row)
	L.append("")
	L.append("## Twist shifts vs plain shifts (accuracy)")
	L.append("")
	L.append("| style | twist | plain |")
	L.append("|---|---|---|")
	for st in STYLES:
		L.append("| %s | %.1f%% | %.1f%% |" % [st, _pct(twist_acc[st]["twist"]), _pct(twist_acc[st]["plain"])])
	L.append("")
	L.append("## Most-missed cases by intended rule (all non-perfect styles)")
	L.append("")
	var pairs: Array = []
	for k in err_by_rule:
		pairs.append([k, err_by_rule[k]])
	pairs.sort_custom(func(a, b): return a[1] > b[1])
	for p in pairs:
		L.append("- %s: %d" % [p[0], p[1]])
	L.append("")
	var text := "\n".join(L)
	print(text)
	var f := FileAccess.open("res://docs/sim_report.md", FileAccess.WRITE)
	f.store_string(text + "\n")
	f.close()
	print("written: docs/sim_report.md")
	quit()
