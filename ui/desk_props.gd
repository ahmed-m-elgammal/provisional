class_name DeskProps
extends Control
## Flat desk furniture: the clerk's lamp, mug, paper tray, ink pad. Drawn behind the documents.
var t := 0.0

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)

func _draw() -> void:
	# --- the lamp: gooseneck, shade, cone of light on the counter
	var base := Vector2(1006, 706)
	_ellipse(base, 38, 10, UI.INK)
	draw_rect(Rect2(base.x - 5, base.y - 104, 10, 104), UI.INK)
	var head := Vector2(946, 606)
	draw_line(Vector2(base.x, base.y - 104), head, UI.INK, 7.0)
	var shade := PackedVector2Array([head + Vector2(-24, -14), head + Vector2(24, -14), head + Vector2(52, 26), head + Vector2(-52, 26)])
	draw_colored_polygon(shade, UI.INK)
	draw_polyline(PackedVector2Array([head + Vector2(-52, 26), head + Vector2(52, 26)]), UI.CREAM, 3.0)
	# light cone
	var lp := PackedVector2Array([head + Vector2(-40, 24), head + Vector2(40, 24), Vector2(820, 720), Vector2(380, 720)])
	draw_colored_polygon(lp, Color(UI.CREAM.r, UI.CREAM.g, UI.CREAM.b, 0.07))
	_ellipse(Vector2(600, 700), 230, 30, Color(UI.CREAM.r, UI.CREAM.g, UI.CREAM.b, 0.05))
	# --- mug, with steam
	var mug := Rect2(44, 648, 46, 44)
	draw_rect(mug, UI.CREAM)
	draw_rect(Rect2(mug.position.x, mug.position.y, mug.size.x, 6), UI.RED)
	draw_rect(Rect2(mug.position.x + mug.size.x, mug.position.y + 12, 10, 20), UI.CREAM)
	draw_rect(Rect2(mug.position.x + mug.size.x + 4, mug.position.y + 16, 4, 12), UI.OLIVE_D)
	_ellipse(Vector2(67, 648), 23, 6, UI.INK)
	for i in 3:
		var ph := fmod(t * 0.5 + i * 0.33, 1.0)
		var sx := 58.0 + i * 9.0 + sin(t * 1.4 + i) * 5.0
		var sy := 642.0 - ph * 60.0
		draw_circle(Vector2(sx, sy), 3.0 * (1.0 - ph) + 1.0, Color(UI.CREAM.r, UI.CREAM.g, UI.CREAM.b, 0.22 * (1.0 - ph)))
	# --- paper tray with a stack of blank forms
	draw_rect(Rect2(150, 676, 130, 30), UI.NAVY3)
	draw_rect(Rect2(150, 672, 130, 6), UI.INK)
	for i in 3:
		draw_rect(Rect2(158 + i * 3, 660 - i * 5, 112, 8), UI.PAPER)
	# --- ink pad and a rubber stamp lying on its side
	draw_rect(Rect2(300, 690, 58, 22), UI.INK)
	draw_rect(Rect2(304, 688, 50, 8), UI.RED)
	draw_rect(Rect2(372, 694, 74, 14), UI.INK)
	draw_rect(Rect2(446, 690, 16, 22), UI.OLIVE_D)
