class_name MeadowBoard
extends RefCounted
## Pure rules. No scene, input, sound, animation or timing dependencies.
## First reveal reserves the selected cell AND its neighbours.

var width: int
var height: int
var hazard_count: int
var cells: Array[Dictionary] = []
var generated := false
var lost := false
var won := false
var revealed_count := 0
var flags_used := 0
var rng := RandomNumberGenerator.new()

func _init(columns: int = 6, rows: int = 8, hazards: int = 8, seed_value: int = -1) -> void:
	assert(columns >= 4 and rows >= 4 and hazards > 0 and hazards <= columns * rows - 9)
	width = columns
	height = rows
	hazard_count = hazards
	if seed_value < 0:
		rng.randomize()
	else:
		rng.seed = seed_value
	for i in width * height:
		cells.append({"hazard": false, "open": false, "flag": false, "adjacent": 0, "ingredient": false, "collected": false})

func index_at(column: int, row: int) -> int:
	if column < 0 or row < 0 or column >= width or row >= height:
		return -1
	return row * width + column

func neighbours(index: int) -> Array[int]:
	var result: Array[int] = []
	@warning_ignore("integer_division")
	var row: int = index / width
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var other := index_at(index % width + dx, row + dy)
			if other >= 0 and other != index:
				result.append(other)
	return result

func generate(first: int) -> void:
	var protected := neighbours(first)
	protected.append(first)
	var candidates: Array[int] = []
	for i in cells.size():
		if not protected.has(i):
			candidates.append(i)
	# Fisher-Yates using our seeded RNG, independent of the global random state.
	for i in range(candidates.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := candidates[i]
		candidates[i] = candidates[j]
		candidates[j] = tmp
	for i in hazard_count:
		cells[candidates[i]].hazard = true
	for i in cells.size():
		var count := 0
		for n in neighbours(i):
			if cells[n].hazard:
				count += 1
		cells[i].adjacent = count
		cells[i].ingredient = not cells[i].hazard and rng.randf() < 0.20
	generated = true

func toggle_flag(index: int) -> bool:
	if index < 0 or index >= cells.size() or lost or won or cells[index].open:
		return false
	if not cells[index].flag and flags_used >= hazard_count:
		return false
	cells[index].flag = not cells[index].flag
	flags_used += 1 if cells[index].flag else -1
	return true

func reveal(index: int) -> Dictionary:
	var result := {"opened": [], "hit": -1, "won": won}
	if index < 0 or index >= cells.size() or lost or won or cells[index].flag:
		return result
	if not generated:
		generate(index)
	if cells[index].open:
		return chord(index)
	return _open_many([index])

func chord(index: int) -> Dictionary:
	var empty := {"opened": [], "hit": -1, "won": won}
	if index < 0 or index >= cells.size() or lost or won or not cells[index].open or cells[index].adjacent == 0:
		return empty
	var marked := 0
	var candidates: Array[int] = []
	for n in neighbours(index):
		if cells[n].flag:
			marked += 1
		elif not cells[n].open:
			candidates.append(n)
	if marked != cells[index].adjacent:
		return empty
	return _open_many(candidates)

func _open_many(indices: Array) -> Dictionary:
	var result := {"opened": [], "hit": -1, "won": false}
	var queue := indices.duplicate()
	var cursor := 0
	while cursor < queue.size():
		var i: int = queue[cursor]
		cursor += 1
		if cells[i].open or cells[i].flag:
			continue
		if cells[i].hazard:
			lost = true
			result.hit = i
			return result
		cells[i].open = true
		revealed_count += 1
		result.opened.append(i)
		if cells[i].adjacent == 0:
			for n in neighbours(i):
				if not cells[n].open and not cells[n].flag:
					queue.append(n)
	won = revealed_count == width * height - hazard_count
	result.won = won
	return result

func collect(index: int) -> bool:
	if index < 0 or index >= cells.size() or lost:
		return false
	var cell := cells[index]
	if not cell.open or not cell.ingredient or cell.collected:
		return false
	cell.collected = true
	return true
