class_name DocView
extends PanelContainer
## A document on the desk. Drag it around. In Notes mode, tap a row to mark it.
signal flag_changed(key: String, on: bool)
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
	kind = k
	_scale = text_scale
	mouse_filter = Control.MOUSE_FILTER_STOP
	var d: Dictionary = c["docs"][k]
	add_theme_stylebox_override("panel", UI.box(UI.PAPER, UI.INK, 3, 14))
	custom_minimum_size = Vector2(290, 0)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 3); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(v)
	match k:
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
			v.add_child(UI.lbl("CANVAS BAG", int(30 * text_scale), UI.NAVY2))
			var items_text := ""
			for it in d["items"]:
				items_text += "- %s\n" % String(it)
			_row(v, "items", "ITEMS", items_text.strip_edges(), false)
			var dec: Array = d["declares"]
			var tag := "NOTHING"
			if not dec.is_empty():
				tag = ", ".join(dec).to_upper()
			_row(v, "declares", "TAG SAYS", tag, false)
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
	var vl := UI.lbl(value, int(10 if is_tiny else 17 * _scale), UI.INK, UI.bold()); h.add_child(vl)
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
			if _drag and not _moved and notes_mode:
				_tap(e.position)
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

func toggle(k: String) -> void:
	var on := not flagged.has(k)
	if on:
		flagged[k] = true
		(rows[k] as PanelContainer).add_theme_stylebox_override("panel", UI.box(Color(UI.RED.r, UI.RED.g, UI.RED.b, 0.28), UI.RED, 2, 2))
	else:
		flagged.erase(k)
		(rows[k] as PanelContainer).add_theme_stylebox_override("panel", UI.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 2))
	flag_changed.emit(k, on)
