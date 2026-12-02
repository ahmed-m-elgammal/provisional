class_name Session
extends RefCounted
## One shift. Pure logic, no UI: the desk screen and the tests both drive this.
var shift: Dictionary
var today: int
var queue: Array = []
var index := 0
var career_id := ""
var ledger_path := Store.LEDGER
var results: Array = []
var warnings := 0
var citations := 0
var seed_value := 0
var strict := false  # an inspection twist: no free warnings for the rest of the shift
var patience_factor := 1.0  # a rush twist squeezes every remaining patience bar
var tools_off: Array = []  # a blackout twist kills the magnifier lamp
var twist_fired := false
const FREE_WARNINGS := 2

func _init(shift_id: int, seed_value_: int, career: String = "", ledger: String = Store.LEDGER) -> void:
	shift = DB.shift(shift_id)
	today = Validator.today_of(shift)
	career_id = career
	ledger_path = ledger
	seed_value = seed_value_
	queue = Gen.make_queue(seed_value, shift)

## Mid-shift twist. The desk calls this before showing each applicant; when the
## twist's index arrives it fires once. Rule-changing twists regenerate the rest
## of the queue under the new rules, so every case stays fair by construction.
## Returns the twist dict when it fires, {} otherwise.
func check_twist() -> Dictionary:
	if twist_fired:
		return {}
	var tw: Dictionary = shift.get("twist", {})
	if tw.is_empty() or index < int(tw["at"]):
		return {}
	twist_fired = true
	match String(tw["type"]):
		"bulletin":
			shift = shift.duplicate(true)
			shift["bulletin"] = (shift.get("bulletin", []) as Array) + (tw.get("names", []) as Array)
			_regen_rest()
		"addendum":
			shift = shift.duplicate(true)
			(shift["active"] as Array).append(String(tw["rule"]))
			_regen_rest()
		"surge":
			shift = shift.duplicate(true)
			shift["count"] = int(shift["count"]) + int(tw.get("add", 3))
			_regen_rest()
		"inspection":
			strict = true
		"rush":
			patience_factor = 0.6
		"blackout":
			tools_off.append("magnifier")
	return tw

func _regen_rest() -> void:
	var rest := Gen.make_queue(seed_value, shift)
	queue = queue.slice(0, index) + rest.slice(index)

func done() -> bool:
	return index >= queue.size()

func current() -> Dictionary:
	return queue[index]

func expected() -> Dictionary:
	return Evaluator.evaluate(current(), shift["active"], today, shift.get("bulletin", []))

## ruling: admit|deny|detain|walked. code: reason code for deny/detain. flags: fields the clerk marked.
func rule(ruling: String, code: String = "", flags: Array = []) -> Dictionary:
	var c := current()
	var e := expected()
	var ok: bool = (ruling == e["ruling"]) and (ruling == "admit" or code == e["code"])
	var penalty := "none"
	if not ok:
		if strict or warnings >= FREE_WARNINGS:
			citations += 1; penalty = "citation"
		else:
			warnings += 1; penalty = "warning"
	var res := {"id": c["id"], "char": c["char"], "name": c["docs"]["passport"]["name"], "ruling": ruling, "code": code,
		"expected": e["ruling"], "expected_code": e["code"], "correct": ok, "penalty": penalty,
		"clues": e["violations"].map(func(v): return v["clue"]), "flags": flags}
	results.append(res)
	Ledger.append(ledger_path, {"event": "ruling", "career_id": career_id, "shift": int(shift["id"]), "applicant": c["id"],
		"char": c["char"], "name": res["name"], "ruling": ruling, "code": code, "correct": ok})
	index += 1
	return res

func summary() -> Dictionary:
	var n := results.size()
	var good := 0
	for r in results:
		if r["correct"]:
			good += 1
	var acc := 100.0 * good / maxf(1.0, float(n))
	var grade := "D"
	if acc >= 90.0: grade = "A"
	elif acc >= 75.0: grade = "B"
	elif acc >= 60.0: grade = "C"
	return {"shift": int(shift["id"]), "total": n, "correct": good, "accuracy": acc, "grade": grade,
		"warnings": warnings, "citations": citations, "wage": maxi(0, good * 5 - citations * 10)}
