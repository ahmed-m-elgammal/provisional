extends Control
var app: Node

func setup(a: Node, _args: Dictionary) -> void:
	app = a
	UI.full(self)
	var bg := Poster.new(); bg.style = "ending"; bg.sun_col = UI.OLIVE; UI.full(bg); add_child(bg)
	var t := UI.lbl(DB.s("ending_title"), 150, UI.CREAM, UI.head(), HORIZONTAL_ALIGNMENT_CENTER); t.position = Vector2(0, 110); t.size = Vector2(1280, 170); add_child(t)
	UI.rect(self, UI.RED, Vector2(340, 280), Vector2(600, 10))
	var s := UI.lbl(DB.s("ending_sub"), 34, UI.CREAM, UI.bold(), HORIZONTAL_ALIGNMENT_CENTER); s.position = Vector2(0, 306); s.size = Vector2(1280, 50); add_child(s)
	var shifts: Dictionary = app.career.get("shifts", {})
	var sum := ""
	for i in [1, 2, 3]:
		sum += "SHIFT %d: %s   " % [i, str(shifts.get(str(i), {}).get("grade", "-"))]
	var r := UI.lbl(sum, 38, UI.CREAM, UI.head(), HORIZONTAL_ALIGNMENT_CENTER); r.position = Vector2(0, 380); r.size = Vector2(1280, 50); add_child(r)
	var w := UI.lbl("YEAR ONE CONTINUES. THE MINISTRY HAS NOTICED YOU.", 22, UI.CREAM.darkened(0.2), UI.body(), HORIZONTAL_ALIGNMENT_CENTER); w.position = Vector2(0, 440); w.size = Vector2(1280, 30); add_child(w)
	var b := UI.btn("BACK TO CAREER", 40, true); b.position = Vector2(470, 520); b.size = Vector2(340, 70); b.pressed.connect(func(): app.go("career")); add_child(b)
