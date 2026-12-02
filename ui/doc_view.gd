class_name DocView
extends PanelContainer
## A document on the desk. Drag it around. In Notes mode, tap a row to mark it.
signal flag_changed(key: String, on: bool)
signal open_requested
signal close_requested
var kind := ""
var rows: Dictionary = {}      # key -> PanelContainer
var vals: Dictionary = {}      # key -> Label
var tiny: Array = []
var flagged: Dictionary = {}
var notes_mode := false
var _drag := false
var _moved := false
var _scale := 1.0

func build(k: String, c: Dictionary, today: int, text_scale: float) -> void:
	kind = "passport" if k.begins_with("passport_") else k
	_scale = text_scale
	mouse_filter = Control.MOUSE_FILTER_STOP
	# documents are foreign papers: they stay left-to-right; the bag note follows the game's language
	layout_direction = Control.LAYOUT_DIRECTION_INHERITED if k == "bag" else Control.LAYOUT_DIRECTION_LTR
	var d: Dictionary = c["docs"]["passport" if k.begins_with("passport_") else k]
	add_theme_stylebox_override("panel", UI.box(UI.PAPER, UI.INK, 3, 14))
	custom_minimum_size = Vector2(290, 0)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 3); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(v)
	match k:
		"passport_cover":
			# the closed booklet on the desk; tap it to open the spread
			add_theme_stylebox_override("panel", UI.box(UI.NAVY2, UI.PAPER, 2, 10))
			custom_minimum_size = Vector2(150, 196)
			v.alignment = BoxContainer.ALIGNMENT_CENTER
			var nat_c: String = d["nation"]
			var nation_c: String = String(DB.json("world")["nations"][nat_c]["adj"]).to_upper()
			var t1 := UI.lbl(nation_c, int(17 * text_scale), UI.PAPER); t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t1)
			var t2 := UI.lbl("PASSPORT", int(26 * text_scale), UI.PAPER); t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t2)
			var em := ColorRect.new(); em.color = UI.RED; em.custom_minimum_size = Vector2(34, 34); em.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var ec := CenterContainer.new(); ec.mouse_filter = Control.MOUSE_FILTER_IGNORE; ec.add_child(em); v.add_child(ec)
			var t3 := UI.lbl(String(d["number"]), int(11 * text_scale), UI.PAPER, UI.body()); t3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t3)
		"passport_book":
			# the open spread: data page left, machine lines and visa stamps right
			custom_minimum_size = Vector2(600, 308)
			var close := UI.btn(DB.s("close"), int(14 * text_scale))
			close.pressed.connect(func() -> void: close_requested.emit())
			var top := HBoxContainer.new(); top.mouse_filter = Control.MOUSE_FILTER_IGNORE; top.alignment = BoxContainer.ALIGNMENT_END; top.add_child(close); v.add_child(top)
			var spread := HBoxContainer.new(); spread.add_theme_constant_override("separation", 10); spread.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(spread)
			var left := VBoxContainer.new(); left.add_theme_constant_override("separation", 2); left.mouse_filter = Control.MOUSE_FILTER_IGNORE; left.size_flags_horizontal = Control.SIZE_EXPAND_FILL; spread.add_child(left)
			var nat_b: String = d["nation"]
			var nation_b: String = String(DB.json("world")["nations"][nat_b]["adj"]).to_upper()
			left.add_child(UI.lbl("%s  PASSPORT" % nation_b, int(17 * text_scale), UI.NAVY2))
			var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 8); hb.mouse_filter = Control.MOUSE_FILTER_IGNORE; left.add_child(hb)
			var phb := Portrait.new(); phb.custom_minimum_size = Vector2(74, 90); phb.set_parts(d["photo"], true); phb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var pfb := PanelContainer.new(); pfb.add_theme_stylebox_override("panel", UI.box(Color("cfc9a8"), UI.INK, 2, 2)); pfb.mouse_filter = Control.MOUSE_FILTER_IGNORE; pfb.add_child(phb); hb.add_child(pfb)
			var fv := VBoxContainer.new(); fv.add_theme_constant_override("separation", 1); fv.mouse_filter = Control.MOUSE_FILTER_IGNORE; fv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hb.add_child(fv)
			_row(fv, "photo", "PHOTO", "◄", false)
			_row(fv, "nationality", "NATION", nation_b, false)
			_row(fv, "sex", "SEX", String(d.get("sex", "-")), false)
			_row(fv, "number", "No.", d["number"], false)
			_row(left, "surname", "SURNAME", String(d.get("surname", "")).to_upper(), false)
			_row(left, "given", "GIVEN", String(d.get("given", "")).to_upper(), false)
			_row(left, "dob", "BORN", Cal.fmt(int(d["dob"])), false)
			_row(left, "pob", "PLACE", String(d.get("pob", "-")).to_upper(), false)
			_row(left, "issued", "ISSUED", Cal.fmt(int(d.get("issued", 0))), false)
			_row(left, "expiry", "EXPIRES", Cal.fmt(int(d["expiry"])), false)
			_row(left, "authority", "BY", String(d.get("authority", "-")), true)
			var div := ColorRect.new(); div.color = UI.OLIVE_D; div.custom_minimum_size = Vector2(2, 0); div.mouse_filter = Control.MOUSE_FILTER_IGNORE; spread.add_child(div)
			var right := VBoxContainer.new(); right.add_theme_constant_override("separation", 4); right.mouse_filter = Control.MOUSE_FILTER_IGNORE; right.size_flags_horizontal = Control.SIZE_EXPAND_FILL; spread.add_child(right)
			right.add_child(UI.lbl("MACHINE LINES", int(14 * text_scale), UI.OLIVE_D, UI.body()))
			_row(right, "mrz", "MRZ", "\n".join(d.get("mrz", [])), true)
			right.add_child(UI.lbl("VISA STAMPS", int(14 * text_scale), UI.OLIVE_D, UI.body()))
			var sp := PanelContainer.new(); sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sp.add_theme_stylebox_override("panel", UI.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 2))
			var sv := VBoxContainer.new(); sv.add_theme_constant_override("separation", 4); sv.mouse_filter = Control.MOUSE_FILTER_IGNORE; sp.add_child(sv)
			var stamps: Array = d.get("stamps", [])
			if stamps.is_empty():
				sv.add_child(UI.lbl("no visas", int(13 * text_scale), UI.OLIVE_D, UI.body()))
			var si := 0
			for s in stamps:
				var txt := ""
				if s["kind"] == "labor":
					txt = "LABOR VISA  %s" % Cal.fmt(int(s["day"]))
				else:
					txt = "ENTRY %s  %s" % [String(DB.json("world")["nations"][s["nation"]]["prefix"]), Cal.fmt(int(s["day"]))]
				var sl := UI.lbl(txt, int(12 * text_scale), UI.RED, UI.body())
				sl.rotation_degrees = float((si * 7) % 13 - 6)
				var sf := PanelContainer.new(); sf.add_theme_stylebox_override("panel", UI.box(Color(0, 0, 0, 0), Color(UI.RED.r, UI.RED.g, UI.RED.b, 0.65), 2, 4)); sf.mouse_filter = Control.MOUSE_FILTER_IGNORE
				sf.add_child(sl); sv.add_child(sf); si += 1
			right.add_child(sp)
			rows[kind_key("stamps")] = sp
			vals[kind_key("stamps")] = UI.lbl("", 1)  # placeholder; the row flags as one
		"passport":
			var nat: String = d["nation"]
			var nation_name: String = String(DB.json("world")["nations"][nat]["adj"]).to_upper()
			var hdr := UI.lbl("%s  PASSPORT" % nation_name, int(30 * text_scale), UI.NAVY2); v.add_child(hdr)
			var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(h)
			var ph := Portrait.new(); ph.custom_minimum_size = Vector2(84, 100); ph.set_parts(d["photo"], true); ph.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var pf := PanelContainer.new(); pf.add_theme_stylebox_override("panel", UI.box(Color("cfc9a8"), UI.INK, 2, 2)); pf.mouse_filter = Control.MOUSE_FILTER_IGNORE; pf.add_child(ph); h.add_child(pf)
			var fv := VBoxContainer.new(); fv.mouse_filter = Control.MOUSE_FILTER_IGNORE; fv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(fv)
			_row(fv, "photo", "PHOTO", "◄", false)
			_row(fv, "nationality", "NATION", nation_name, false)
			_row(v, "name", "NAME", String(d["name"]).to_upper(), false)
			_row(v, "dob", "BORN", Cal.fmt(int(d["dob"])), false)
			_row(v, "number", "No.", d["number"], false)
			_row(v, "expiry", "EXPIRES", Cal.fmt(int(d["expiry"])), false)
		"permit":
			v.add_child(UI.lbl("ENTRY PERMIT", int(32 * text_scale), UI.RED))
			_row(v, "name", "NAME", String(d["name"]).to_upper(), false)
			_row(v, "purpose", "PURPOSE", String(d["purpose"]).to_upper(), false)
			_row(v, "valid_from", "FROM", Cal.fmt(int(d["valid_from"])), false)
			_row(v, "valid_until", "UNTIL", Cal.fmt(int(d["valid_until"])), false)
			_row(v, "duration", "DAYS", str(d["duration"]), false)
			_row(v, "passport_no", "PASSPORT", d["passport_no"], true)
		"bag":
			v.add_child(UI.lbl(DB.s("doc_bag"), int(30 * text_scale), UI.NAVY2))
			var items_text := ""
			for it in d["items"]:
				items_text += "- %s\n" % DB.item(String(it))
			_row(v, "items", DB.s("doc_items"), items_text.strip_edges(), false)
			var dec: Array = d["declares"]
			var tag := DB.s("nothing")
			if not dec.is_empty():
				tag = ", ".join(dec.map(func(x): return DB.item(String(x)).to_upper()))
			_row(v, "declares", DB.s("doc_tag"), tag, false)
		"health":
			v.add_child(UI.lbl("HEALTH SLIP", int(32 * text_scale), UI.OLIVE_D))
			_row(v, "name", "NAME", String(d["name"]).to_upper(), false)
			_row(v, "date", "DATED", Cal.fmt(int(d["date"])), false)
			_row(v, "result", "RESULT", "CLEAR", false)

