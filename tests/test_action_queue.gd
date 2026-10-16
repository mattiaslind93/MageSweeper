extends SceneTree
## Quick touches must retain their original intent across animation, reveal
## flood, flag changes, pause, loss and restart. Uses the real controller/actors.
var game: Node3D
var failures := 0
var checks := 0
var executed: Array[Dictionary] = []

func _initialize() -> void:
	call_deferred("run")
func check(value: bool, caption: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(caption)
func fresh() -> void:
	game.new_round(42)
	game.board.generate(21)
	game._sync()
	executed.clear()
func numbered_safe() -> Array[int]:
	var cells: Array[int] = []
	for i in game.board.cells.size():
		var cell: Dictionary = game.board.cells[i]
		if not cell.hazard and cell.adjacent > 0:
			cells.append(i)
	return cells
func tap(index: int) -> void:
	var at: Vector2 = game.camera.unproject_position(game.cell_position(index) + Vector3(0, 0.08, 0))
	for pressed in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = at
		e.pressed = pressed
		e.index = 0
		game._input(e)
func idle() -> void:
	var deadline := Time.get_ticks_msec() + 12000
	await process_frame
	while game.busy and Time.get_ticks_msec() < deadline:
		await process_frame
	check(not game.busy, "Queue drains without a stranded coroutine")
func shot(caption: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/qa/" + caption + ".png")
func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await RenderingServer.frame_post_draw
	game.set_process_input(false) # Isolate native user clicks; feed actual touch events above.
	game.start_game()
	game.sound.muted = true
	game.action_executed.connect(func(index: int, kind: String): executed.append({"index": index, "kind": kind}))
	fresh()
	var cells := numbered_safe()
	check(cells.size() >= 5, "Fixture has five independent numbered safe cells")
	for i in 5:
		tap(cells[i])
	check(game.busy and game.action_queue.size() == 4, "Five rapid taps accepted before first animation completes")
	check(game.hud.queued_actions == 4, "HUD counts pending actions")
	for i in 5:
		check(game.tiles[cells[i]].queue_marker.visible, "Each queued destination has visible feedback")
	tap(cells[0])
	tap(cells[3])
	check(game.action_queue.size() == 4, "Duplicate taps never double-enqueue")
	await shot("living-queued")
	await idle()
	check(executed.size() == 5, "Every independent tap executes")
	for i in mini(5, executed.size()):
		check(executed[i].index == cells[i] and executed[i].kind == "reveal", "Execution preserves touch order")
	check(game.hud.queued_actions == 0 and game.active_index == -1, "Queue feedback clears on completion")
	# Pausing freezes actor and queue, then resumes the same action.
	fresh()
	tap(cells[0]); tap(cells[1]); tap(cells[2])
	await create_timer(0.08).timeout
	game.hud.set_paused(true)
	var at: Vector3 = game.witch.position
	var pending: int = game.action_queue.size()
	await create_timer(0.25).timeout
	check(paused and game.witch.position.is_equal_approx(at), "Pause freezes active movement")
	tap(cells[3])
	check(game.action_queue.size() == pending and executed.is_empty(), "Paused taps never enter queue")
	game.hud.set_paused(false)
	await idle()
	check(executed.size() == 3, "Unpause resumes all three intentions")
	# Flag changes are revalidated when a command reaches the front.
	fresh()
	tap(cells[0]); tap(cells[1])
	game.place_wisp(cells[1])
	await idle()
	check(executed.size() == 1 and game.board.cells[cells[1]].flag and not game.board.cells[cells[1]].open, "Flagged pending reveal is skipped")
	# A queued hidden tile opened by flood must not turn into a collection/chord.
	fresh()
	game.board.cells[22].ingredient = true
	tap(21); tap(22)
	await idle()
	check(executed.size() == 1 and game.board.cells[22].open and not game.board.cells[22].collected, "Flood skips stale reveal without changing its intent")
	tap(22); tap(22); tap(22)
	await idle()
	check(game.potion.score == 100 and game.potion.drops == 1, "Repeated collection tap awards only once")
	# Restart while walking and while striking safely releases killed tweens.
	for during_slam in [false, true]:
		fresh()
		if during_slam:
			game.witch.position = game.cell_position(cells[0]) + Vector3(-0.25, 0, 0.26)
		tap(cells[0]); tap(cells[1])
		await create_timer(0.18 if during_slam else 0.02).timeout
		game.hud.set_paused(true)
		game.hud.restart_requested.emit()
		var restart_position: Vector3 = game.witch.position
		await create_timer(0.80).timeout
		check(not paused and not game.busy and game.action_queue.is_empty(), "Restart clears and unpauses active queue")
		check(not game.board.generated and executed.is_empty() and game.witch.position.is_equal_approx(restart_position), "Canceled old movement/slam cannot affect new round")
	# A root hit discards all remaining destinations before the falling leaves.
	fresh()
	var hazard := -1
	for i in game.board.cells.size():
		if game.board.cells[i].hazard:
			hazard = i
			break
	tap(hazard); tap(cells[0]); tap(cells[1])
	var previous_round: int = game.round_number
	var deadline := Time.get_ticks_msec() + 3000
	while not game.recovering and Time.get_ticks_msec() < deadline:
		await process_frame
	check(game.recovering and game.action_queue.is_empty(), "Root hit discards queue immediately")
	tap(cells[3])
	check(game.action_queue.is_empty(), "Recovery rejects further taps")
	await idle()
	check(game.round_number == previous_round + 1 and not game.board.generated and executed.size() == 1, "Loss never replays old taps into fresh round")
	# Mixer settings are independent; music position survives round reset.
	var music: Dictionary = game.sound.stems.music
	var player: AudioStreamPlayer = music.players[music.active]
	player.seek(12.0)
	game.new_round(42)
	check(player.get_playback_position() >= 11.9, "Round restart does not restart music")
	game.hud.volume_sliders.music.value = 0.17
	game.hud.volume_sliders.ambience.value = 0.34
	check(is_equal_approx(game.sound.levels.music, 0.17) and is_equal_approx(game.sound.levels.ambience, 0.34), "Separate pause sliders control separate stems")
	check(game.sound.MUSIC.get_length() > 239 and game.sound.AMBIENCE.get_length() > 1009, "Complete supplied recordings are loaded")
	game.sound.muted = false
	player.seek(music.length - 2.8)
	await create_timer(0.15).timeout
	check(music.fade >= 0.0 and music.players[1 - music.active].playing, "End-of-recording starts overlapping crossfade")
	var old_player: int = music.active
	await create_timer(3.15).timeout
	check(music.active != old_player and music.fade < 0.0 and music.players[music.active].playing, "Crossfade hands over to next seamless loop")
	game.sound.muted = true
	for stem: Dictionary in game.sound.stems.values():
		for audio: AudioStreamPlayer in stem.players:
			check(audio.volume_db < -80, "Mute silences both streams of each stem")
	game.free()
	await create_timer(0.2).timeout
	print("ACTION QUEUE / PAUSE / AUDIO: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
