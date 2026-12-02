extends Control
## The desk: one shift. Logic lives in Session; this is presentation and input.
var app: Node
var se: Session
var shift: Dictionary
var active_ruling := false
var patience := 0.0
var patience_max := 45.0
var beat := 0.0
var timed := true
var docs: Dictionary = {}
var flags: Array = []
var mag := false
var notes := false
var portrait: Portrait
var bubble: Label
var bar_fill: ColorRect
var bar_back: ColorRect
var count_lbl: Label
var strikes_lbl: Label
var clock_lbl: Label
var desk_layer: Control
var binder: Control
var binder_open := false
var overlay: Control
var tool_mag: Button
var tool_search: Button
var bag_paid := false  # the first look in the bag costs patience, re-opening is free
var tool_notes: Button
var tool_ask: Button
var q_menu: Control
var asked: Array = []
var stamp_btns: Array = []
var paused := false
var rules_text: VBoxContainer
var scale_t := 1.0

func setup(a: Node, args: Dictionary) -> void:
	app = a
	var sid := int(args["shift"])
	se = Session.new(sid, int(app.career.get("seed", 1)), str(app.career.get("career_id", "")))
	shift = se.shift
	timed = int(app.settings["timer"]) != 2
	patience_max = [45.0, 90.0, 1.0][int(app.settings["timer"])]
	scale_t = [1.0, 1.2, 1.4][int(app.settings["text"])]
	UI.full(self)
	UI.rtl(self)
	_build()
	if int(args["shift"]) == 1 and not bool(app.career.get("tutorial", false)):
		_tut_start()
	_next_applicant()

func _build() -> void:
	var bg := Poster.new(); bg.style = "plain"; UI.full(bg); add_child(bg)
	# wall posters either side of the booth window
	_wall_poster(Vector2(20, 70), Vector2(210, 210), UI.RED, DB.s("poster_rules").replace(" ", "\n"), UI.CREAM)
	_wall_poster(Vector2(1050, 70), Vector2(210, 210), UI.OLIVE, DB.s("poster_order").replace(" ", "\n"), UI.CREAM)
	# window
	var win := Poster.new(); win.style = "window"; win.position = Vector2(250, 58); win.size = Vector2(780, 246); win.clip_contents = true; add_child(win)
	_frame(Rect2(250, 58, 780, 246))
	portrait = Portrait.new(); portrait.position = Vector2(308, 66); portrait.size = Vector2(216, 258); add_child(portrait)
	var bub := PanelContainer.new(); bub.add_theme_stylebox_override("panel", UI.box(UI.CREAM, UI.INK, 3, 12)); bub.position = Vector2(570, 110); bub.custom_minimum_size = Vector2(400, 0); add_child(bub)
	bubble = UI.lbl("", 21, UI.INK, UI.bold()); bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; bubble.custom_minimum_size = Vector2(380, 0); bub.add_child(bubble)
	# counter
	UI.rect(self, UI.INK, Vector2(0, 300), Vector2(1280, 14))
	UI.rect(self, UI.OLIVE_D, Vector2(0, 314), Vector2(1280, 406))
	UI.rect(self, UI.OLIVE, Vector2(0, 314), Vector2(1280, 4))
	var props := DeskProps.new(); UI.full(props); props.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(props)
	desk_layer = Control.new(); desk_layer.position = Vector2(0, 0); desk_layer.size = Vector2(1280, 720); desk_layer.mouse_filter = Control.MOUSE_FILTER_PASS; add_child(desk_layer)
	# top bar
	UI.rect(self, UI.INK, Vector2(0, 0), Vector2(1280, 52))
	clock_lbl = UI.lbl("", 26, UI.CREAM); clock_lbl.position = Vector2(24, 8); add_child(clock_lbl)
	bar_back = UI.rect(self, UI.NAVY3, Vector2(400, 14), Vector2(430, 24))
	bar_fill = UI.rect(self, UI.OLIVE, Vector2(404, 18), Vector2(422, 16))
	var pl := UI.lbl(DB.s("patience"), 18, UI.CREAM.darkened(0.2), UI.body()); pl.position = Vector2(300, 14); pl.size = Vector2(90, 24); add_child(pl)
	if UI.arabic:
		# post-add writes in an RTL tree are visual coordinates: put the word in the
		# gap between the patience bar's screen end (~876) and the clock (~980)
		pl.position.x = 890
		pl.size.x = 80
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_lbl = UI.lbl("", 26, UI.CREAM, UI.head(), HORIZONTAL_ALIGNMENT_RIGHT); count_lbl.position = Vector2(860, 8); count_lbl.size = Vector2(110, 36); add_child(count_lbl)
	strikes_lbl = UI.lbl("", 22, UI.CREAM, UI.head(), HORIZONTAL_ALIGNMENT_RIGHT); strikes_lbl.position = Vector2(960, 12); strikes_lbl.size = Vector2(200, 30); add_child(strikes_lbl)
	var pb := UI.btn("II", 24); pb.position = Vector2(1190, 4); pb.size = Vector2(70, 44); pb.pressed.connect(_pause); add_child(pb)
	# tool tray (right)
	var tray_x := 1060
	stamp_btns = []
	var y := 340
	for r in ["admit", "deny", "detain"]:
		var b := UI.btn(DB.s(r), 40, r == "admit")
		b.position = Vector2(tray_x, y); b.size = Vector2(200, 66)
		if r == "admit":
			b.add_theme_stylebox_override("normal", UI.box(UI.OLIVE, UI.CREAM, 3, 10))
		elif r == "deny":
			b.add_theme_stylebox_override("normal", UI.box(UI.RED, UI.CREAM, 3, 10))
		b.pressed.connect(_on_stamp.bind(r))
		add_child(b); stamp_btns.append(b); y += 74
	# bottom tool bar, like the mockup's: question, bag, magnifier, notes
	UI.rect(self, UI.INK, Vector2(0, 674), Vector2(1280, 46))
	tool_ask = UI.btn(DB.s("question"), 20); tool_ask.position = Vector2(20, 678); tool_ask.size = Vector2(190, 38); tool_ask.pressed.connect(_toggle_ask); add_child(tool_ask)
	tool_search = UI.btn(DB.s("search"), 20); tool_search.position = Vector2(222, 678); tool_search.size = Vector2(220, 38); tool_search.pressed.connect(_open_bag); tool_search.visible = false; add_child(tool_search)
	tool_mag = UI.btn(DB.s("magnifier"), 20); tool_mag.position = Vector2(454, 678); tool_mag.size = Vector2(200, 38); tool_mag.pressed.connect(_toggle_mag); add_child(tool_mag)
	tool_notes = UI.btn(DB.s("notes"), 20); tool_notes.position = Vector2(666, 678); tool_notes.size = Vector2(180, 38); tool_notes.pressed.connect(_toggle_notes); add_child(tool_notes)
	# the speaker on the window, so the applicant is not a flat cut-out
	portrait.animate = true
	# rulebook tab + slide-over
	_build_binder()

