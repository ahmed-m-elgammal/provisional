extends Control
## The clerk's service record: a read-only file. Shifts are never chosen here;
## the lobby's Continue goes straight to the next briefing.
var app: Node

func setup(a: Node, _args: Dictionary) -> void:
	app = a
	UI.full(self)
	UI.rtl(self)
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
	fv.add_child(UI.lbl(DB.s("shifts_fmt") % [done, ShiftGen.total()], 28, UI.INK))
	fv.add_child(UI.lbl("%s  %d" % [DB.s("wage"), int(app.career.get("wage", 0))], 28, UI.INK))
	var bal := int(app.career.get("balance", 10))
	fv.add_child(UI.lbl("%s  %d" % [DB.s("in_debt") if bal < 0 else DB.s("balance"), bal], 26, UI.RED if bal < 0 else UI.OLIVE_D))
	# the year, read-only: one row per shift with its grade
	var sc := ScrollContainer.new(); sc.position = Vector2(380, 160); sc.size = Vector2(830, 460)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; add_child(sc)
	var col := VBoxContainer.new(); col.add_theme_constant_override("separation", 10); col.custom_minimum_size = Vector2(810, 0); sc.add_child(col)
	for id in range(1, ShiftGen.total() + 1):
		col.add_child(_row(DB.shift(id), shifts.get(str(id), {})))

func _row(sh: Dictionary, rec: Dictionary) -> Control:
	var p := PanelContainer.new()
	var is_done := bool(rec.get("done", false))
	p.add_theme_stylebox_override("panel", UI.box(UI.NAVY2 if is_done else UI.NAVY, UI.CREAM if is_done else UI.NAVY3, 3, 12))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); p.add_child(h)
	h.add_child(UI.lbl(str(int(sh["id"])), 56, UI.CREAM if is_done else UI.NAVY3))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); h.add_child(v)
	v.add_child(UI.lbl(DB.t(sh["title"]).to_upper(), 26, UI.CREAM if is_done else UI.NAVY3))
	v.add_child(UI.lbl(DB.s("applicants_fmt") % [Cal.fmt(Cal.make(int(sh["today"]["d"]), int(sh["today"]["m"]))), int(sh["count"])], 15, (UI.CREAM.darkened(0.2) if is_done else UI.NAVY3), UI.body()))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(sp)
	if is_done:
		var g := UI.tag(DB.s("grade_fmt") % str(rec.get("grade", "C")), 30, UI.RED if str(rec.get("grade", "C")) != "A" else UI.OLIVE, -4.0)
		h.add_child(g)
	else:
		h.add_child(UI.lbl("—", 40, UI.NAVY3))
	return p
