extends Control
## Root: owns settings, career, the print-grain overlay and the screen-to-screen wipe.
var holder: Control
var grain: ColorRect
var wipe: Control
var settings: Dictionary = {}
var career: Dictionary = {}
var sfx: Sfx
var busy := false
var screen: Control = null

func _ready() -> void:
	settings = Store.load_settings()
	if Store.has_career():
		career = Store.load_career()
	UI.full(self)
	holder = Control.new(); UI.full(holder); add_child(holder)
	grain = ColorRect.new(); UI.full(grain)
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/grain.gdshader")
	grain.material = m
	grain.color = Color.WHITE
	add_child(grain)
	wipe = Control.new(); wipe.size = Vector2(1400, 720); wipe.position = Vector2(-1500, 0)
	wipe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.rect(wipe, UI.NAVY, Vector2(0, 0), Vector2(1400, 720))
	UI.rect(wipe, UI.RED, Vector2(1400, 0), Vector2(40, 720))
	add_child(wipe)
	sfx = Sfx.new()
	add_child(sfx)
	apply_settings()
	go("lobby", {}, true)

func apply_settings() -> void:
	grain.visible = bool(settings["grain"])
	if sfx != null:
		sfx.on = bool(settings.get("sfx", true))
	DB.lang = str(settings.get("lang", "en"))
	UI.arabic = DB.lang == "ar"

func save_career() -> void:
	Store.save_career(career)

func go(name: String, args: Dictionary = {}, instant: bool = false) -> void:
	if busy:
		return
	busy = true
	if not instant:
		wipe.mouse_filter = Control.MOUSE_FILTER_STOP
		wipe.position = Vector2(-1500, 0)
		var t := create_tween()
		t.tween_property(wipe, "position:x", -60.0, 0.22).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		await t.finished
	if screen != null:
		screen.queue_free()
	var s: Control = load("res://ui/%s.gd" % name).new()
	holder.add_child(s)
	screen = s
	s.call("setup", self, args)
	if not instant:
		var t2 := create_tween()
		t2.tween_property(wipe, "position:x", 1500.0, 0.26).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
		await t2.finished
		wipe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