func _wall_poster(pos: Vector2, sz: Vector2, col: Color, text: String, tc: Color) -> void:
	UI.rect(self, col, pos, sz)
	UI.rect(self, UI.INK, pos + Vector2(10, sz.y - 18), Vector2(sz.x - 20, 6))
	var l := UI.lbl(text, 38, tc, UI.head(), HORIZONTAL_ALIGNMENT_CENTER); l.position = pos + Vector2(0, 10); l.size = Vector2(sz.x, sz.y - 40); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; add_child(l)

func _frame(r: Rect2) -> void:
	UI.rect(self, UI.CREAM, r.position - Vector2(8, 8), Vector2(r.size.x + 16, 8))
	UI.rect(self, UI.CREAM, r.position + Vector2(-8, r.size.y), Vector2(r.size.x + 16, 8))
	UI.rect(self, UI.CREAM, r.position - Vector2(8, 8), Vector2(8, r.size.y + 16))
	UI.rect(self, UI.CREAM, r.position + Vector2(r.size.x, -8), Vector2(8, r.size.y + 16))

func _build_binder() -> void:
	binder = Control.new(); binder.position = Vector2(-470, 52); binder.size = Vector2(470, 668); add_child(binder)
	var pan := PanelContainer.new(); pan.add_theme_stylebox_override("panel", UI.box(UI.PAPER, UI.INK, 4, 18)); pan.size = Vector2(470, 668); binder.add_child(pan)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); pan.add_child(v)
	var tabs := HBoxContainer.new(); tabs.add_theme_constant_override("separation", 8); v.add_child(tabs)
	var t1 := UI.btn(DB.s("rules_tab"), 26, true); t1.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tabs.add_child(t1)
	var t2 := UI.btn(DB.s("bulletin"), 26); t2.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tabs.add_child(t2)
	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(sc)
	var tab := UI.btn("", 22); tab.position = Vector2(470, 308); tab.size = Vector2(52, 230); tab.pressed.connect(_toggle_binder); binder.add_child(tab)
	if UI.arabic:
		# a rotated caption fights the mirrored binder; two short lines sit on the tab instead
		tab.text = String(DB.s("rulebook")).replace(" ", "\n")
		tab.add_theme_font_size_override("font_size", 18)
	else:
		var tl := UI.lbl(DB.s("rulebook"), 30, UI.CREAM); tl.rotation_degrees = -90; tl.position = Vector2(478, 518); binder.add_child(tl)
	rules_text = VBoxContainer.new(); rules_text.add_theme_constant_override("separation", 10); rules_text.custom_minimum_size = Vector2(420, 0); sc.add_child(rules_text)
	t1.pressed.connect(_fill_rules); t2.pressed.connect(_fill_bulletin)
	_fill_rules()

