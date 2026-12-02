class_name Validator
extends RefCounted
## Fairness validator: every case must have exactly one correct ruling, deducible from what is on the desk.

static func today_of(shift: Dictionary) -> int:
	return Cal.make(int(shift["today"]["d"]), int(shift["today"]["m"]))

## Returns a list of problems. Empty means the case is fair.
static func check(c: Dictionary, shift: Dictionary) -> Array:
	var errs: Array = []
	var today := today_of(shift)
	var r := Evaluator.evaluate(c, shift["active"], today, shift.get("bulletin", []))
	var want: String = c["intended"]
	var n: int = r["violations"].size()
	if want == "":
		if n != 0:
			errs.append("honest case breaks %d rules" % n)
	else:
		if n != 1:
			errs.append("flawed case breaks %d rules (want 1)" % n)
		elif r["violations"][0]["id"] != want:
			errs.append("wrong rule fires: " + str(r["violations"][0]["id"]))
	var docs: Dictionary = c["docs"]
	for v in r["violations"]:
		for f in v["fields"]:
			var parts: PackedStringArray = f.split(".")
			if parts[0] == "passport" and parts[1] == "nationality":
				continue
			if not docs.has(parts[0]):
				errs.append("clue on missing doc " + f)
			elif parts[1] != "photo" and not docs[parts[0]].has(_key(parts[1])):
				errs.append("clue field absent " + f)
	if docs["passport"]["name"] == "" or docs["permit"]["name"] == "":
		errs.append("empty name")
	return errs

static func _key(f: String) -> String:
	return "nation" if f == "nationality" else f
