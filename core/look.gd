class_name Look
extends RefCounted
## A look is one integer in [0, 10000): face, hair, glasses and body (10 options each), decoded in O(1).
## Hat, eyes, brows, skin tone, hair colour, age and mood are further independent slots on top,
## so there are millions of distinct people from about 90 drawn parts.
const TOTAL := 10000

static func decode(i: int) -> Dictionary:
	var n := posmod(i, TOTAL)
	return {"face": n % 10, "hair": (n / 10) % 10, "glasses": (n / 100) % 10, "body": (n / 1000) % 10}

static func encode(face: int, hair: int, glasses: int, body: int) -> int:
	return face + hair * 10 + glasses * 100 + body * 1000

const MOODS := ["neutral", "worried", "scared", "sad", "happy"]
