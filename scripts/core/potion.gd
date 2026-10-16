class_name PotionScore
extends RefCounted

const CAPACITY := 5
var drops := 0
var bottles := 0
var score := 0

func add_ingredient() -> bool:
	score += 100
	drops += 1
	if drops == CAPACITY:
		drops = 0
		bottles += 1
		score += 500
		return true
	return false
