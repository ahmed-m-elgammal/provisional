class_name Home
extends RefCounted
## What the wage goes home to. Expenses are data; the balance lives on the career.

static func expenses(shift_id: int) -> Array:
	var ex: Dictionary = DB.json("home")["expenses"]
	for id in range(shift_id, 0, -1):
		if ex.has(str(id)):
			return ex[str(id)]
	return []

## Applies one shift's wage and expenses to the career. Returns a summary for the debrief.
static func apply(career: Dictionary, shift_id: int, wage: int = 0) -> Dictionary:
	var items := expenses(shift_id)
	var total := 0
	for it in items:
		total += int(it["cost"])
	var before := int(career.get("balance", 10))
	var after := before + wage - total
	career["balance"] = after
	return {"items": items, "total": total, "wage": wage, "before": before, "after": after, "debt": after < 0}
