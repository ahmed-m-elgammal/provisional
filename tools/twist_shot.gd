extends SceneTree
func _initialize() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	root.size = Vector2i(1280, 720)
	Store.erase_career()
	var main: Node = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.career = Store.new_career()
	await main.go("desk", {"shift": 2}, true)
	await process_frame
	var d: Control = main.screen
	d._twist_fx({"text": "LATE BULLETIN. One more name: Oskar Rehn."})
	await create_timer(0.45).timeout
	root.get_texture().get_image().save_png("res://build/shots/twist_banner.png")
	print("saved twist_banner")
	quit(0)
