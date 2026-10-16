extends SceneTree
var checks := 0
var failures := 0

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func _initialize() -> void:
	for seed_value in 200:
		var board := MeadowBoard.new(6, 8, 8, seed_value)
		var first := seed_value % 48
		var result := board.reveal(first)
		check(result.hit == -1 and board.cells[first].adjacent == 0, "First reveal must open a zero")
		var total := 0
		for i in board.cells.size():
			if board.cells[i].hazard:
				total += 1
			var expected := 0
			# Independent coordinate-based adjacency reference.
			for j in board.cells.size():
				@warning_ignore("integer_division")
				var near: bool = abs(i % 6 - j % 6) <= 1 and abs(i / 6 - j / 6) <= 1
				if i != j and near and board.cells[j].hazard:
					expected += 1
			check(board.cells[i].adjacent == expected, "Neighbour count seed %d cell %d" % [seed_value, i])
			check(not (board.cells[i].open and board.cells[i].hazard), "Flood fill cannot open hazard")
		check(total == 8, "Exact hazard count")
		# Solving by oracle verifies win threshold independent of flags/ingredients.
		for i in board.cells.size():
			if not board.cells[i].hazard:
				board.reveal(i)
		check(board.won and board.revealed_count == 40 and not board.lost, "Win requires all and only safe cells")
		check(board.flags_used == 0, "Winning never requires flags")
		var collected := 0
		for i in board.cells.size():
			if board.collect(i):
				collected += 1
				check(not board.collect(i), "Cannot collect twice")
		check(collected >= 0 and board.won, "Post-win berries do not affect victory")
	var flags := MeadowBoard.new()
	for i in 8:
		check(flags.toggle_flag(i), "Place up to cap")
	check(not flags.toggle_flag(8) and flags.flags_used == 8, "Cap enforced")
	check(flags.reveal(0).opened.is_empty() and not flags.generated, "Flag blocks first reveal")
	check(flags.toggle_flag(0) and flags.flags_used == 7, "Reclaim flag")
	check(flags.toggle_flag(8), "Reclaimed wisp available")
	check(not flags.toggle_flag(-1) and not flags.toggle_flag(99), "Invalid flags safe")
	check(flags.reveal(-1).opened.is_empty(), "Invalid reveal safe")
	# Hand-authored 4x4 fixture: two roots, open numbered cell at (1,1).
	var good := fixture()
	good.toggle_flag(0)
	good.toggle_flag(2)
	var chord := good.chord(5)
	check(chord.hit == -1 and chord.opened.size() > 0, "Correct chord opens neighbours")
	var bad := fixture()
	bad.toggle_flag(0)
	bad.toggle_flag(1) # right count, wrong position
	check(bad.chord(5).hit == 2 and bad.lost, "Incorrect chord hits hazard")
	check(bad.reveal(15).opened.is_empty() and not bad.toggle_flag(4), "Lost board is immutable")
	var no_chord := fixture()
	check(no_chord.chord(5).opened.is_empty(), "Insufficient flags cannot chord")
	var score := PotionScore.new()
	for i in 4:
		check(not score.add_ingredient(), "Partial bottle")
	check(score.score == 400 and score.drops == 4, "Partial potion tally")
	check(score.add_ingredient() and score.score == 1000 and score.bottles == 1 and score.drops == 0, "Full potion bonus and reset")
	print("RULES: %d checks; %d failures; 200 seeded boards" % [checks, failures])
	quit(1 if failures else 0)

func fixture() -> MeadowBoard:
	var b := MeadowBoard.new(4, 4, 2, 1)
	b.generated = true
	b.cells[0].hazard = true
	b.cells[2].hazard = true
	for i in 16:
		for n in b.neighbours(i):
			if b.cells[n].hazard:
				b.cells[i].adjacent += 1
	b.cells[5].open = true
	b.revealed_count = 1
	return b
