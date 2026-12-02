class_name Portrait
extends Control
## Layered portrait drawn from flat shapes with a risograph print feel: hard shadow side, halftone
## in the shadow, ink contour, warm highlight. Same parts always give the same person.
## parts: face(10) hair(10) glasses(10) body(10) hat(-1..3) eyes(3) brows(3) skin(4) hair_col(4)
##        age(0..2) mood(neutral|worried|scared|sad|happy)
var parts: Dictionary = {}
var mono := false          # passport photo mode: one duotone ink, always neutral
var animate := false       # blink, breathe, talk
var _t := 0.0
var _blink := 0.0
var _next_blink := 2.5
var _speak := 0.0
var _dots_cache: PackedVector2Array = PackedVector2Array()
var _draw_t := 0.0

const SKINS := [Color("e7cba6"), Color("d3ac7c"), Color("b98a5b"), Color("8d6440")]
const HAIRS := [Color("241b16"), Color("5b3a1e"), Color("6f6a62"), Color("cfc6b0")]
const COATS := [Color("1f3157"), Color("3a4527"), Color("4a4f58"), Color("2c4170")]
# rx, ry, jaw taper, chin drop
const FACES := [[46, 53, 0.16, 0], [43, 56, 0.26, 1], [50, 50, 0.13, 0], [41, 58, 0.22, 3], [47, 52, 0.12, 0],
	[45, 55, 0.32, 0], [40, 57, 0.16, 4], [52, 51, 0.16, 0], [43, 59, 0.20, 2], [48, 48, 0.28, 0]]

func set_parts(p: Dictionary, as_photo: bool = false) -> void:
	parts = p
	mono = as_photo
	_cache_dots()
	queue_redraw()

func set_mood(m: String) -> void:
	parts["mood"] = m
	queue_redraw()

func talk(seconds: float) -> void:
	_speak = seconds

func _process(delta: float) -> void:
	if not animate or mono:
		return
	_t += delta
	_next_blink -= delta
	if _next_blink <= 0.0:
		_blink = 0.12
		_next_blink = 2.2 + fmod(_t * 7.3, 3.4)
	if _blink > 0.0:
		_blink -= delta
	if _speak > 0.0:
		_speak -= delta
	_draw_t -= delta
	if _draw_t <= 0.0:
		_draw_t = 1.0 / 15.0
		queue_redraw()

func _c(col: Color) -> Color:
	if not mono:
		return col
	return Color("2b3320").lerp(Color("d3ccab"), clampf(col.get_luminance() * 1.2, 0.0, 1.0))

# --- shape helpers -----------------------------------------------------------

