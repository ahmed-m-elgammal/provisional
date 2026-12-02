class_name Portrait
extends Control
## Modular portrait: flat shapes assembled from a parts dictionary. Same parts always give the same person.
## parts: face, skin, hair, hair_col, hat, collar, eyes, brows, mood, glasses
var parts: Dictionary = {}
var mono := false  # passport photo mode: one-ink duotone

const SKINS := [Color("e9d7b4"), Color("d8bb8c"), Color("c29a69"), Color("9c7650")]
const HAIRS := [Color("1a2238"), Color("3a4527"), Color("55575c"), Color("c9c4b3")]

func set_parts(p: Dictionary, as_photo: bool = false) -> void:
	parts = p
	mono = as_photo
	queue_redraw()

func _c(col: Color) -> Color:
	if not mono:
		return col
	var l := col.get_luminance()
	return Color("2b3320").lerp(Color("cfc9a8"), clampf(l * 1.25, 0.0, 1.0))

func _ell(center: Vector2, rx: float, ry: float, n: int = 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts

func _draw() -> void:
	if parts.is_empty():
		return
	var s := minf(size.x / 200.0, size.y / 240.0)
	draw_set_transform(Vector2((size.x - 200.0 * s) / 2.0, (size.y - 240.0 * s) / 2.0), 0.0, Vector2(s, s))
	var skin := _c(SKINS[int(parts["skin"]) % 4])
	var hair := _c(HAIRS[int(parts["hair_col"]) % 4])
	var line := _c(UI.INK)
	var coat := _c([UI.NAVY2, UI.OLIVE_D, Color("4a4f58"), UI.NAVY3][int(parts["collar"]) % 4])
	var accent := _c(UI.RED if int(parts["collar"]) % 2 == 0 else UI.CREAM)
	# shoulders and collar
	draw_polygon(PackedVector2Array([Vector2(10, 240), Vector2(24, 190), Vector2(70, 168), Vector2(130, 168), Vector2(176, 190), Vector2(190, 240)]), PackedColorArray([coat]))
	# neck
	draw_rect(Rect2(82, 140, 36, 36), skin.darkened(0.12))
	match int(parts["collar"]) % 4:
		0: draw_polygon(PackedVector2Array([Vector2(70, 168), Vector2(100, 200), Vector2(88, 240), Vector2(60, 240), Vector2(52, 190)]), PackedColorArray([accent])); draw_polygon(PackedVector2Array([Vector2(130, 168), Vector2(100, 200), Vector2(112, 240), Vector2(140, 240), Vector2(148, 190)]), PackedColorArray([accent]))
		1: draw_polygon(PackedVector2Array([Vector2(74, 168), Vector2(126, 168), Vector2(100, 206)]), PackedColorArray([_c(UI.CREAM)]))
		2: draw_rect(Rect2(76, 160, 48, 20), _c(UI.CREAM))
		3: draw_polygon(PackedVector2Array([Vector2(60, 172), Vector2(100, 222), Vector2(140, 172), Vector2(128, 166), Vector2(100, 196), Vector2(72, 166)]), PackedColorArray([accent]))
	# face shape
	var f := int(parts["face"]) % 5
	var rx: float = [50.0, 46.0, 54.0, 44.0, 50.0][f]
	var ry: float = [62.0, 66.0, 58.0, 68.0, 60.0][f]
	var pts := _ell(Vector2(100, 100), rx, ry)
	if f == 3 or f == 1:  # squarer jaw
		for i in pts.size():
			if pts[i].y > 110.0:
				pts[i].x = 100.0 + (pts[i].x - 100.0) * 1.12
	draw_polygon(pts, PackedColorArray([skin]))
	# ears
	draw_circle(Vector2(100 - rx + 2, 104), 9, skin.darkened(0.06))
	draw_circle(Vector2(100 + rx - 2, 104), 9, skin.darkened(0.06))
	# hair
	var h := int(parts["hair"]) % 6
	match h:
		0: draw_polygon(_hair_cap(rx, 0.0), PackedColorArray([hair]))
		1:
			draw_polygon(_hair_cap(rx, 10.0), PackedColorArray([hair]))
			draw_rect(Rect2(100 - rx - 6, 90, 12, 58), hair); draw_rect(Rect2(100 + rx - 6, 90, 12, 58), hair)
		2: draw_polygon(_hair_cap(rx, -8.0), PackedColorArray([hair]))
		3:
			draw_polygon(_hair_cap(rx, 6.0), PackedColorArray([hair]))
			draw_polygon(PackedVector2Array([Vector2(52, 90), Vector2(40, 150), Vector2(66, 130)]), PackedColorArray([hair])); draw_polygon(PackedVector2Array([Vector2(148, 90), Vector2(160, 150), Vector2(134, 130)]), PackedColorArray([hair]))
		4:
			draw_circle(Vector2(100, 66), rx + 4, hair)  # bun / full
			draw_circle(Vector2(100, 28), 18, hair)
			draw_polygon(_ell(Vector2(100, 104), rx - 2, ry - 2), PackedColorArray([skin]))
		5: pass  # bald
	# eyes and brows
	var e := int(parts["eyes"]) % 3
	var mood := int(parts["mood"]) % 3
	for sx in [-1.0, 1.0]:
		var ex: float = 100.0 + sx * 20.0
		draw_rect(Rect2(ex - 9, 96, 18, 8 + e), _c(UI.CREAM))
		draw_circle(Vector2(ex + (sx * -1.5), 100), 3.4 + e * 0.4, line)
		var tilt: float = [0.0, 4.0, -4.0][mood] * sx * -1.0
		var by: float = [88.0, 85.0, 90.0][int(parts["brows"]) % 3]
		draw_line(Vector2(ex - 11, by + tilt), Vector2(ex + 11, by - tilt), line, 3.2 + int(parts["brows"]) % 3 * 0.6)
	# nose and mouth
	draw_line(Vector2(100, 104), Vector2(96, 122), line.lightened(0.2), 2.5)
	var my := 138.0
	match mood:
		0: draw_line(Vector2(88, my), Vector2(112, my), line, 3.0)
		1: draw_polyline(PackedVector2Array([Vector2(88, my + 3), Vector2(100, my - 2), Vector2(112, my + 3)]), line, 3.0)
		2: draw_polyline(PackedVector2Array([Vector2(88, my - 1), Vector2(100, my + 4), Vector2(112, my - 1)]), line, 3.0)
	if bool(parts["glasses"]):
		draw_arc(Vector2(80, 100), 13, 0, TAU, 20, line, 2.5)
		draw_arc(Vector2(120, 100), 13, 0, TAU, 20, line, 2.5)
		draw_line(Vector2(93, 98), Vector2(107, 98), line, 2.5)
	# hat
	var ht := int(parts["hat"])
	match ht:
		0:  # flat cap
			draw_polygon(PackedVector2Array([Vector2(48, 78), Vector2(60, 40), Vector2(140, 40), Vector2(152, 78), Vector2(100, 70)]), PackedColorArray([_c(UI.OLIVE_D)]))
			draw_polygon(PackedVector2Array([Vector2(46, 80), Vector2(100, 70), Vector2(154, 80), Vector2(150, 86), Vector2(50, 86)]), PackedColorArray([_c(UI.NAVY)]))
		1:  # officer cap
			draw_polygon(PackedVector2Array([Vector2(46, 70), Vector2(54, 30), Vector2(146, 30), Vector2(154, 70)]), PackedColorArray([_c(UI.NAVY3)]))
			draw_rect(Rect2(44, 66, 112, 12), _c(UI.INK))
			draw_circle(Vector2(100, 52), 7, _c(UI.RED))
		2:  # fur hat
			draw_polygon(_ell(Vector2(100, 58), 62, 30), PackedColorArray([_c(Color("55575c"))]))
			draw_rect(Rect2(44, 62, 112, 14), _c(Color("3d3f44")))
		3:  # scarf over head
			draw_polygon(PackedVector2Array([Vector2(44, 110), Vector2(52, 50), Vector2(100, 34), Vector2(148, 50), Vector2(156, 110), Vector2(138, 80), Vector2(100, 70), Vector2(62, 80)]), PackedColorArray([_c(UI.RED)]))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _hair_cap(rx: float, drop: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.append(Vector2(100 - rx - 4, 100 + drop))
	for i in range(0, 13):
		var a := PI + PI * i / 12.0
		pts.append(Vector2(100 + cos(a) * (rx + 6), 80 + sin(a) * 58))
	pts.append(Vector2(100 + rx + 4, 100 + drop))
	pts.append(Vector2(100 + rx - 6, 72 + drop * 0.3))
	pts.append(Vector2(100, 62 + drop * 0.4))
	pts.append(Vector2(100 - rx + 6, 72 + drop * 0.3))
	return pts
