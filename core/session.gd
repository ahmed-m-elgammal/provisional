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
const FREE_WARNINGS := 2

func _init(shift_id: int, seed_value: int, career: String = "", ledger: String = Store.LEDGER) -> void:
	shift = DB.shift(shift_id)
	today = Validator.today_of(shift)
	career_id = career
	ledger_path = ledger
	queue = Gen.make_queue(seed_value, shift)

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
		if warnings < FREE_WARNINGS:
			warnings += 1; penalty = "warning"
		else:
			citations += 1; penalty = "citation"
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