func _row(parent: Control, key: String, label: String, value: String, is_tiny: bool) -> void:
	var p := PanelContainer.new(); p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UI.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 2))
	var h := HBoxContainer.new(); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(h)
	var l := UI.lbl(label, int(13 * _scale), UI.OLIVE_D, UI.body()); l.custom_minimum_size = Vector2(int(66 * _scale), 0); h.add_child(l)
	var vl := UI.lbl(value, int(10 if is_tiny else 17 * _scale), UI.INK, UI.bold()); vl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; vl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; h.add_child(vl)
	parent.add_child(p)
	rows[kind_key(key)] = p
	vals[kind_key(key)] = vl
	if is_tiny:
		tiny.append(kind_key(key))

func kind_key(k: String) -> String:
	return "%s.%s" % [kind, k]

func set_magnifier(on: bool) -> void:
	for k in tiny:
		var l: Label = vals[k]
		l.add_theme_font_size_override("font_size", int((19 if on else 10) * (_scale if on else 1.0)))
		l.add_theme_color_override("font_color", UI.RED if on else UI.INK)

func set_notes(on: bool) -> void:
	notes_mode = on

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_drag = true; _moved = false
			get_parent().move_child(self, -1)
		else:
			if _drag and not _moved:
				if notes_mode:
					_tap(e.position)
				elif kind == "passport" and rows.is_empty():
					open_requested.emit()
			_drag = false
	elif e is InputEventMouseMotion and _drag:
		if e.relative.length() > 0.0:
			_moved = true
		position += e.relative

func _tap(p: Vector2) -> void:
	var g := get_global_transform() * p
	for k in rows.keys():
		var r: Control = rows[k]
		if r.get_global_rect().has_point(g):
			toggle(k)
			return

## Re-mark rows the player had flagged before this view was rebuilt
## (the passport swaps between cover and spread; flags live on the desk).
func restore_flags(list: Array) -> void:
	for k in list:
		if rows.has(k) and not flagged.has(k):
			flagged[k] = true
			(rows[k] as PanelContainer).add_theme_stylebox_override("panel", UI.box(Color(UI.RED.r, UI.RED.g, UI.RED.b, 0.28), UI.RED, 2, 2))

func toggle(k: String) -> void:
	var on := not flagged.has(k)
	if on:
		flagged[k] = true
		(rows[k] as PanelContainer).add_theme_stylebox_override("panel", UI.box(Color(UI.RED.r, UI.RED.g, UI.RED.b, 0.28), UI.RED, 2, 2))
	else:
		flagged.erase(k)
		(rows[k] as PanelContainer).add_theme_stylebox_override("panel", UI.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 2))
	flag_changed.emit(k, on)
