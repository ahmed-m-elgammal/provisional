extends Control
var app: Node

func setup(a: Node, _args: Dictionary) -> void:
	app = a
	UI.full(self)
	UI.rtl(self)
	var bg := Poster.new(); bg.style = "plain"; UI.full(bg); add_child(bg)
	UI.rect(self, UI.OLIVE_D, Vector2(0, 0), Vector2(1280, 110))
	var t := UI.lbl(DB.s("settings"), 76, UI.CREAM); t.position = Vector2(70, 14); add_child(t)
	UI.rect(self, UI.RED, Vector2(70, 100), Vector2(220, 8))
	var v := VBoxContainer.new(); v.position = Vector2(70, 150); v.size = Vector2(1140, 400); v.add_theme_constant_override("separation", 26); add_child(v)
	v.add_child(_row("set_timer", ["timer_normal", "timer_relaxed", "timer_off"], int(app.settings["timer"]), func(i): app.settings["timer"] = i; Store.save_settings(app.settings)))
	v.add_child(_row("set_text", ["size_n", "size_l", "size_xl"], int(app.settings["text"]), func(i): app.settings["text"] = i; Store.save_settings(app.settings)))
	v.add_child(_row("set_grain", ["on", "off"], 0 if app.settings["grain"] else 1, func(i): app.settings["grain"] = (i == 0); Store.save_settings(app.settings); app.apply_settings()))
	v.add_child(_row("set_sfx", ["on", "off"], 0 if app.settings.get("sfx", true) else 1, func(i): app.settings["sfx"] = (i == 0); Store.save_settings(app.settings); app.apply_settings()))
	v.add_child(_row("set_lang", ["lang_en", "lang_ar"], 0 if str(app.settings.get("lang", "en")) == "en" else 1, func(i): app.settings["lang"] = "en" if i == 0 else "ar"; Store.save_settings(app.settings); app.apply_settings(); app.go("settings", {}, true)))
	if Store.has_career():
		var e := UI.btn(DB.s("set_reset"), 28); e.custom_minimum_size = Vector2(320, 0); e.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		e.pressed.connect(func(): Store.erase_career(); app.career = {}; e.disabled = true; e.text = "ERASED")
		v.add_child(e)
	var b := UI.btn(DB.s("back"), 36, true); b.position = Vector2(70, 620); b.size = Vector2(240, 64); b.pressed.connect(func(): app.go("lobby")); add_child(b)

func _row(key: String, opts: Array, cur: int, cb: Callable) -> Control:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14)
	var l := UI.lbl(DB.s(key), 34, UI.CREAM); l.custom_minimum_size = Vector2(420, 0); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; h.add_child(l)
	var btns: Array = []
	for i in opts.size():
		var b := UI.btn(DB.s(opts[i]), 30, i == cur); b.custom_minimum_size = Vector2(190, 0)
		btns.append(b); h.add_child(b)
	for i in btns.size():
		btns[i].pressed.connect(func():
			for j in btns.size():
				var on: bool = (j == i)
				var base := UI.RED if on else UI.NAVY2
				btns[j].add_theme_stylebox_override("normal", UI.box(base, UI.CREAM, 3, 10))
				btns[j].add_theme_stylebox_override("hover", UI.box(UI.CREAM, base, 3, 10))
			cb.call(i))
	return h
