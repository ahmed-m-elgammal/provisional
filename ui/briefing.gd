extends Control
var app: Node

func setup(a: Node, args: Dictionary) -> void:
	app = a
	var sh := DB.shift(int(args["shift"]))
	UI.full(self)
	var bg := Poster.new(); bg.style = "window"; UI.full(bg); add_child(bg)
	var card := PanelContainer.new(); card.add_theme_stylebox_override("panel", UI.box(UI.PAPER, UI.CREAM, 0, 28))
	card.position = Vector2(150, 70); card.custom_minimum_size = Vector2(980, 560); add_child(card)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); card.add_child(v)
	var top := HBoxContainer.new(); v.add_child(top)
	top.add_child(UI.lbl("SHIFT %d  ·  %s" % [int(sh["id"]), String(sh["title"]).to_upper()], 66, UI.INK))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(sp)
	top.add_child(UI.lbl(Cal.fmt(Validator.today_of(sh)), 30, UI.RED, UI.bold()))
	UI.rect(v, UI.RED, Vector2.ZERO, Vector2(0, 0)).custom_minimum_size = Vector2(0, 6)
	v.add_child(UI.lbl(DB.s("new_rules"), 28, UI.OLIVE_D))
	var any := false
	for id in sh["active"]:
		var d := DB.directive(id)
		if int(d["from_shift"]) == int(sh["id"]):
			any = true
			var l := UI.lbl("%s  %s" % [d["id"], d["rule"]], 19, UI.INK, UI.body()); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(900, 0); v.add_child(l)
	if not any:
		v.add_child(UI.lbl("NO CHANGES. THE RULEBOOK HOLDS.", 22, UI.INK, UI.body()))
	var banned: Array = sh.get("banned", [])
	if not banned.is_empty():
		var bl := UI.lbl("BANNED TODAY: %s" % ", ".join(banned).to_upper(), 22, UI.RED, UI.bold()); bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; bl.custom_minimum_size = Vector2(900, 0); v.add_child(bl)
	var tip := UI.lbl(String(sh["tip"]), 19, UI.NAVY3, UI.bold()); tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; tip.custom_minimum_size = Vector2(900, 0); v.add_child(tip)
	# consequences: honest people hurt in earlier shifts are named here, once
	var marks: Array = app.career.get("marks", [])
	var shown := int(app.career.get("marks_shown", 0))
	var fresh := marks.slice(shown)
	if not fresh.is_empty():
		v.add_child(UI.lbl(DB.s("consequences"), 28, UI.RED))
		for m in fresh:
			var line := ""
			if String(m["ruling"]) == "detain":
				line = "%s spent a night in the cells and was released without charge. The office noted your name." % String(m["name"]).to_upper()
			else:
				line = "%s was turned back at the bridge with honest papers. Word travels." % String(m["name"]).to_upper()
			var cl := UI.lbl(line, 18, UI.INK, UI.body()); cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; cl.custom_minimum_size = Vector2(900, 0); v.add_child(cl)
		app.career["marks_shown"] = marks.size()
		app.save_career()
	var fill := Control.new(); fill.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(fill)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 20); v.add_child(h)
	h.add_child(UI.lbl("%s  %d" % [DB.s("queue"), int(sh["count"])], 34, UI.INK))
	var sp2 := Control.new(); sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(sp2)
	var b := UI.btn(DB.s("back"), 30); b.custom_minimum_size = Vector2(170, 0); b.pressed.connect(func(): app.go("lobby")); h.add_child(b)
	var go_btn := UI.btn(DB.s("begin"), 38, true); go_btn.custom_minimum_size = Vector2(340, 0); go_btn.pressed.connect(func(): app.go("desk", {"shift": int(sh["id"])})); h.add_child(go_btn)
