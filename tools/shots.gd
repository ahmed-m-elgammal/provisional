extends SceneTree
## Screenshots of every screen: xvfb-run godot --path . --rendering-driver opengl3 -s tools/shots.gd
var main: Node
func _initialize() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	root.size = Vector2i(1280, 720)
	_run()

func snap(name: String) -> void:
	await process_frame
	await create_timer(0.5).timeout
	root.get_texture().get_image().save_png("res://build/shots/%s.png" % name)
	print("saved ", name)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/shots"))
	Store.erase_career()
	main = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await snap("01_lobby")
	main.career = Store.new_career()
	await main.go("settings", {}, true); await snap("02_settings")
	await main.go("career", {}, true); await snap("03_career")
	await main.go("briefing", {"shift": 1}, true); await snap("04_briefing")
	await main.go("desk", {"shift": 1}, true)
	await create_timer(1.0).timeout
	await snap("05_desk")
	var d = main.screen
	# the passport booklet: cover on the desk, tap to open the spread
	d._open_book(); await create_timer(0.4).timeout; await snap("05d_passport_book")
	d._toggle_mag(); await create_timer(0.3).timeout; await snap("05e_passport_mrz"); d._toggle_mag()
	d._close_book(); await create_timer(0.3).timeout
	d._toggle_ask(); await create_timer(0.3).timeout; await snap("05b_desk_questions")
	d._ask("why"); await create_timer(0.3).timeout; await snap("05c_desk_answer")
	d._toggle_binder(); await create_timer(0.4).timeout; await snap("06_desk_rulebook")
	d._toggle_binder(); d._toggle_mag(); await create_timer(0.4).timeout; await snap("07_desk_magnifier")
	d._pick_reason("deny"); await snap("08_desk_reason")
	d.overlay.queue_free(); d.overlay = null
	# notes mode: tap the permit's passport number and the passport expiry
	d._toggle_notes()
	var pm = d.docs["permit"]
	for key in ["permit.valid_until", "permit.passport_no"]:
		var r: Control = pm.rows[key]
		var gp := r.get_global_rect().get_center()
		var press := InputEventMouseButton.new(); press.button_index = MOUSE_BUTTON_LEFT; press.pressed = true; press.position = pm.get_global_transform().affine_inverse() * gp
		pm._gui_input(press)
		var rel := InputEventMouseButton.new(); rel.button_index = MOUSE_BUTTON_LEFT; rel.pressed = false; rel.position = press.position
		pm._gui_input(rel)
	print("flags: ", d.flags)
	await snap("08b_desk_notes")
	d._toggle_notes()
	d._commit("deny", "PASSPORT_EXPIRED")
	await create_timer(0.2).timeout
	await snap("09_desk_stamp")
	await create_timer(0.7).timeout
	await snap("09b_desk_reaction")
	# a frightened applicant, asked to declare
	var sidx := -1
	for k in d.se.queue.size():
		if String(d.se.queue[k]["mood"]) == "scared":
			sidx = k; break
	if sidx < 0:
		var k2 := 0
		while k2 < 400:
			var c2: Dictionary = Gen.make_case(88000 + k2, d.shift, 0)
			if String(c2["mood"]) == "scared":
				d.se.queue[0] = c2; sidx = 0; break
			k2 += 1
	if sidx >= 0:
		d.se.index = sidx
		d._next_applicant()
		await create_timer(1.0).timeout
		d._toggle_ask(); await create_timer(0.3).timeout
		d._ask("declare"); await create_timer(0.4).timeout
		await snap("09c_desk_scared")
	var i := 0
	while not d.se.done():
		await create_timer(1.4).timeout
		if d.se.done() or not d.active_ruling: continue
		var e: Dictionary = d.se.expected()
		if i % 3 == 1: d._commit("admit", "")
		else: d._commit(e["ruling"], e["code"])
		i += 1
	await create_timer(3.0).timeout
	await snap("10_debrief")
	await main.go("ending", {}, true); await snap("11_ending")
	# Lena's return in shift 3, and the ledger memory card in its debrief
	await main.go("desk", {"shift": 3}, true)
	await create_timer(0.5).timeout
	var d3 = main.screen
	for k in 6:
		d3.se.rule("admit")
	d3.se.index = 6
	d3._next_applicant()
	await create_timer(1.3).timeout
	await snap("12_desk_lena")
	var res_all: Array = []
	var s3 := Session.new(3, int(main.career["seed"]), str(main.career["career_id"]))
	while not s3.done():
		var ex := s3.expected()
		s3.rule(ex["ruling"], ex["code"])
	await main.go("debrief", {"summary": s3.summary(), "results": s3.results, "shift": 3, "first": false}, true)
	await snap("13_debrief_memory")
	# consequences in the next briefing, from an honest person detained earlier
	main.career["marks"] = [{"shift": 1, "name": "Ivo Gruber", "ruling": "detain"}, {"shift": 2, "name": "Pavel Drask", "ruling": "deny"}]
	main.career["marks_shown"] = 0
	main.save_career()
	await main.go("briefing", {"shift": 3}, true)
	await snap("14_briefing_consequences")
	# shift 8's briefing announces the banned-articles notice
	await main.go("briefing", {"shift": 8}, true)
	await snap("20_briefing_banned")
	# the bag search, new from shift 6: ask about the tag, then dump the bag on the desk
	await main.go("desk", {"shift": 6}, true)
	await create_timer(1.2).timeout
	var d6 = main.screen
	var bidx := -1
	for k in d6.se.queue.size():
		var cd: Dictionary = d6.se.queue[k]
		if (cd["docs"] as Dictionary).has("bag") and (Evaluator._bag_has(cd, "weapons") or Evaluator._bag_has(cd, "papers")):
			bidx = k
			break
	if bidx < 0:
		# no contraband in this queue: inject a fair weapon case for the picture
		var k2 := 0
		while k2 < 400:
			var c2: Dictionary = Gen.make_case(66000 + k2, d6.shift, 0)
			if (c2["docs"] as Dictionary).has("bag") and Evaluator._bag_has(c2, "weapons") and Validator.check(c2, d6.shift).is_empty():
				d6.se.queue[0] = c2
				bidx = 0
				break
			k2 += 1
	if bidx < 0:
		bidx = 0
	d6.se.index = bidx
	d6._next_applicant()
	await create_timer(1.0).timeout
	d6._toggle_ask()
	await create_timer(0.3).timeout
	d6._ask("declare")
	await create_timer(0.4).timeout
	await snap("18_desk_declare")
	d6._close_ask()
	d6._open_bag()
	await create_timer(0.5).timeout
	await snap("19_bag_open")
	# a banned article in a bag: ordinary today, contraband tomorrow
	await main.go("desk", {"shift": 8}, true)
	await create_timer(1.2).timeout
	var d8 = main.screen
	var k3 := 0
	var found := false
	while k3 < 600:
		var c3: Dictionary = Gen.make_case(51000 + k3, d8.shift, 0)
		if String(c3["intended"]) == "D18" and Validator.check(c3, d8.shift).is_empty():
			d8.se.queue[0] = c3
			found = true
			break
		k3 += 1
	if found:
		d8.se.index = 0
		d8._next_applicant()
		await create_timer(1.0).timeout
		d8._open_bag()
		await create_timer(0.5).timeout
		await snap("21_bag_banned")
	# Arabic pass: same tour in العربية, right-to-left
	main.settings["lang"] = "ar"
	main.apply_settings()
	await main.go("lobby", {}, true); await snap("22_ar_lobby")
	await main.go("settings", {}, true); await snap("22b_ar_settings")
	await main.go("briefing", {"shift": 1}, true); await snap("23_ar_briefing")
	await main.go("desk", {"shift": 6}, true)
	await create_timer(1.2).timeout
	var da = main.screen
	var aidx := -1
	for k in da.se.queue.size():
		var ca: Dictionary = da.se.queue[k]
		if (ca["docs"] as Dictionary).has("bag"):
			aidx = k
			break
	if aidx < 0:
		aidx = 0
	da.se.index = aidx
	da._next_applicant()
	await create_timer(1.0).timeout
	da._toggle_ask()
	await create_timer(0.3).timeout
	da._ask("why")
	await create_timer(0.4).timeout
	await snap("24_ar_desk")
	da._close_ask()
	da._open_book(); await create_timer(0.4).timeout; await snap("25_ar_book")
	da._close_book(); await create_timer(0.3).timeout
	da._open_bag()
	await create_timer(0.5).timeout
	await snap("26_ar_bag")
	da._toggle_binder(); await create_timer(0.4).timeout; await snap("27_ar_rulebook")
	da._toggle_binder()
	# play out the shift for the Arabic debrief, then the ending screen
	var j := 0
	while not da.se.done():
		await create_timer(1.2).timeout
		if da.se.done() or not da.active_ruling: continue
		var ea: Dictionary = da.se.expected()
		da._commit(ea["ruling"], ea["code"])
		j += 1
	await create_timer(2.5).timeout
	await snap("28_ar_debrief")
	await main.go("ending", {}, true); await snap("29_ar_ending")
	quit()
