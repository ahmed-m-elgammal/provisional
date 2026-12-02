extends Control
var app: Node

func setup(a: Node, _args: Dictionary) -> void:
	app = a
	UI.full(self)
	UI.rtl(self)
	var bg := Poster.new(); bg.style = "lobby"; UI.full(bg); add_child(bg)
	# poster frame with the inspector
	var frame := ColorRect.new(); frame.color = UI.CREAM; frame.position = Vector2(820, 70); frame.size = Vector2(360, 470); add_child(frame)
	var inner := ColorRect.new(); inner.color = UI.NAVY2; inner.position = Vector2(836, 86); inner.size = Vector2(328, 360); add_child(inner)
	var sun := Poster.new(); sun.style = "window"; sun.position = Vector2(836, 86); sun.size = Vector2(328, 360); sun.clip_contents = true; add_child(sun)
	var p := Portrait.new(); p.position = Vector2(866, 130); p.size = Vector2(270, 316)
	p.set_parts({"face": 3, "skin": 0, "hair": 6, "hair_col": 2, "hat": 1, "body": 6, "eyes": 2, "brows": 2, "mood": "neutral", "glasses": 0, "age": 2}); add_child(p)
	var cap := UI.lbl(DB.s("lobby_cap1"), 34, UI.INK, UI.head(), HORIZONTAL_ALIGNMENT_CENTER)
	cap.position = Vector2(820, 458); cap.size = Vector2(360, 40); add_child(cap)
	var cap2 := UI.lbl(DB.s("lobby_cap2"), 22, UI.RED, UI.head(), HORIZONTAL_ALIGNMENT_CENTER)
	cap2.position = Vector2(820, 498); cap2.size = Vector2(360, 30); add_child(cap2)
	# title block
	# explicit bounds keep the mirrored right-to-left layout on screen
	var place := UI.lbl(DB.s("place"), 18, UI.CREAM, UI.bold(), HORIZONTAL_ALIGNMENT_RIGHT if UI.arabic else HORIZONTAL_ALIGNMENT_LEFT); place.position = Vector2(70, 56); place.size = Vector2(700, 28); add_child(place)
	var title := UI.lbl(DB.s("title"), 120 if UI.arabic else 168, UI.CREAM, UI.head(), HORIZONTAL_ALIGNMENT_RIGHT if UI.arabic else HORIZONTAL_ALIGNMENT_LEFT); title.position = Vector2(56, 88 if UI.arabic else 60); title.size = Vector2(760, 200); add_child(title)
	UI.rect(self, UI.RED, Vector2(74, 262), Vector2(560, 10))
	var tag := UI.lbl(DB.s("tagline"), 30, UI.CREAM, UI.bold(), HORIZONTAL_ALIGNMENT_RIGHT if UI.arabic else HORIZONTAL_ALIGNMENT_LEFT); tag.position = Vector2(74, 282); tag.size = Vector2(700, 44); add_child(tag)
	var col := VBoxContainer.new(); col.position = Vector2(74, 358); col.size = Vector2(430, 300); col.add_theme_constant_override("separation", 12); add_child(col)
	if Store.has_career():
		var c := UI.btn(DB.s("continue"), 38, true); c.pressed.connect(_continue); col.add_child(c)
		var r := UI.btn(DB.s("record"), 30); r.pressed.connect(func(): app.go("career")); col.add_child(r)
		var n := UI.btn(DB.s("new_career"), 32); n.pressed.connect(_ask_new); col.add_child(n)
	else:
		var n2 := UI.btn(DB.s("new_career"), 38, true); n2.pressed.connect(_start_new); col.add_child(n2)
	var st := UI.btn(DB.s("settings"), 32); st.pressed.connect(func(): app.go("settings")); col.add_child(st)

## The player never picks a shift: continue goes straight to today's briefing.
func _continue() -> void:
	var nxt := ShiftGen.next_unfinished(app.career)
	if nxt == 0:
		app.go("ending")
	else:
		app.go("briefing", {"shift": nxt})

func _start_new() -> void:
	app.career = Store.new_career()
	app.go("briefing", {"shift": 1})

func _ask_new() -> void:
	var shade := ColorRect.new(); shade.color = Color(0, 0, 0, 0.7); UI.full(shade); add_child(shade)
	var box := PanelContainer.new(); box.add_theme_stylebox_override("panel", UI.box(UI.NAVY2, UI.CREAM, 4, 28))
	box.position = Vector2(300, 230); box.custom_minimum_size = Vector2(680, 0); shade.add_child(box)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 20); box.add_child(v)
	v.add_child(UI.lbl(DB.s("confirm_new"), 36, UI.CREAM, UI.head(), HORIZONTAL_ALIGNMENT_CENTER))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 20); v.add_child(h)
	var y := UI.btn(DB.s("yes"), 34, true); y.size_flags_horizontal = Control.SIZE_EXPAND_FILL; y.pressed.connect(_start_new); h.add_child(y)
	var no := UI.btn(DB.s("no"), 34); no.size_flags_horizontal = Control.SIZE_EXPAND_FILL; no.pressed.connect(func(): shade.queue_free()); h.add_child(no)
