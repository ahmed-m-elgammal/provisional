extends Control
var app: Node

func setup(a: Node, _args: Dictionary) -> void:
	app = a
	UI.full(self)
	var bg := Poster.new(); bg.style = "plain"; UI.full(bg); add_child(bg)
	UI.rect(self, UI.OLIVE_D, Vector2(0, 0), Vector2(1280, 110))
	var t := UI.lbl(DB.s("career_title"), 76, UI.CREAM); t.position = Vector2(70, 14); add_child(t)
	UI.rect(self, UI.RED, Vector2(70, 100), Vector2(220, 8))
	var back := UI.btn(DB.s("back"), 30); back.position = Vector2(1040, 26); back.size = Vector2(190, 58); back.pressed.connect(func(): app.go("lobby")); add_child(back)
	# personnel file
	var file := PanelContainer.new(); file.add_theme_stylebox_override("panel", UI.box(UI.PAPER, UI.CREAM, 0, 22))
	file.position = Vector2(70, 160); file.custom_minimum_size = Vector2(280, 440); add_child(file)
	var fv := VBoxContainer.new(); fv.add_theme_constant_override("separation", 8); file.add_child(fv)
	var ph := Portrait.new(); ph.custom_minimum_size = Vector2(150, 180)
	ph.set_parts({"face": 1, "skin": 1, "hair": 0, "hair_col": 0, "hat": -1, "body": 1, "eyes": 0, "brows": 0, "mood": "neutral", "glasses": 0, "age": 1}, true); fv.add_child(ph)
	fv.add_child(UI.lbl(DB.s("clerk_role"), 30, UI.INK))
	fv.add_child(UI.lbl(DB.s("badge"), 17, UI.OLIVE_D, UI.bold()))
	var shifts: Dictionary = app.career.get("shifts", {})
	var done := 0
	for k in shifts.keys():
		if bool(shifts[k].get("done", false)): done += 1
	fv.add_child(UI.lbl("SHIFTS  %d / %d" % [done, ShiftGen.total()], 28, UI.INK))
	fv.add_child(UI.lbl("%s  %d" % [DB.s("wage"), int(app.career.get("wage", 0))], 28, UI.INK))
	var bal := int(app.career.get("balance", 10))
	fv.add_child(UI.lbl("%s  %d" % [DB.s("in_debt") if bal < 0 else DB.s("balance"), bal], 26, UI.RED if bal < 0 else UI.OLIVE_D))
	# shift cards: authored shifts plus the generated rest of the year, in a scroll row
	var sc := ScrollContainer.new(); sc.position = Vector2(380, 160); sc.size = Vector2(830, 460)
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; add_child(sc)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 20); sc.add_child(row)
	for id in range(1, ShiftGen.total() + 1):
		row.add_child(_card(DB.shift(id), shifts))

func _card(sh: Dictionary, shifts: Dictionary) -> Control:
	var id := int(sh["id"])
	var rec: Dictionary = shifts.get(str(id), {})
	var is_done := bool(rec.get("done", false))
	var unlocked := id == 1 or bool(shifts.get(str(id - 1), {}).get("done", false))
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(250, 440); p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var bgc := UI.NAVY2 if unlocked else UI.NAVY
	p.add_theme_stylebox_override("panel", UI.box(bgc, UI.CREAM if unlocked else UI.NAVY3, 4, 18))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); p.add_child(v)
	v.add_child(UI.lbl("SHIFT", 24, UI.OLIVE if unlocked else UI.NAVY3))
	v.add_child(UI.lbl(str(id), 130, UI.CREAM if unlocked else UI.NAVY3))
	v.add_child(UI.lbl(String(sh["title"]).to_upper(), 36, UI.CREAM if unlocked else UI.NAVY3))
	v.add_child(UI.lbl(String(sh["subtitle"]).to_upper(), 20, UI.OLIVE if unlocked else UI.NAVY3, UI.bold()))
	v.add_child(UI.lbl(Cal.fmt(Cal.make(int(sh["today"]["d"]), int(sh["today"]["m"]))), 16, UI.CREAM.darkened(0.2) if unlocked else UI.NAVY3, UI.body()))
	v.add_child(UI.lbl("%d APPLICANTS" % int(sh["count"]), 16, UI.CREAM.darkened(0.2) if unlocked else UI.NAVY3, UI.body()))
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(sp)
	if is_done:
		var g := UI.tag("GRADE %s" % str(rec.get("grade", "C")), 44, UI.RED if str(rec.get("grade", "C")) != "A" else UI.OLIVE, -5.0)
		v.add_child(g)
		var rb := UI.btn("REPLAY", 26); rb.pressed.connect(func(): app.go("briefing", {"shift": id})); v.add_child(rb)
	elif unlocked:
		var b := UI.btn(DB.s("ready"), 34, true); b.pressed.connect(func(): app.go("briefing", {"shift": id})); v.add_child(b)
	else:
		v.add_child(UI.lbl(DB.s("locked"), 34, UI.NAVY3))
	return p
