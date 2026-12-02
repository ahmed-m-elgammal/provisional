class_name Cal
extends RefCounted
## Fictional calendar: 12 months of 30 days, Concord Year 41.
const MONTHS := ["JAN","FEB","MAR","APR","MAY","JUN","JUL","AUG","SEP","OCT","NOV","DEC"]

static func make(d: int, m: int, y: int = 41) -> int:
	return y * 360 + (m - 1) * 30 + (d - 1)

static func fmt(o: int) -> String:
	var y := floori(float(o) / 360.0)
	var rem := posmod(o, 360)
	var m := rem / 30
	var d := rem % 30 + 1
	return "%02d %s %02d" % [d, MONTHS[m], posmod(y, 100)]
