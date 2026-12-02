extends Control
var app: Node

func setup(a: Node, args: Dictionary) -> void:
	app = a
	var sm: Dictionary = args["summary"]
	var results: Array = args["results"]
	UI.full(self)
	var bg := Poster.new(); bg.style = "plain"; UI.full(bg); add_child(bg)
	UI.rect(self, UI.OLIVE_D, Vector2(0, 0), Vector2(1280, 110))
	var t := UI.lbl("%s  ·  SHIFT %d" % [DB.s("debrief"), int(sm["shift"])], 72, UI.CREAM); t.position = Vector2(60, 16); add_child(t)
	UI.rect(self, UI.RED, Vector2(60, 100), Vector2(220, 8))
	# left: grade + numbers
	var left := PanelContainer.new(); left.add_theme_stylebox_override("panel", UI.box(UI.PAPER, UI.CREAM, 0, 22)); left.position = Vector2(60, 140); left.custom_minimum_size = Vector2(340, 560); add_child(left)
	var lv := VBoxContainer.new(); lv.add_theme_constant_override("separation", 6); left.add_child(lv)
	var g := UI.lbl(str(sm["grade"]), 140, UI.RED if sm["grade"] != "A" else UI.OLIVE, UI.head(), HORIZONTAL_ALIGNMENT_CENTER); lv.add_child(g)
	lv.add_child(_stat("CORRECT", "%d / %d" % [int(sm["correct"]), int(sm["total"])]))
	lv.add_child(_stat("WARNINGS", str(sm["warnings"])))
	lv.add_child(_stat("CITATIONS", str(sm["citations"])))
	lv.add_child(_stat("WAGE", "+%d" % int(sm["wage"])))
	var home: Dictionary = args.get("home", {})
	if not home.is_empty():
		lv.add_child(UI.lbl(DB.s("home"), 24, UI.OLIVE_D, UI.head()))
		for it in home["items"]:
			lv.add_child(_stat(String(it["label"]).to_upper(), "-%d" % int(it["cost"])))
		var bal := int(home["after"])
		var bl := _stat(DB.s("balance"), str(bal))
		if bal < 0:
			bl = _stat(DB.s("in_debt"), str(bal))
		lv.add_child(bl)
		if bal < 0:
			var dl := UI.lbl(String(DB.json("home")["debt_line"]), 15, UI.RED, UI.body()); dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; dl.custom_minimum_size = Vector2(300, 0); lv.add_child(dl)
		var vg: String = String(DB.json("home").get("vignettes", {}).get(str(int(sm["shift"])), ""))
		if vg != "":
			var vl := UI.lbl(vg, 15, UI.INK.darkened(0.25), UI.body()); vl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vl.custom_minimum_size = Vector2(300, 0); lv.add_child(vl)
	# right: what you missed
	var rh := UI.lbl(DB.s("missed"), 40, UI.CREAM); rh.position = Vector2(440, 138); add_child(rh)
	var sc := ScrollContainer.new(); sc.position = Vector2(440, 190); sc.size = Vector2(780, 420); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; add_child(sc)
	var rv := VBoxContainer.new(); rv.add_theme_constant_override("separation", 10); rv.custom_minimum_size = Vector2(760, 0); sc.add_child(rv)
	var n := 0
	for r in results:
		if r["correct"]: continue
		n += 1
		rv.add_child(_miss_card(r))
	var mem := _memory(int(sm["shift"]), results)
	if mem != "":
		rv.add_child(_note_card(mem))
	if n == 0:
		rv.add_child(UI.lbl(DB.s("no_mistakes"), 26, UI.OLIVE))
	var b := UI.btn("CONTINUE", 40, true); b.position = Vector2(930, 636); b.size = Vector2(290, 66)
	var first := bool(args.get("first", false))
	# straight on to the next day's briefing; the player never picks a shift
	b.pressed.connect(func(): app.go("ending" if (int(sm["shift"]) == ShiftGen.total() and first) else "briefing", {"shift": int(sm["shift"]) + 1}))
	add_child(b)

func _stat(k: String, v: String) -> Control:
	var h := HBoxContainer.new()
	h.add_child(UI.lbl(k, 28, UI.INK))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(sp)
	h.add_child(UI.lbl(v, 30, UI.RED, UI.bold()))
	return h

func _verb(r: String) -> String:
	return {"admit": "admitted", "deny": "denied", "detain": "detained", "walked": "let walk out"}.get(r, r)

func _miss_card(r: Dictionary) -> Control:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UI.box(UI.NAVY2, UI.CREAM, 3, 14))
	var v := VBoxContainer.new(); p.add_child(v)
	v.add_child(UI.lbl("%s  ·  you %s, correct: %s" % [String(r["name"]).to_upper(), _verb(r["ruling"]), String(r["expected"]).to_upper()], 28, UI.CREAM))
	var clue := "Nothing was wrong. Honest applicant." if r["clues"].is_empty() else String(r["clues"][0])
	var l := UI.lbl("CLUE  " + clue, 18, UI.PAPER, UI.body()); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(730, 0); v.add_child(l)
	if r["ruling"] == r["expected"] and r["expected"] != "admit":
		v.add_child(UI.lbl("Right ruling, wrong reason code.", 16, UI.RED, UI.body()))
	return p

func _note_card(text: String) -> Control:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UI.box(UI.PAPER, UI.RED, 3, 14))
	var l := UI.lbl("LEDGER  " + text, 19, UI.INK, UI.bold()); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(730, 0); p.add_child(l)
	return p

## The ledger comes back: a face you ruled on earlier returns in a later shift.
func _memory(shift_id: int, results: Array) -> String:
	if shift_id < 3:
		return ""
	var cid := str(app.career.get("career_id", ""))
	var earlier := ""
	for e in Ledger.read_all(Store.LEDGER):
		if e.get("career_id", "") == cid and e.get("char", "") == "lena" and int(e.get("shift", 0)) == 1:
			earlier = str(e.get("ruling", ""))
	var now := ""
	for r in results:
		if r["char"] == "lena": now = str(r["ruling"])
	if earlier == "" or now == "":
		return ""
	return "Lena Voss. Shift 1: you %s her. Today: you %s her. Her permit ran out a day ago. Every ruling has a face." % [_verb(earlier), _verb(now)]