func _clear_rules() -> void:
	for c in rules_text.get_children():
		c.queue_free()

func _fill_rules() -> void:
	_clear_rules()
	rules_text.add_child(UI.lbl(DB.s("today_is") % ("\u2066" + Cal.fmt(se.today) + "\u2069"), 28, UI.RED))
	for id in shift["active"]:
		var d := DB.directive(id)
		var h := UI.lbl("%s  %s" % [d["id"], DB.t(d["name"]).to_upper()], 24, UI.NAVY2); rules_text.add_child(h)
		var l := UI.lbl(DB.t(d["rule"]), 16, UI.INK, UI.body()); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(420, 0); rules_text.add_child(l)

func _fill_bulletin() -> void:
	_clear_rules()
	rules_text.add_child(UI.lbl(DB.s("wanted_hdr"), 28, UI.RED))
	var b: Array = shift.get("bulletin", [])
	if b.is_empty():
		rules_text.add_child(UI.lbl(DB.s("no_bulletin"), 24, UI.INK))
	for n in b:
		rules_text.add_child(UI.lbl(String(n).to_upper(), 30, UI.INK))
	var banned: Array = shift.get("banned", [])
	if not banned.is_empty():
		rules_text.add_child(UI.lbl(DB.s("banned_hdr"), 28, UI.RED))
		for cat in banned:
			rules_text.add_child(UI.lbl(DB.cat(String(cat)).to_upper(), 30, UI.INK))

func _toggle_binder() -> void:
	binder_open = not binder_open
	if binder_open:
		tut_binder = true
	var t := create_tween()
	t.tween_property(binder, "position:x", 0.0 if binder_open else -470.0, 0.2).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)

func _toggle_mag() -> void:
	mag = not mag
	_style_tool(tool_mag, mag)
	for d in docs.values():
		d.set_magnifier(mag)

func _toggle_notes() -> void:
	notes = not notes
	_style_tool(tool_notes, notes)
	for d in docs.values():
		d.set_notes(notes)

func _style_tool(b: Button, on: bool) -> void:
	var base: Color = UI.RED if on else UI.NAVY2
	b.add_theme_stylebox_override("normal", UI.box(base, UI.CREAM, 3, 10))
	b.add_theme_stylebox_override("hover", UI.box(UI.CREAM, base, 3, 10))

