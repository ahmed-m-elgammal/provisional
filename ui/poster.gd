class_name Poster
extends Control
## Flat propaganda-poster backdrops drawn from shapes. Busy art lives here, never on the desk.
## style: lobby | window | ending | plain
var style := "lobby"
var t := 0.0
var sun_col := UI.RED

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

func _skyline(base_y: float, w: float, seed_v: int, col: Color, lit: bool, hmax: float = 170.0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var x := -20.0
	while x < w + 20.0:
		var bw := 36.0 + rng.randf() * 70.0
		var bh := 40.0 + rng.randf() * hmax
		draw_rect(Rect2(x, base_y - bh, bw, bh + 400.0), col)
		if rng.randf() < 0.3:
			draw_rect(Rect2(x + bw * 0.4, base_y - bh - 22, 5, 22), col)
		if lit:
			var wy := base_y - bh + 12.0
			while wy < base_y - 10.0:
				var wx := x + 8.0
				while wx < x + bw - 10.0:
					if rng.randf() < 0.22:
						draw_rect(Rect2(wx, wy, 5, 7), UI.CREAM.darkened(0.15))
					wx += 13.0
				wy += 17.0
		x += bw + 2.0

func _halftone(center: Vector2, radius: float, col: Color, dir: Vector2) -> void:
	var step := 11.0
	var y := center.y - radius
	while y < center.y + radius:
		var x := center.x - radius
		while x < center.x + radius:
			var p := Vector2(x, y)
			var d := p.distance_to(center)
			if d < radius:
				var k := clampf(((p - center).dot(dir) / radius + 1.0) / 2.0, 0.0, 1.0)
				var r := step * 0.5 * k
				if r > 0.8:
					draw_circle(p, r, col)
			x += step
		y += step

func _beam(origin: Vector2, angle: float, spread: float, length: float, a: float) -> void:
	var p1 := origin + Vector2.from_angle(angle - spread) * length
	var p2 := origin + Vector2.from_angle(angle + spread) * length
	draw_polygon(PackedVector2Array([origin, p1, p2]), PackedColorArray([Color(UI.CREAM.r, UI.CREAM.g, UI.CREAM.b, a)]))

func _star(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var rr := r if i % 2 == 0 else r * 0.42
		pts.append(c + Vector2.from_angle(-PI / 2.0 + TAU * i / 10.0) * rr)
	draw_polygon(pts, PackedColorArray([col]))

func _rain(w: float, h: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	var col := Color(UI.CREAM.r, UI.CREAM.g, UI.CREAM.b, 0.20)
	for i in 90:
		var x0 := rng.randf() * (w + 120.0) - 60.0
		var y0 := rng.randf() * h
		var sp := 320.0 + rng.randf() * 260.0
		var y := fmod(y0 + t * sp, h + 60.0) - 30.0
		var ln := 12.0 + rng.randf() * 16.0
		draw_line(Vector2(x0, y), Vector2(x0 - ln * 0.28, y + ln), col, 1.6)
	for i in 22:
		var p := Vector2(rng.randf() * w, rng.randf() * h * 0.9)
		draw_circle(p, 1.6 + rng.randf() * 2.2, Color(UI.CREAM.r, UI.CREAM.g, UI.CREAM.b, 0.13))

func _draw() -> void:
	var w := size.x
	var h := size.y
	if style == "plain":
		draw_rect(Rect2(0, 0, w, h), UI.NAVY)
		return
	if style == "window":
		# the view from the booth: dusk sky, river, bridge, searchlight
		draw_rect(Rect2(0, 0, w, h), UI.NAVY2)
		draw_rect(Rect2(0, h * 0.0, w, h * 0.45), UI.NAVY3.darkened(0.15))
		draw_circle(Vector2(w * 0.82, h * 0.42), 78, UI.RED)
		_halftone(Vector2(w * 0.82, h * 0.42), 78, UI.NAVY2, Vector2(-0.7, 0.7))
		_skyline(h * 0.92, w, 7, UI.NAVY, true, 120.0)
		draw_rect(Rect2(0, h * 0.86, w, h * 0.2), UI.INK)
		_beam(Vector2(w * 0.12, h * 0.92), -PI / 2.0 + sin(t * 0.5) * 0.5, 0.07, h * 1.2, 0.10)
		_beam(Vector2(w * 0.55, h * 0.92), -PI / 2.0 + sin(t * 0.4 + 2.0) * 0.6, 0.06, h * 1.2, 0.08)
		_rain(w, h)
		return
	# lobby / ending: full poster
	draw_rect(Rect2(0, 0, w, h), UI.NAVY)
	# diagonal olive band
	draw_polygon(PackedVector2Array([Vector2(0, h * 0.58), Vector2(w, h * 0.30), Vector2(w, h * 0.50), Vector2(0, h * 0.82)]), PackedColorArray([UI.OLIVE_D]))
	var sc := Vector2(w * 0.66, h * 0.42)
	draw_circle(sc, h * 0.36, sun_col)
	_halftone(sc, h * 0.36, UI.NAVY, Vector2(-0.6, 0.8))
	_skyline(h * 0.96, w, 21 if style == "lobby" else 5, UI.INK, true, 230.0)
	draw_rect(Rect2(0, h * 0.94, w, h * 0.06), UI.INK)
	# bridge span
	draw_polyline(PackedVector2Array([Vector2(0, h * 0.90), Vector2(w * 0.25, h * 0.84), Vector2(w * 0.5, h * 0.90), Vector2(w * 0.75, h * 0.84), Vector2(w, h * 0.90)]), UI.CREAM.darkened(0.2), 3.0)
	for i in 3:
		_beam(Vector2(w * (0.18 + i * 0.32), h * 0.96), -PI / 2.0 + sin(t * 0.45 + i * 1.7) * 0.55, 0.06, h * 1.3, 0.11)
	_star(Vector2(w * 0.9, h * 0.12), 34.0, UI.CREAM)
	# frame lines
	draw_rect(Rect2(14, 14, w - 28, h - 28), Color(0, 0, 0, 0), false, 3.0)
	draw_rect(Rect2(14, 14, w - 28, h - 28), UI.CREAM.darkened(0.25), false, 2.0)
