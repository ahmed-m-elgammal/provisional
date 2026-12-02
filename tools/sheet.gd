extends SceneTree
## Portrait contact sheets: xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/sheet.gd
## Writes build/sheets/*.png (gitignored) so the art can be judged as a set, not one face at a time.

func _initialize() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	root.size = Vector2i(1280, 720)
	_run()

func _sheet(name: String, build: Callable) -> void:
	var page := Control.new(); page.size = Vector2(1280, 720)
	root.add_child(page)
	var bg := Poster.new(); bg.style = "plain"; bg.size = Vector2(1280, 720); page.add_child(bg)
	build.call(page)
	await process_frame
	await create_timer(0.4).timeout
	root.get_texture().get_image().save_png("res://build/sheets/%s.png" % name)
	print("saved ", name)
	page.queue_free()
	await process_frame

func _face(parent: Control, pos: Vector2, sz: Vector2, p: Dictionary) -> Portrait:
	var ph := Portrait.new(); ph.position = pos; ph.size = sz; ph.set_parts(p); parent.add_child(ph)
	return ph

func _label(parent: Control, pos: Vector2, sz: Vector2, text: String, size: int = 18, col: Color = UI.CREAM) -> void:
	var l := UI.lbl(text, size, col, UI.head()); l.position = pos; l.size = sz; parent.add_child(l)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/sheets"))
	var base := {"face": 3, "hair": 6, "glasses": 2, "body": 4, "hat": 1, "eyes": 2, "brows": 1, "skin": 1, "hair_col": 0, "age": 1}

	# 1. one person, five moods
	await _sheet("moods", func(page: Control):
		_label(page, Vector2(30, 18), Vector2(1200, 60), "ONE PERSON, FIVE MOODS", 46)
		_label(page, Vector2(30, 76), Vector2(1200, 30), "same parts, only the mood slot changes", 22, UI.OLIVE)
		var notes := {"neutral": "flat mouth, level brows", "worried": "brows up and in, small pupils", "scared": "wide eyes, open mouth, sweat", "sad": "lids down, mouth down, tear", "happy": "eyes closed, mouth up"}
		for i in Look.MOODS.size():
			var m: String = Look.MOODS[i]
			var p: Dictionary = base.duplicate(); p["mood"] = m
			var x := 40.0 + i * 244.0
			_face(page, Vector2(x, 150), Vector2(220, 264), p)
			_label(page, Vector2(x, 118), Vector2(220, 30), m.to_upper(), 28, UI.CREAM)
			_label(page, Vector2(x, 424), Vector2(228, 60), notes[m], 17, UI.OLIVE)
	)

	# 2. twenty random looks, drawn from the 10^4 index
	await _sheet("looks", func(page: Control):
		_label(page, Vector2(24, 10), Vector2(1200, 40), "TWENTY RANDOM LOOKS FROM THE INDEX", 38)
		var rng := RandomNumberGenerator.new(); rng.seed = 20261202
		for i in 20:
			var p: Dictionary = Look.decode(rng.randi() % Look.TOTAL)
			p["hat"] = rng.randi_range(-1, 3)
			p["eyes"] = rng.randi_range(0, 2)
			p["brows"] = rng.randi_range(0, 2)
			p["skin"] = rng.randi_range(0, 3)
			p["hair_col"] = rng.randi_range(0, 3)
			p["age"] = rng.randi_range(0, 2)
			p["mood"] = Look.MOODS[rng.randi_range(0, 4)]
			var col := i % 10
			var row := i / 10
			var x := 24.0 + col * 124.0
			var y := 76.0 + row * 316.0
			_face(page, Vector2(x, y), Vector2(112, 134), p)
			_label(page, Vector2(x, y + 138), Vector2(112, 24), "%d" % Look.encode(int(p["face"]), int(p["hair"]), int(p["glasses"]), int(p["body"])), 18, UI.OLIVE)
	)

	# 1b. closeups, to judge the drawing itself
	await _sheet("closeup", func(page: Control):
		for i in 2:
			var p: Dictionary = base.duplicate()
			p["mood"] = ["neutral", "scared"][i]
			_face(page, Vector2(60 + i * 560, 40), Vector2(460, 552), p)
			_label(page, Vector2(60 + i * 560, 600), Vector2(460, 40), String(p["mood"]).to_upper(), 34)
	)

	# 3. the slot sheets: every face, hair, glasses and body option
	await _sheet("parts", func(page: Control):
		_label(page, Vector2(20, 6), Vector2(1200, 40), "SLOT SHEETS  ·  THE PARTS THE INDEX PICKS FROM", 36)
		var rows := [["FACE", "face"], ["HAIR", "hair"], ["GLASSES", "glasses"], ["BODY", "body"]]
		for r in 4:
			var key: String = rows[r][1]
			var y := 56.0 + r * 166.0
			_label(page, Vector2(6, y + 46), Vector2(84, 26), String(rows[r][0]), 20, UI.RED)
			for i in 10:
				var p: Dictionary = base.duplicate()
				p[key] = i
				p["mood"] = "neutral"
				var x := 86.0 + i * 118.0
				_face(page, Vector2(x, y), Vector2(112, 140), p)
				_label(page, Vector2(x + 2, y + 142), Vector2(60, 20), "%d" % i, 16, UI.OLIVE)
	)
	quit()