func _next_applicant() -> void:
	if se.done():
		_finish()
		return
	var twist_ev := se.check_twist()
	if not twist_ev.is_empty():
		_twist_fx(twist_ev)
	var c := se.current()
	for d in docs.values():
		d.queue_free()
	docs.clear(); flags.clear()
	if overlay != null:
		overlay.queue_free(); overlay = null
	bag_paid = false
	tool_search.visible = (c["docs"] as Dictionary).has("bag")
	var ap: Dictionary = c["applicant"]
	asked.clear()
	_close_ask()
	portrait.set_parts(ap["portrait"])
	portrait.talk(1.2)
	bubble.text = "\"%s\"" % DB.t(ap["says"])
	patience = patience_max * se.patience_factor
	beat = 0.0
	app.sfx.play("paper")
	count_lbl.text = "%d / %d" % [se.index + 1, se.queue.size()]
	_strikes()
	clock_lbl.text = DB.s("shift_fmt") % [int(shift["id"]), "\u2066" + Cal.fmt(se.today) + "\u2069"]
	portrait.modulate.a = 1.0
	portrait.position.x = -300.0
	var t := create_tween()
	t.tween_property(portrait, "position:x", 300.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var order := ["passport", "permit"]
	if c["docs"].has("health"):
		order.append("health")
	var ws := {"passport": 150.0, "permit": 290.0, "health": 290.0}
	var xs := {"passport": 78.0, "permit": 250.0, "health": 560.0}
	if UI.arabic:
		# documents stay left-to-right by design, so Godot skips them when it
		# mirrors the desk; put them where the free space is instead
		for k in xs:
			xs[k] = 1280.0 - xs[k] - ws[k]
	var ys := {"passport": 470.0, "permit": 340.0, "health": 340.0}
	for i in order.size():
		var k: String = order[i]
		var d := DocView.new(); d.build("passport_cover" if k == "passport" else k, c, se.today, scale_t)
		d.position = Vector2(xs[k], 760.0)
		d.flag_changed.connect(_on_flag)
		d.open_requested.connect(_open_book)
		d.set_magnifier(mag); d.set_notes(notes)
		desk_layer.add_child(d); docs[k] = d
		var tw := create_tween()
		tw.tween_interval(0.25 + i * 0.12)
		tw.tween_property(d, "position:y", float(ys[k]), 0.35).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	active_ruling = true
	for b in stamp_btns:
		b.disabled = false

## Dump the applicant's bag on the desk. The first search of a bag costs
## patience; what is inside is plain to read, and flaggable like any document.
func _open_bag() -> void:
	if not active_ruling or paused:
		return
	var c := se.current()
	if not (c["docs"] as Dictionary).has("bag"):
		return
	# the bag dumps open as a tray in the window band, like the mockup's suitcase;
	# tapping SEARCH BAG again puts it away
	if docs.has("bag"):
		docs["bag"].queue_free(); docs.erase("bag")
		return
	if not bag_paid:
		bag_paid = true
		if timed:
			patience = maxf(4.0, patience - 8.0)
	app.sfx.play("paper")
	var d := DocView.new(); d.build("bag", c, se.today, scale_t)
	d.custom_minimum_size = Vector2(400, 0)
	d.position = Vector2(580, 92)  # the bag is Arabic text: it follows the mirrored desk
	d.flag_changed.connect(_on_flag)
	d.set_magnifier(mag); d.set_notes(notes)
	d.restore_flags(flags)
	desk_layer.add_child(d); docs["bag"] = d

## Open the passport booklet into its full spread (tap the cover).
func _open_book() -> void:
	if not docs.has("passport"):
		return
	var c := se.current()
	docs["passport"].queue_free()
	var d := DocView.new(); d.build("passport_book", c, se.today, scale_t)
	d.position = Vector2(620.0 if UI.arabic else 60.0, 336)
	d.flag_changed.connect(_on_flag)
	d.close_requested.connect(_close_book)
	d.set_magnifier(mag); d.set_notes(notes)
	d.restore_flags(flags)
	desk_layer.add_child(d); docs["passport"] = d
	app.sfx.play("paper")

## Close the spread back to the cover on the desk.
func _close_book() -> void:
	if not docs.has("passport"):
		return
	var c := se.current()
	docs["passport"].queue_free()
	var d := DocView.new(); d.build("passport_cover", c, se.today, scale_t)
	d.position = Vector2(1052.0 if UI.arabic else 78.0, 470)
	d.flag_changed.connect(_on_flag)
	d.open_requested.connect(_open_book)
	d.set_magnifier(mag); d.set_notes(notes)
	d.restore_flags(flags)
	desk_layer.add_child(d); docs["passport"] = d
	app.sfx.play("paper")

func _on_flag(key: String, on: bool) -> void:
	if on and not flags.has(key): flags.append(key)
	elif not on: flags.erase(key)

func _strikes() -> void:
	strikes_lbl.text = DB.s("cite_nowarn") % se.citations if se.strict else DB.s("warn_cite") % [se.warnings, Session.FREE_WARNINGS, se.citations]

## Mid-shift twist: red banner slam, shake and alarm. The queue and bulletin
## the desk shows are refreshed from the session's updated shift.
func _twist_fx(tw: Dictionary) -> void:
	shift = se.shift
	if se.tools_off.has("magnifier"):
		mag = false
		tool_mag.disabled = true
		_style_tool(tool_mag, false)
		for d in docs.values():
			d.set_magnifier(false)
	app.sfx.play("twist")
	var box := PanelContainer.new(); box.add_theme_stylebox_override("panel", UI.box(UI.RED, UI.CREAM, 5, 16))
	box.position = Vector2(340, 250); box.custom_minimum_size = Vector2(600, 0); box.pivot_offset = Vector2(300, 60)
	box.scale = Vector2(1.6, 1.6); box.modulate.a = 0.0; add_child(box)
	var v := VBoxContainer.new(); box.add_child(v)
	var l := UI.lbl(DB.t(tw["text"]), 30, UI.CREAM, UI.head(), HORIZONTAL_ALIGNMENT_CENTER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(560, 0); v.add_child(l)
	var t := create_tween().set_parallel(true)
	t.tween_property(box, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(box, "modulate:a", 1.0, 0.1)
	_shake()
	var t2 := create_tween()
	t2.tween_interval(2.2)
	t2.tween_property(box, "modulate:a", 0.0, 0.3)
	t2.tween_callback(box.queue_free)

func _on_stamp(r: String) -> void:
	if not active_ruling or paused:
		return
	if r == "admit":
		_commit("admit", "")
		return
	_pick_reason(r)

func _pick_reason(r: String) -> void:
	if overlay != null: overlay.queue_free()
	overlay = ColorRect.new(); (overlay as ColorRect).color = Color(0, 0, 0, 0.72); UI.full(overlay); add_child(overlay)
	var box := PanelContainer.new(); box.add_theme_stylebox_override("panel", UI.box(UI.PAPER, UI.INK, 4, 20)); box.position = Vector2(300, 90); box.custom_minimum_size = Vector2(680, 0); overlay.add_child(box)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); box.add_child(v)
	v.add_child(UI.lbl("%s: %s" % [DB.s(r), DB.s("pick_reason")], 36, UI.RED))
	for id in shift["active"]:
		var d := DB.directive(id)
		if d["ruling"] != r: continue
		var b := UI.btn(DB.t(d["name"]).to_upper(), 26); b.pressed.connect(func(): overlay.queue_free(); overlay = null; _commit(r, d["code"])); v.add_child(b)
	var cn := UI.btn(DB.s("cancel"), 24); cn.pressed.connect(func(): overlay.queue_free(); overlay = null); v.add_child(cn)

func _commit(r: String, code: String) -> void:
	active_ruling = false
	tut_ruled = true
	for b in stamp_btns:
		b.disabled = true
	var c := se.current()
	var res := se.rule(r, code, flags.duplicate())
	_stamp_fx(r)
	if res["penalty"] != "none":
		_slip(res["penalty"])
	_strikes()
	_react(c, r)
	var t := create_tween()
	t.tween_interval(1.9)
	t.tween_callback(_leave)

func _stamp_fx(r: String) -> void:
	app.sfx.play({"admit": "stamp", "deny": "deny", "detain": "detain"}.get(r, "walked"))
	var col := {"admit": UI.OLIVE, "deny": UI.RED, "detain": UI.NAVY3}.get(r, UI.RED) as Color
	var word := {"admit": "ADMITTED", "deny": "DENIED", "detain": "DETAINED", "walked": "WALKED OUT"}.get(r, "") as String
	var tg := UI.tag(word, 96, col, -12.0)
	tg.add_theme_stylebox_override("panel", UI.box(Color(UI.CREAM.r, UI.CREAM.g, UI.CREAM.b, 0.88), col, 8, 10))
	tg.position = Vector2(330, 440); tg.pivot_offset = Vector2(220, 60)
	tg.scale = Vector2(2.4, 2.4); tg.modulate.a = 0.0
	add_child(tg)
	var t := create_tween().set_parallel(true)
	t.tween_property(tg, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property(tg, "modulate:a", 1.0, 0.1)
	var t2 := create_tween()
	t2.tween_interval(0.14)
	t2.tween_callback(_shake)
	t2.tween_interval(0.7)
	t2.tween_callback(tg.queue_free)

func _shake() -> void:
	var t := create_tween()
	for i in 4:
		t.tween_property(self, "position", Vector2(randf_range(-6, 6), randf_range(-6, 6)), 0.025)
	t.tween_property(self, "position", Vector2.ZERO, 0.03)

func _slip(kind: String) -> void:
	app.sfx.play("citation", 1.0 if kind == "citation" else 1.35)
	var flash := ColorRect.new(); flash.color = Color(UI.RED, 0.28) if kind == "citation" else Color(0.75, 0.6, 0.2, 0.22)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE; UI.full(flash); add_child(flash)
	var tf := create_tween(); tf.tween_property(flash, "modulate:a", 0.0, 0.4); tf.tween_callback(flash.queue_free)
	var s := UI.tag("%s ISSUED" % kind.to_upper(), 34, UI.CREAM, 3.0)
	s.add_theme_stylebox_override("panel", UI.box(UI.RED, UI.CREAM, 3, 10))
	s.position = Vector2(1060, 250); add_child(s)
	var t := create_tween()
	t.tween_interval(1.1)
	t.tween_property(s, "modulate:a", 0.0, 0.3)
	t.tween_callback(s.queue_free)

func _leave() -> void:
	var t := create_tween()
	t.tween_property(portrait, "position:x", 1300.0, 0.3).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	for d in docs.values():
		t.parallel().tween_property(d, "position:y", 780.0, 0.3)
	t.tween_callback(_next_applicant)

func _process(delta: float) -> void:
	_tut_process(delta)
	if not active_ruling or paused or not timed:
		if not timed:
			bar_fill.size.x = 422.0
		return
	patience -= delta
	var k := clampf(patience / patience_max, 0.0, 1.0)
	bar_fill.size.x = 422.0 * k
	bar_fill.color = UI.OLIVE if k > 0.3 else UI.RED
	if k <= 0.3 and k > 0.0:
		beat -= delta
		if beat <= 0.0:
			beat = 0.85
			app.sfx.play("heart")
			bar_fill.color = UI.RED.lightened(0.35) if bar_fill.color == UI.RED else UI.RED
	if patience <= 0.0:
		active_ruling = false
		for b in stamp_btns: b.disabled = true
		var cw := se.current()
		var res := se.rule("walked", "", [])
		_stamp_fx("walked")
		if res["penalty"] != "none": _slip(res["penalty"])
		_strikes()
		_react(cw, "walked")
		var t := create_tween(); t.tween_interval(1.9); t.tween_callback(_leave)

func _pause() -> void:
	if overlay != null: return
	paused = true
	overlay = ColorRect.new(); (overlay as ColorRect).color = Color(0, 0, 0, 0.78); UI.full(overlay); add_child(overlay)
	var v := VBoxContainer.new(); v.position = Vector2(440, 230); v.custom_minimum_size = Vector2(400, 0); v.add_theme_constant_override("separation", 16); overlay.add_child(v)
	v.add_child(UI.lbl(DB.s("pause"), 90, UI.CREAM, UI.head(), HORIZONTAL_ALIGNMENT_CENTER))
	var r := UI.btn(DB.s("resume"), 40, true); r.pressed.connect(func(): paused = false; overlay.queue_free(); overlay = null); v.add_child(r)
	var q := UI.btn(DB.s("quit_shift"), 30); q.pressed.connect(func(): app.go("lobby")); v.add_child(q)

func _finish() -> void:
	var sm := se.summary()
	var rec: Dictionary = app.career.get("shifts", {})
	var first := not bool(rec.get(str(sm["shift"]), {}).get("done", false))
	rec[str(sm["shift"])] = {"done": true, "grade": sm["grade"], "accuracy": sm["accuracy"], "wage": sm["wage"]}
	app.career["shifts"] = rec
	if first:
		app.career["wage"] = int(app.career.get("wage", 0)) + int(sm["wage"])
		_record_marks(se.results, int(sm["shift"]))
	var home: Dictionary = {}
	if first:
		home = Home.apply(app.career, int(sm["shift"]), int(sm["wage"]))
		var entry := {"event": "home", "career_id": str(app.career.get("career_id", "")), "shift": int(sm["shift"]),
			"cost": int(home["total"]), "balance": int(home["after"])}
		Ledger.append(Store.LEDGER, entry)
		if bool(home["debt"]):
			Ledger.append(Store.LEDGER, {"event": "debt", "career_id": str(app.career.get("career_id", "")), "shift": int(sm["shift"]), "balance": int(home["after"])})
	app.save_career()
	app.go("debrief", {"summary": sm, "results": se.results, "shift": int(sm["shift"]), "first": first, "home": home})

## Honest people you hurt come back as consequences at the next briefing.
func _record_marks(results: Array, shift_id: int) -> void:
	var marks: Array = app.career.get("marks", [])
	for r in results:
		if bool(r["correct"]):
			continue
		var honest := String(r["expected"]) == "admit"
		var cruel := String(r["ruling"]) == "detain" and String(r["expected"]) != "detain"
		if (honest and String(r["ruling"]) == "deny") or cruel:
			marks.append({"shift": shift_id, "name": String(r["name"]), "ruling": String(r["ruling"])})
	if not marks.is_empty():
		app.career["marks"] = marks
		for r in results:
			if not bool(r["correct"]) and (String(r["expected"]) == "admit" or String(r["ruling"]) == "detain"):
				Ledger.append(Store.LEDGER, {"event": "mark", "career_id": str(app.career.get("career_id", "")),
					"shift": shift_id, "name": String(r["name"]), "ruling": String(r["ruling"])})

# --- the tutorial, shift 1 only, first time ----------------------------------
var tut: Control
var tut_lbl: Label
var tut_step := -1
var tut_t := 0.0
var tut_binder := false
var tut_ruled := false

func _tut_start() -> void:
	if tut != null:
		return
	tut_step = 0
	tut_t = 0.0
	tut = PanelContainer.new()
	tut.add_theme_stylebox_override("panel", UI.box(UI.RED, UI.CREAM, 3, 12))
	tut.position = Vector2(556, 186)
	tut.custom_minimum_size = Vector2(470, 0)
	tut.z_index = 40
	add_child(tut)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); tut.add_child(v)
	var h := UI.lbl(DB.s("first_day"), 18, UI.CREAM, UI.head()); v.add_child(h)
	tut_lbl = UI.lbl(_tut_text(), 19, UI.CREAM, UI.body()); tut_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; tut_lbl.custom_minimum_size = Vector2(430, 0); v.add_child(tut_lbl)

func _tut_text() -> String:
	return DB.t(DB.json("tutorial")[tut_step]["text"])

func _tut_advance() -> void:
	var steps: Array = DB.json("tutorial")
	tut_step += 1
	tut_t = 0.0
	if tut_step >= steps.size():
		tut.queue_free()
		tut = null
		tut_step = -1
		app.career["tutorial"] = true
		app.save_career()
		return
	tut_lbl.text = _tut_text()

func _tut_process(delta: float) -> void:
	if tut == null or tut_step < 0:
		return
	var st: Dictionary = DB.json("tutorial")[tut_step]
	match String(st["on"]):
		"binder":
			if tut_binder:
				_tut_advance()
		"time":
			tut_t += delta
			if tut_t >= float(st["t"]):
				_tut_advance()
		"ruling":
			if tut_ruled:
				_tut_advance()

# --- talking to the applicant -------------------------------------------------

func _toggle_ask() -> void:
	if not active_ruling or paused:
		return
	if q_menu != null:
		_close_ask()
		return
	q_menu = PanelContainer.new()
	q_menu.add_theme_stylebox_override("panel", UI.box(UI.PAPER, UI.INK, 3, 12))
	q_menu.position = Vector2(846, 470); q_menu.custom_minimum_size = Vector2(206, 0)
	add_child(q_menu)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); q_menu.add_child(v)
	for q in Dialogue.questions():
		var qid := String(q["id"])
		var b := UI.btn(DB.t(q["label"]), 18)
		b.custom_minimum_size = Vector2(190, 42)
		b.disabled = asked.has(qid)
		b.pressed.connect(_ask.bind(qid))
		v.add_child(b)
	_style_tool(tool_ask, true)

func _close_ask() -> void:
	if q_menu != null:
		q_menu.queue_free()
		q_menu = null
	if tool_ask != null:
		_style_tool(tool_ask, false)

func _ask(qid: String) -> void:
	if not active_ruling or paused:
		return
	var c := se.current()
	var res := Dialogue.answer(c, qid)
	asked.append(qid)
	_close_ask()
	bubble.text = "\"%s\"" % res["text"]
	portrait.set_mood(String(res["mood"]))
	portrait.talk(1.4)
	# talking costs the clerk time
	if timed:
		patience = maxf(4.0, patience - 5.0)

func _react(c: Dictionary, ruling: String) -> void:
	var r := Dialogue.reaction(c, ruling)
	var t := create_tween()
	t.tween_interval(0.55)
	t.tween_callback(func():
		bubble.text = "\"%s\"" % r["text"]
		portrait.set_mood(String(r["mood"]))
		portrait.talk(1.6))
