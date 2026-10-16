extends SceneTree
## Run with a real renderer to exercise UI, pointer events, animation and effects.
var game: Node3D
var failures := 0
var checks := 0

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await capture("01-start")
	touch(game.hud.start_button.get_global_rect().get_center(), true, 0)
	touch(game.hud.start_button.get_global_rect().get_center(), false, 0)
	await process_frame
	game.new_round(42)
	check(game.started and not game.hud.intro, "Start button")
	# Every projected cell must map back to itself and be outside HUD blocks.
	for i in 48:
		var at: Vector2 = point(i)
		check(game.cell_at_screen(at) == i, "Projection %d" % i)
		check(not game.hud.blocks_board(at), "Cell %d not obscured by HUD" % i)
	# Drag cancellation and touch cancellation cannot reveal.
	touch(point(21), true, 0)
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = point(23)
	Input.parse_input_event(drag)
	Input.flush_buffered_events()
	touch(point(23), false, 0)
	check(not game.board.generated, "Drag cancels reveal")
	game.camera_rig.reset_view()
	touch(point(21), true, 0)
	var canceled := InputEventScreenTouch.new()
	canceled.index = 0
	canceled.position = point(21)
	canceled.canceled = true
	Input.parse_input_event(canceled)
	Input.flush_buffered_events()
	check(not game.board.generated and game.pointer == -99, "Canceled touch clears state")
	# Multi-touch consumes the whole gesture, including the last finger release.
	touch(point(21), true, 0)
	touch(point(22), true, 1)
	touch(point(22), false, 1)
	check(not game.board.generated, "Ignore secondary touch")
	touch(point(21), false, 0)
	check(not game.board.generated, "Pinch releases cannot reveal")
	touch(point(21), true, 0)
	touch(point(21), false, 0)
	await idle()
	check(game.board.generated and not game.board.lost and game.board.revealed_count > 1, "Touch reveal and flood fill")
	await capture("02-clearing")
	# Flag via long touch; release must not reveal.
	var hidden := first_hidden()
	touch(point(hidden), true, 0)
	# Input uses monotonic wall time. A render timer can reach 0.52 simulated
	# seconds before 0.45 wall seconds during initial shader compilation / frame
	# delta smoothing. Measure the same clock as a real held finger.
	var hold_started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - hold_started < 320:
		await process_frame
	check(not game.board.cells[hidden].flag, "Long touch does not mark early")
	while not game.held and Time.get_ticks_msec() - hold_started < 750:
		await process_frame
	touch(point(hidden), false, 0)
	check(game.board.cells[hidden].flag and not game.board.cells[hidden].open, "Long touch marks once")
	# Right-click returns the same wisp.
	mouse(point(hidden), MOUSE_BUTTON_RIGHT, true)
	await process_frame
	check(not game.board.cells[hidden].flag, "Desktop right click reclaims")
	# Bag drag places one.
	touch(game.hud.bag_rect.get_center(), true, 0)
	drag = InputEventScreenDrag.new()
	drag.index = 0
	drag.position = point(hidden)
	Input.parse_input_event(drag)
	Input.flush_buffered_events()
	touch(point(hidden), false, 0)
	check(game.board.cells[hidden].flag, "Drag from wisp bag")
	game.place_wisp(hidden)
	# Mode + desktop left click.
	game.hud.mode_button.button_pressed = true
	game.hud.mode_button.pressed.emit()
	mouse(point(hidden), MOUSE_BUTTON_LEFT, true)
	mouse(point(hidden), MOUSE_BUTTON_LEFT, false)
	await process_frame
	check(game.board.cells[hidden].flag, "Mark mode desktop click")
	game.place_wisp(hidden)
	game.hud.mode_button.button_pressed = false
	game.hud.mode_button.pressed.emit()
	# Collect a naturally generated revealed berry; reveal one if needed.
	var berry := -1
	for i in 48:
		if game.board.cells[i].ingredient:
			berry = i
			if game.board.cells[i].open:
				break
	check(berry >= 0, "Seed has ingredient")
	if berry >= 0:
		if not game.board.cells[berry].open:
			game.act_on_cell(berry)
			await idle()
		game.act_on_cell(berry)
		await idle()
		check(game.potion.score == 100 and game.potion.drops == 1, "Berry collection reflected in UI")
	await capture("03-berry")
	# Trigger the real root -> shake -> rain -> fresh board flow.
	var root_index := -1
	for i in 48:
		if game.board.cells[i].hazard:
			root_index = i
			break
	var previous_round: int = game.round_number
	game.act_on_cell(root_index)
	await create_timer(1.5).timeout
	await capture("04-root-rain")
	await idle()
	check(game.round_number == previous_round + 1 and not game.board.generated and game.board.revealed_count == 0, "Fail automatically creates fresh round")
	check(game.potion.score == 0 and game.board.flags_used == 0 and not game.hud.locked, "Fail clears round score and wisps")
	# Play a complete real animated round, using oracle only in this test.
	game.new_round(123)
	game.act_on_cell(21)
	await idle()
	for i in 48:
		if not game.board.cells[i].hazard and not game.board.cells[i].open:
			game.act_on_cell(i)
			await idle()
	check(game.board.won and game.hud.won and not game.busy, "Win state")
	await capture("05-win")
	# Post-win bonus remains optional and playable.
	for i in 48:
		if game.board.cells[i].ingredient and not game.board.cells[i].collected:
			game.act_on_cell(i)
			await idle()
	check(game.potion.score >= 100 and game.board.won, "Optional post-win ingredient collection")
	check(game.potion.bottles > 0, "Full potion audiovisual path exercised")
	await capture("06-potion")
	touch(game.hud.pause_button.get_global_rect().get_center(), true, 0)
	touch(game.hud.pause_button.get_global_rect().get_center(), false, 0)
	await process_frame
	check(game.hud.pause_open and paused, "Pause opens before restart")
	touch(game.hud.restart_button.get_global_rect().get_center(), true, 0)
	touch(game.hud.restart_button.get_global_rect().get_center(), false, 0)
	await process_frame
	check(not game.board.generated and not game.hud.won, "Restart after win")
	# Let the final collection/impact particles finish before tearing down the tree.
	await create_timer(0.7).timeout
	check(game.effects.get_child_count() == 0, "Transient effects release their nodes")
	game.free()
	await create_timer(0.2).timeout
	print("PLAYTHROUGH: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

func point(index: int) -> Vector2:
	return game.camera.unproject_position(game.cell_position(index) + Vector3(0, 0.08, 0))

func first_hidden() -> int:
	for i in 48:
		if not game.board.cells[i].open:
			return i
	return -1

func touch(at: Vector2, pressed: bool, id: int) -> void:
	var e := InputEventScreenTouch.new()
	e.position = at
	e.pressed = pressed
	e.index = id
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func mouse(at: Vector2, button: MouseButton, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = at
	e.global_position = at
	e.button_index = button
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func idle() -> void:
	var deadline := Time.get_ticks_msec() + 10000
	await process_frame
	while game.busy and Time.get_ticks_msec() < deadline:
		await process_frame
	check(not game.busy, "Animation completed without stuck input")

func capture(name_value: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://build/qa")
	root.get_texture().get_image().save_png("res://build/qa/" + name_value + ".png")