func _ell(center: Vector2, rx: float, ry: float, n: int = 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts

func _poly(pts: PackedVector2Array, col: Color) -> void:
	if pts.size() >= 3:
		draw_colored_polygon(pts, col)

func _outline(pts: PackedVector2Array, col: Color, w: float) -> void:
	if pts.size() < 3:
		return
	var closed := PackedVector2Array(pts)
	closed.append(pts[0])
	draw_polyline(closed, col, w, true)

func _cache_dots() -> void:
	_dots_cache = PackedVector2Array()
	if parts.is_empty():
		return
	var f: Array = FACES[int(parts["face"]) % 10]
	var sh := _head_half(f[0], f[1], f[2], f[3])
	sh.append(Vector2(100.0, 92.0 + f[1] + f[3] + 2.0))
	var y := 40.0
	while y < 200.0:
		var x := 100.0 + (int(y / 5.0) % 2) * 2.5
		while x < 170.0:
			if Geometry2D.is_point_in_polygon(Vector2(x, y), sh):
				_dots_cache.append(Vector2(x, y))
			x += 5.0
		y += 5.0

## Right half of the head, top centre down to the chin. Used for the shadow plane, so it never
## needs a self-intersecting clip.
func _head_half(rx: float, ry: float, jaw: float, chin: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 25:
		var a := -PI / 2.0 + PI * i / 24.0
		var x := cos(a) * rx
		var y := sin(a) * ry
		if y > 0.0:
			var k := y / ry
			x *= 1.0 - jaw * k * k
			y += chin * k * k
		pts.append(Vector2(100.0 + x, 92.0 + y))
	return pts

func _head(rx: float, ry: float, jaw: float, chin: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 72:
		var a := TAU * i / 72.0
		var x := cos(a) * rx
		var y := sin(a) * ry
		if y > 0.0:
			var k := y / ry
			x *= 1.0 - jaw * k * k
			y += chin * k * k
		pts.append(Vector2(100.0 + x, 92.0 + y))
	return pts

# --- drawing -----------------------------------------------------------------

func _draw() -> void:
	if parts.is_empty():
		return
	var s := minf(size.x / 200.0, size.y / 240.0)
	var bob := sin(_t * 1.6) * 1.2 if animate and not mono else 0.0
	draw_set_transform(Vector2((size.x - 200.0 * s) / 2.0, (size.y - 240.0 * s) / 2.0 + bob * s), 0.0, Vector2(s, s))

	var mood: String = "neutral" if mono else str(parts.get("mood", "neutral"))
	var skin := _c(SKINS[int(parts["skin"]) % 4])
	var skin_d := skin.darkened(0.22)
	var skin_l := skin.lightened(0.10)
	var hair := _c(HAIRS[int(parts["hair_col"]) % 4])
	var age := int(parts.get("age", 1))
	if age >= 2:
		hair = hair.lerp(_c(Color("c9c4b3")), 0.55)
	elif age == 1:
		hair = hair.lerp(_c(Color("c9c4b3")), 0.16)
	var line := _c(UI.INK)
	var f: Array = FACES[int(parts["face"]) % 10]
	var rx: float = f[0]
	var ry: float = f[1]
	var jaw: float = f[2]
	var chin: float = f[3]
	var body := int(parts["body"]) % 10
	var hairi := int(parts["hair"]) % 10
	var coat := _c(COATS[body % 4])
	var accent := _c(UI.RED if body % 3 == 0 else UI.CREAM)
	var cream := _c(UI.CREAM)
	var head := _head(rx, ry, jaw, chin)
	var chin_y := 92.0 + ry + chin
	var face_drop := 0.0

	# hair mass behind the head
	_back_hair(hairi, rx, ry, hair)

	# shoulders and coat
	_body(body, coat, accent, cream, line)

	# neck, with the shadow the jaw casts on it
	var neck_top := chin_y - 14.0
	_poly(PackedVector2Array([Vector2(87, neck_top), Vector2(113, neck_top), Vector2(119, 170), Vector2(81, 170)]), skin_d.lerp(skin, 0.55))
	_poly(PackedVector2Array([Vector2(87, neck_top), Vector2(113, neck_top), Vector2(115, neck_top + 12), Vector2(85, neck_top + 12)]), Color(skin_d, 0.75))

	# ears
	for sx in [-1.0, 1.0]:
		var ex: float = 100.0 + sx * (rx - 2.0)
		_poly(_ell(Vector2(ex, 102), 7.0, 11.0), skin_d.lerp(skin, 0.75))
		draw_arc(Vector2(ex, 102), 3.6, PI * 0.55, PI * 1.95, 10, Color(line, 0.35), 1.2)

	# face
	_poly(head, skin)
	# shadow plane on the right of the face, halftoned, like a second pass on the press
	var sh := _head_half(rx, ry, jaw, chin)
	sh.append(Vector2(100.0, chin_y + 2.0))
	_poly(sh, Color(skin_d, 0.6))
	for dp in _dots_cache:
		draw_circle(dp, 1.15, Color(skin_d, 0.45))
	# light on the brow and cheekbone
	_poly(_ell(Vector2(86, 74), 15.0, 10.0), Color(skin_l, 0.45))
	_poly(_ell(Vector2(80, 116), 9.0, 7.0), Color(skin_l, 0.35))
	draw_polyline(PackedVector2Array([Vector2(100.0 + rx * 0.62, 58.0), Vector2(100.0 + rx * 0.92, 86.0), Vector2(100.0 + rx * 0.78, 118.0), Vector2(100.0 + rx * 0.3, chin_y - 6.0)]), Color(_c(UI.CREAM), 0.22), 2.2)

	# age
	if age >= 1:
		for sx2 in [-1.0, 1.0]:
			draw_line(Vector2(100 + sx2 * 22, 116), Vector2(100 + sx2 * 13, 122), Color(line, 0.3), 1.5)
	if age >= 2:
		for yy in [70.0, 76.0]:
			draw_line(Vector2(80, yy), Vector2(120, yy), Color(line, 0.22), 1.5)
		for sx3 in [-1.0, 1.0]:
			draw_line(Vector2(100 + sx3 * 14, 128), Vector2(100 + sx3 * 24, 146), Color(line, 0.3), 1.6)
			draw_line(Vector2(100 + sx3 * 26, 98), Vector2(100 + sx3 * 32, 104), Color(line, 0.22), 1.2)

	_nose(rx, ry, skin_d, skin_l, line)
	_mouth(mood, line, skin, cream)

	var e := int(parts["eyes"]) % 3
	var blinking := animate and _blink > 0.0
	for sx in [-1.0, 1.0]:
		var ex: float = 100.0 + sx * 20.0
		_eye(ex, sx, mood, e, blinking, skin, cream, line)
		_brow(ex, sx, mood, int(parts["brows"]) % 3, line)
	if mood == "sad":
		_drop(Vector2(80, 112), 3.0, _c(Color("9fb4d8")))
		draw_line(Vector2(80, 116), Vector2(79, 126), Color(_c(Color("9fb4d8")), 0.5), 2.0)
	if mood == "scared" or mood == "worried":
		var dy := 0.0 if mood == "worried" else 2.0
		_drop(Vector2(100 + rx * 0.98, 96 + dy), 2.6, _c(Color("9fb4d8")))
	if mood == "happy":
		draw_circle(Vector2(74, 116), 7, Color(1, 0.9, 0.85, 0.10))
		draw_circle(Vector2(126, 116), 7, Color(1, 0.9, 0.85, 0.10))

	# the second plate, slightly off register: the risograph signature
	var off := PackedVector2Array()
	for p in head:
		off.append(p + Vector2(1.3, -1.1))
	_outline(off, Color(_c(UI.RED), 0.22), 2.6)
	_outline(head, line, 2.4)
	_front_hair(hairi, rx, ry, hair, skin)
	if int(parts["hat"]) >= 0 and hairi != 6:
		_fringe(rx, hair, skin)
	_glasses(int(parts["glasses"]) % 10, line, cream)
	_hat(int(parts["hat"]), line, cream, head)
	_grain()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _grain() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in 130:
		var p := Vector2(rng.randf() * 200.0, 20.0 + rng.randf() * 220.0)
		draw_circle(p, 0.7, Color(0, 0, 0, 0.10))

func _drop(c: Vector2, r: float, col: Color) -> void:
	_poly(PackedVector2Array([c + Vector2(0, -r * 1.6), c + Vector2(r, r * 0.2), c + Vector2(r * 0.55, r), c + Vector2(-r * 0.55, r), c + Vector2(-r, r * 0.2)]), col)

func _nose(rx: float, ry: float, skin_d: Color, skin_l: Color, line: Color) -> void:
	var ny := 108.0 + (int(parts["face"]) % 3) * 2.0
	_poly(PackedVector2Array([Vector2(100, 96), Vector2(96, ny), Vector2(94, ny + 3), Vector2(104, ny + 3), Vector2(103, ny - 4)]), Color(skin_d, 0.45))
	draw_line(Vector2(101, 96), Vector2(98, ny - 2), Color(skin_l, 0.55), 2.0)
	draw_circle(Vector2(94, ny + 2), 1.6, Color(line, 0.6))
	draw_circle(Vector2(105, ny + 2), 1.6, Color(line, 0.6))

func _mouth(mood: String, line: Color, skin: Color, cream: Color) -> void:
	var my := 128.0
	var open := _speak > 0.0 and int(_t * 9.0) % 2 == 0
	if open:
		_poly(_ell(Vector2(100, my + 1), 7.0, 5.0, 16), line)
		_poly(_ell(Vector2(100, my + 3), 4.0, 2.0, 12), Color(cream.darkened(0.15), 0.8))
		return
	match mood:
		"neutral":
			draw_polyline(PackedVector2Array([Vector2(89, my), Vector2(95, my - 1), Vector2(105, my - 1), Vector2(111, my)]), line, 2.8)
		"worried":
			draw_polyline(PackedVector2Array([Vector2(89, my + 3), Vector2(95, my), Vector2(105, my), Vector2(111, my + 3)]), line, 2.6)
		"scared":
			_poly(_ell(Vector2(100, my + 2), 6.0, 6.4, 18), line)
			draw_line(Vector2(95, my), Vector2(105, my), Color(cream, 0.85), 1.4)
			_poly(_ell(Vector2(100, my + 4.5), 3.2, 2.6, 14), Color(cream.darkened(0.25), 0.7))
		"sad":
			draw_polyline(PackedVector2Array([Vector2(88, my + 6), Vector2(94, my + 1), Vector2(106, my + 1), Vector2(112, my + 6)]), line, 2.8)
			draw_line(Vector2(94, my + 8), Vector2(106, my + 8), Color(line, 0.15), 2.0)
		"happy":
			draw_arc(Vector2(100, my - 6), 13.0, PI * 0.18, PI * 0.82, 14, line, 3.2)
			draw_line(Vector2(88, my + 4), Vector2(112, my + 4), Color(line, 0.12), 2.0)

func _eye(ex: float, sx: float, mood: String, e: int, blinking: bool, skin: Color, cream: Color, line: Color) -> void:
	var cy := 100.0
	var w := 9.4 + e * 0.5
	var ry := 5.2 + e * 0.5
	if mood == "scared":
		ry = 6.6
	elif mood == "sad":
		ry = 4.4
	elif mood == "worried":
		ry = 5.6
	if blinking or mood == "happy":
		if mood == "happy" and not blinking:
			draw_arc(Vector2(ex, cy + 1), 8.0, PI * 1.12, PI * 1.88, 12, line, 3.0)
			draw_line(Vector2(ex - 9, cy + 4), Vector2(ex + 9, cy + 4), Color(line, 0.2), 1.4)
		else:
			draw_polyline(PackedVector2Array([Vector2(ex - w, cy + 1), Vector2(ex, cy + 2.4), Vector2(ex + w, cy + 1)]), line, 2.6)
			draw_line(Vector2(ex - w + 1, cy - 2), Vector2(ex + w - 1, cy - 2), Color(skin.darkened(0.2), 0.8), 1.4)
		return
	# almond opening
	var open_pts := PackedVector2Array()
	for i in 15:
		var u := float(i) / 14.0
		var a := PI + PI * u
		open_pts.append(Vector2(ex + cos(a) * w, cy + sin(a) * ry * 0.95))
	for i in 15:
		var u2 := float(i) / 14.0
		var a2 := PI * u2
		open_pts.append(Vector2(ex + cos(a2) * w, cy + sin(a2) * ry * 0.8))
	_poly(open_pts, cream)
	# iris
	var look := 0.0
	if mood == "worried":
		look = sx * -1.6
	elif mood == "scared":
		look = sx * 1.2
	var ir := 3.5 + e * 0.25
	if mood == "scared":
		ir = 3.2
	draw_circle(Vector2(ex + look, cy + 0.4), ir, line)
	draw_circle(Vector2(ex + look, cy + 0.4), maxf(1.1, ir * 0.45), Color(line.darkened(0.4)))
	draw_circle(Vector2(ex + look - 1.2, cy - 1.2), 1.0, Color(cream, 0.85))
	# lids
	draw_polyline(PackedVector2Array([Vector2(ex - w - 0.5, cy - 0.6), Vector2(ex - w * 0.5, cy - ry * 0.85), Vector2(ex + w * 0.5, cy - ry * 0.85), Vector2(ex + w + 0.5, cy - 0.6)]), line, 2.4)
	draw_line(Vector2(ex - w * 0.8, cy + ry * 0.7), Vector2(ex + w * 0.8, cy + ry * 0.7), Color(line, 0.35), 1.3)
	if mood == "sad":
		_poly(PackedVector2Array([Vector2(ex - w - 1, cy - ry - 2), Vector2(ex + w + 1, cy - ry - 2), Vector2(ex + w + 1, cy - ry * 0.1), Vector2(ex - w - 1, cy - ry * 0.1)]), skin)
		draw_line(Vector2(ex - w, cy - ry * 0.15), Vector2(ex + w, cy - ry * 0.05), line, 2.2)
	if mood == "scared":
		draw_arc(Vector2(ex, cy), ry + 1.2, PI * 1.05, PI * 1.95, 12, Color(line, 0.35), 1.2)

func _brow(ex: float, sx: float, mood: String, v: int, line: Color) -> void:
	var by: float = 86.0 + [0.0, -2.0, 2.0][v]
	var inner := by
	var outer := by + 1.0
	match mood:
		"worried": inner = by - 5.0; outer = by + 1.0
		"scared": inner = by - 6.0; outer = by - 2.0
		"sad": inner = by - 2.0; outer = by + 5.0
		"happy": inner = by - 0.5; outer = by - 2.5
	var ix := ex - sx * 10.0
	var ox := ex + sx * 12.0
	var th := 2.8 + v * 0.5
	_poly(PackedVector2Array([
		Vector2(ix, inner - th * 0.5), Vector2(ox, outer - th * 0.25),
		Vector2(ox, outer + th * 0.45), Vector2(ix, inner + th * 0.9)]), line)

func _back_hair(h: int, rx: float, ry: float, col: Color) -> void:
	match h:
		2:
			_poly(PackedVector2Array([Vector2(100 - rx - 10, 70), Vector2(100 + rx + 10, 70), Vector2(100 + rx + 14, 168), Vector2(100 - rx - 14, 168)]), col.darkened(0.15))
		3:
			_poly(PackedVector2Array([Vector2(100 - rx - 8, 66), Vector2(100 + rx + 8, 66), Vector2(100 + rx + 12, 140), Vector2(100 - rx - 12, 140)]), col.darkened(0.15))
		8:
			_poly(PackedVector2Array([Vector2(100 - rx - 18, 84), Vector2(100 - rx + 4, 84), Vector2(100 - rx + 2, 190), Vector2(100 - rx - 16, 190)]), col.darkened(0.15))
			_poly(PackedVector2Array([Vector2(100 + rx - 4, 84), Vector2(100 + rx + 18, 84), Vector2(100 + rx + 16, 190), Vector2(100 + rx - 2, 190)]), col.darkened(0.15))
		9:
			_poly(_ell(Vector2(100, 92.0 - ry + 6), rx + 8, ry * 0.9), col.darkened(0.2))

func _hair_cap(rx: float, ry: float, lift: float, col: Color) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.append(Vector2(100 - rx - 2, 106))
	for i in 19:
		var a := PI + PI * i / 18.0
		pts.append(Vector2(100 + cos(a) * (rx + 4 + lift), 92 + sin(a) * (ry + 3 + lift)))
	pts.append(Vector2(100 + rx + 2, 106))
	pts.append(Vector2(100 + rx * 0.9, 78))
	pts.append(Vector2(100 + rx * 0.5, 66))
	pts.append(Vector2(100, 64))
	pts.append(Vector2(100 - rx * 0.5, 66))
	pts.append(Vector2(100 - rx * 0.9, 78))
	return pts

func _front_hair(h: int, rx: float, ry: float, col: Color, skin: Color) -> void:
	var dark := col.darkened(0.3)
	match h:
		0:  # short crop
			_poly(_hair_cap(rx, ry, 1.0, col), col)
			_poly(PackedVector2Array([Vector2(100 - rx * 0.9, 78), Vector2(100 - rx * 0.2, 70), Vector2(100 + rx * 0.3, 74), Vector2(100 - rx * 0.5, 80)]), Color(dark, 0.35))
		1:  # side part
			_poly(_hair_cap(rx, ry, 2.0, col), col)
			_poly(PackedVector2Array([Vector2(100 - rx - 4, 72), Vector2(100 - 4, 60), Vector2(100 + rx * 0.6, 64), Vector2(100 + rx * 0.4, 82), Vector2(100 - 6, 74)]), col)
			draw_line(Vector2(100 - 2, 62), Vector2(100 + rx * 0.5, 72), dark, 2.0)
		2, 3:  # long, bob
			_poly(_hair_cap(rx, ry, 3.0, col), col)
		4:  # curls
			for i in 9:
				var a := PI + PI * i / 8.0
				draw_circle(Vector2(100 + cos(a) * (rx + 2), 92 + sin(a) * (ry * 0.9)), 15, col)
			draw_circle(Vector2(100, 40), 16, col)
		5:  # bun
			_poly(_hair_cap(rx, ry, 1.5, col), col)
			draw_circle(Vector2(100, 92.0 - ry - 12), 15, col)
			draw_circle(Vector2(100, 92.0 - ry - 12), 15, Color(dark, 0.0))
			draw_arc(Vector2(100, 92.0 - ry - 12), 10, PI * 0.1, PI * 1.2, 12, Color(dark, 0.5), 1.6)
		6:  # balding: thin sides only
			_poly(PackedVector2Array([Vector2(100 - rx - 2, 106), Vector2(100 - rx + 2, 74), Vector2(100 - rx * 0.55, 68), Vector2(100 - rx * 0.5, 96)]), col)
			_poly(PackedVector2Array([Vector2(100 + rx + 2, 106), Vector2(100 + rx - 2, 74), Vector2(100 + rx * 0.55, 68), Vector2(100 + rx * 0.5, 96)]), col)
		7:  # spiky
			for i in 6:
				var x := 100 - rx * 0.9 + i * (rx * 0.36)
				_poly(PackedVector2Array([Vector2(x - 9, 78), Vector2(x, 44 + (i % 2) * 8), Vector2(x + 9, 78)]), col)
			_poly(_hair_cap(rx, ry, 0.0, col), col)
		8:  # centre part, long
			_poly(_hair_cap(rx, ry, 2.0, col), col)
			draw_line(Vector2(100, 60), Vector2(100, 78), dark, 2.2)
		9:  # slicked back
			_poly(_hair_cap(rx, ry, -2.0, col), col)
			for i in 4:
				draw_line(Vector2(100 - 20 + i * 13, 56), Vector2(100 - 14 + i * 13, 74), Color(_c(UI.CREAM), 0.14), 1.6)
	if h != 6:
		# the hairline casts a thin shadow on the brow
		draw_polyline(PackedVector2Array([Vector2(100 - rx * 0.86, 77), Vector2(100 - rx * 0.3, 73), Vector2(100 + rx * 0.4, 74), Vector2(100 + rx * 0.86, 79)]), Color(skin.darkened(0.3), 0.55), 2.0)

func _fringe(rx: float, col: Color, skin: Color) -> void:
	var pts := PackedVector2Array([Vector2(100 - rx * 0.92, 64), Vector2(100 - rx * 0.5, 70), Vector2(100 + rx * 0.2, 68), Vector2(100 + rx * 0.9, 64),
		Vector2(100 + rx * 0.86, 78), Vector2(100 + rx * 0.1, 74), Vector2(100 - rx * 0.6, 76)])
	_poly(pts, col)
	draw_line(Vector2(100 - rx * 0.4, 70), Vector2(100 - rx * 0.2, 76), Color(col.darkened(0.4), 0.7), 1.4)

func _glasses(g: int, line: Color, cream: Color) -> void:
	var lens := Color(cream.r, cream.g, cream.b, 0.10)
	match g:
		0: return
		1:
			_poly(_ell(Vector2(80, 100), 13, 11), lens); _poly(_ell(Vector2(120, 100), 13, 11), lens)
			draw_arc(Vector2(80, 100), 13, 0, TAU, 22, line, 1.8); draw_arc(Vector2(120, 100), 13, 0, TAU, 22, line, 1.8)
			draw_line(Vector2(93, 98), Vector2(107, 98), line, 1.8)
		2:
			draw_rect(Rect2(64, 89, 28, 22), lens); draw_rect(Rect2(108, 89, 28, 22), lens)
			draw_rect(Rect2(64, 89, 28, 22), line, false, 1.8); draw_rect(Rect2(108, 89, 28, 22), line, false, 1.8)
			draw_line(Vector2(92, 96), Vector2(108, 96), line, 1.8)
		3:  # reading glasses, low
			draw_line(Vector2(64, 96), Vector2(92, 96), line, 2.6); draw_line(Vector2(108, 96), Vector2(136, 96), line, 2.6)
			draw_arc(Vector2(78, 102), 13, 0, PI, 16, line, 2.0); draw_arc(Vector2(122, 102), 13, 0, PI, 16, line, 2.0)
			draw_line(Vector2(91, 99), Vector2(109, 99), line, 2.0)
		4:  # thick horn rim
			draw_rect(Rect2(62, 88, 31, 24), line, false, 5.0); draw_rect(Rect2(107, 88, 31, 24), line, false, 5.0)
			draw_line(Vector2(93, 95), Vector2(107, 95), line, 5.0)
		5:  # monocle
			_poly(_ell(Vector2(121, 100), 14, 14), lens)
			draw_arc(Vector2(121, 100), 14, 0, TAU, 22, line, 2.2)
			draw_line(Vector2(131, 112), Vector2(146, 160), Color(line, 0.65), 1.5)
		6:  # sunglasses
			_poly(PackedVector2Array([Vector2(63, 88), Vector2(95, 88), Vector2(89, 114), Vector2(69, 112)]), Color(line, 0.82))
			_poly(PackedVector2Array([Vector2(105, 88), Vector2(137, 88), Vector2(131, 112), Vector2(111, 114)]), Color(line, 0.82))
			draw_line(Vector2(95, 90), Vector2(105, 90), line, 2.2)
		7:  # round dark
			draw_circle(Vector2(80, 100), 12, Color(line, 0.88)); draw_circle(Vector2(120, 100), 12, Color(line, 0.88))
			draw_line(Vector2(92, 98), Vector2(108, 98), line, 2.6)
		8:  # small wire
			draw_arc(Vector2(88, 103), 9, 0, TAU, 18, line, 1.8); draw_arc(Vector2(112, 103), 9, 0, TAU, 18, line, 1.8)
			draw_line(Vector2(97, 101), Vector2(103, 101), line, 1.8); draw_line(Vector2(112, 111), Vector2(120, 146), Color(line, 0.5), 1.3)
		9:  # goggles pushed up on the brow
			draw_rect(Rect2(52, 58, 96, 9), _c(UI.OLIVE_D)); draw_circle(Vector2(78, 62), 12, line); draw_circle(Vector2(122, 62), 12, line)
			draw_circle(Vector2(78, 62), 8, Color(cream, 0.25)); draw_circle(Vector2(122, 62), 12, line)
			draw_circle(Vector2(122, 62), 8, Color(cream, 0.25))

func _body(b: int, coat: Color, accent: Color, cream: Color, line: Color) -> void:
	var dark := coat.darkened(0.22)
	var lit := coat.lightened(0.10)
	var torso := PackedVector2Array([Vector2(8, 240), Vector2(14, 202), Vector2(38, 180), Vector2(74, 168), Vector2(126, 168), Vector2(162, 180), Vector2(186, 202), Vector2(192, 240)])
	_poly(torso, coat)
	# shoulder light and side shadow
	_poly(PackedVector2Array([Vector2(126, 168), Vector2(162, 180), Vector2(186, 202), Vector2(192, 240), Vector2(144, 240), Vector2(136, 188)]), Color(dark, 0.5))
	_poly(PackedVector2Array([Vector2(8, 240), Vector2(14, 202), Vector2(38, 180), Vector2(58, 240)]), Color(lit, 0.18))
	_outline(torso, line, 2.2)
	# collar opening
	# shirt collar under the coat, so the neck sits in a garment instead of a stump
	_poly(PackedVector2Array([Vector2(84, 166), Vector2(100, 178), Vector2(116, 166), Vector2(120, 186), Vector2(100, 180), Vector2(80, 186)]), cream.darkened(0.06))
	draw_polyline(PackedVector2Array([Vector2(84, 166), Vector2(100, 178), Vector2(116, 166)]), Color(line, 0.55), 1.6)
	match b:
		0:  # lapel coat
			_poly(PackedVector2Array([Vector2(78, 172), Vector2(100, 210), Vector2(92, 240), Vector2(64, 240), Vector2(52, 194)]), accent)
			_poly(PackedVector2Array([Vector2(122, 172), Vector2(100, 210), Vector2(108, 240), Vector2(136, 240), Vector2(148, 194)]), accent.darkened(0.12))
			_poly(PackedVector2Array([Vector2(84, 172), Vector2(100, 210), Vector2(96, 240), Vector2(88, 240)]), cream)
		1:  # shirt and tie
			_poly(PackedVector2Array([Vector2(80, 172), Vector2(120, 172), Vector2(100, 206)]), cream)
			_poly(PackedVector2Array([Vector2(96, 182), Vector2(104, 182), Vector2(108, 240), Vector2(92, 240)]), _c(UI.RED))
		2:  # high white collar
			_poly(PackedVector2Array([Vector2(78, 168), Vector2(122, 168), Vector2(126, 190), Vector2(74, 190)]), cream)
			draw_line(Vector2(74, 190), Vector2(126, 190), Color(line, 0.4), 1.6)
		3:  # scarf
			_poly(PackedVector2Array([Vector2(62, 176), Vector2(100, 218), Vector2(138, 176), Vector2(126, 170), Vector2(100, 198), Vector2(74, 170)]), accent)
		4:  # turtleneck
			_poly(PackedVector2Array([Vector2(80, 160), Vector2(120, 160), Vector2(124, 190), Vector2(76, 190)]), lit)
			draw_line(Vector2(76, 172), Vector2(124, 172), dark, 2.0)
		5:  # overalls
			_poly(PackedVector2Array([Vector2(64, 176), Vector2(78, 176), Vector2(76, 240), Vector2(60, 240)]), _c(UI.OLIVE_D))
			_poly(PackedVector2Array([Vector2(122, 176), Vector2(136, 176), Vector2(140, 240), Vector2(124, 240)]), _c(UI.OLIVE_D))
			draw_circle(Vector2(71, 196), 3.4, cream); draw_circle(Vector2(129, 196), 3.4, cream)
		6:  # uniform
			_poly(PackedVector2Array([Vector2(92, 176), Vector2(108, 176), Vector2(110, 240), Vector2(90, 240)]), lit)
			for yy in [196.0, 212.0, 228.0]:
				draw_circle(Vector2(100, yy), 3.2, accent)
			draw_rect(Rect2(18, 190, 34, 8), accent); draw_rect(Rect2(148, 190, 34, 8), accent)
			draw_line(Vector2(86, 190), Vector2(86, 240), Color(line, 0.25), 1.4)
			draw_line(Vector2(114, 190), Vector2(114, 240), Color(line, 0.25), 1.4)
		7:  # shawl
			_poly(PackedVector2Array([Vector2(30, 196), Vector2(100, 224), Vector2(170, 196), Vector2(194, 240), Vector2(6, 240)]), accent.darkened(0.1))
			for xx in [46.0, 76.0, 106.0, 136.0, 164.0]:
				draw_line(Vector2(xx, 212), Vector2(xx - 8, 238), Color(coat, 0.6), 2.0)
		8:  # fur collar
			for i in 9:
				draw_circle(Vector2(52 + i * 12.0, 176 + abs(i - 4) * 3.0), 13, _c(Color("c9c4b3")))
		9:  # suit with pocket square
			_poly(PackedVector2Array([Vector2(80, 172), Vector2(100, 214), Vector2(120, 172), Vector2(110, 170), Vector2(100, 194), Vector2(90, 170)]), cream)
			_poly(PackedVector2Array([Vector2(138, 208), Vector2(156, 208), Vector2(147, 220)]), _c(UI.RED))

func _hat(h: int, line: Color, cream: Color, head: PackedVector2Array) -> void:
	var brim_y := 66.0
	match h:
		0:  # worker's cap
			var cap := PackedVector2Array([Vector2(54, brim_y), Vector2(60, 42), Vector2(140, 42), Vector2(146, brim_y)])
			_poly(cap, _c(UI.OLIVE_D))
			_poly(PackedVector2Array([Vector2(50, brim_y - 1), Vector2(150, brim_y - 1), Vector2(147, brim_y + 5), Vector2(53, brim_y + 5)]), _c(UI.NAVY))
			draw_line(Vector2(100, 46), Vector2(100, brim_y), Color(line, 0.3), 1.6)
			_outline(cap, line, 2.0)
		1:  # official peaked cap
			var cr := PackedVector2Array([Vector2(56, brim_y - 2), Vector2(60, 32), Vector2(140, 32), Vector2(144, brim_y - 2)])
			_poly(cr, _c(UI.NAVY3))
			_poly(PackedVector2Array([Vector2(52, brim_y - 4), Vector2(148, brim_y - 4), Vector2(149, brim_y + 2), Vector2(51, brim_y + 2)]), _c(UI.INK))
			_poly(PackedVector2Array([Vector2(47, brim_y + 2), Vector2(153, brim_y + 2), Vector2(148, brim_y + 8), Vector2(52, brim_y + 8)]), _c(UI.INK).darkened(0.2))
			draw_circle(Vector2(100, 52), 6, _c(UI.RED))
			_outline(cr, line, 2.0)
		2:  # fedora
			_poly(_ell(Vector2(100, brim_y + 1), 60, 10), _c(Color("55575c")))
			_poly(PackedVector2Array([Vector2(64, brim_y), Vector2(68, 38), Vector2(100, 30), Vector2(132, 38), Vector2(136, brim_y)]), _c(Color("4a4c52")))
			draw_rect(Rect2(66, brim_y - 13, 68, 9), _c(Color("33353a")))
			_outline(PackedVector2Array([Vector2(64, brim_y), Vector2(68, 44), Vector2(100, 36), Vector2(132, 44), Vector2(136, brim_y)]), line, 2.0)
		3:  # headscarf
			var sc := PackedVector2Array([Vector2(44, 112), Vector2(52, 50), Vector2(100, 32), Vector2(148, 50), Vector2(156, 112), Vector2(138, 84), Vector2(100, 74), Vector2(62, 84)])
			_poly(sc, _c(UI.RED))
			draw_polyline(PackedVector2Array([Vector2(62, 86), Vector2(100, 76), Vector2(138, 86)]), Color(line, 0.35), 2.0)
			_outline(sc, line, 2.0)
	# the hat's shadow on the brow
	if h >= 0:
		draw_polyline(PackedVector2Array([Vector2(58, brim_y + 7), Vector2(142, brim_y + 7)]), Color(_c(UI.INK), 0.22), 3.0)
