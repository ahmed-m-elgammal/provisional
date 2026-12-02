extends Control
var app: Node

func setup(a: Node, _args: Dictionary) -> void:
	app = a
	UI.full(self)
	UI.rtl(self)
	var bg := Poster.new(); bg.style = "ending"; bg.sun_col = UI.OLIVE; UI.full(bg); add_child(bg)
	var t := UI.lbl(DB.s("ending_title"), 96 if UI.arabic else 150, UI.CREAM, UI.head(), HORIZONTAL_ALIGNMENT_CENTER); t.position = Vector2(0, 110); t.size = Vector2(1280, 170); add_child(t)
	UI.rect(self, UI.RED, Vector2(340, 280), Vector2(600, 10))
	var s := UI.lbl(DB.s("ending_sub"), 34, UI.CREAM, UI.bold(), HORIZONTAL_ALIGNMENT_CENTER); s.position = Vector2(0, 306); s.size = Vector2(1280, 50); add_child(s)
	var shifts: Dictionary = app.career.get("shifts", {})
	var total := ShiftGen.total()
	var half := int(ceil(float(total) / 2.0))
	for row in 2:
		var sum := ""
		for i in range(row * half + 1, mini((row + 1) * half, total) + 1):
			sum += "%d:%s   " % [i, str(shifts.get(str(i), {}).get("grade", "-"))]
		var r := UI.lbl(sum.strip_edges(), 34, UI.CREAM, UI.head(), HORIZONTAL_ALIGNMENT_CENTER)
		r.position = Vector2(0, 372 + row * 44); r.size = Vector2(1280, 42); add_child(r)
	var acc_sum := 0.0
	var acc_n := 0
	for k in shifts:
		var e: Dictionary = shifts[k]
		if bool(e.get("done", false)):
			acc_sum += float(e.get("accuracy", 0.0)); acc_n += 1
	var acc_avg: float = acc_sum / maxf(1.0, float(acc_n))
	var line := DB.s("ending_mid")
	if acc_avg >= 85.0: line = DB.s("ending_good")
	elif acc_avg < 60.0: line = DB.s("ending_bad")
	var w := UI.lbl(line, 22, UI.CREAM.darkened(0.2), UI.body(), HORIZONTAL_ALIGNMENT_CENTER); w.position = Vector2(0, 470); w.size = Vector2(1280, 30); add_child(w)
	var b := UI.btn(DB.s("back_to_career"), 40, true); b.position = Vector2(470, 520); b.size = Vector2(340, 70); b.pressed.connect(func(): app.go("career")); add_child(b)
