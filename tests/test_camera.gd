extends SceneTree
var game: Node3D
var checks := 0
var failures := 0

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var last_max := 0.0
	for dimensions in [Vector2i(6, 8), Vector2i(10, 14), Vector2i(16, 24)]:
		game = load("res://scenes/main.tscn").instantiate()
		game.columns = dimensions.x
		game.rows = dimensions.y
		game.hazards = 8
		root.add_child(game)
		await process_frame
		game.start_game()
		await process_frame
		var rig: MeadowCamera = game.camera_rig
		check(is_equal_approx(rig.min_distance, 8.8), "Fixed near limit independent of size")
		check(rig.max_distance > last_max, "Overview grows with board")
		last_max = rig.max_distance
		rig.zoom_by(0.00001, Vector2(215, 430))
		check(is_equal_approx(rig.distance, 8.8), "Cannot zoom past near stop")
		check(is_equal_approx(game.camera.fov, rad_to_deg(2 * atan(36.0 / 70))), "Lens stays 35 mm")
		# Real pinch events, then last-finger drift/release: never opens/flags.
		rig.reset_view()
		touch(Vector2(150, 450), true, 0)
		touch(Vector2(280, 450), true, 1)
		drag(Vector2(315, 450), 1)
		check(rig.distance < 9.9, "Pinch spread zooms in")
		touch(Vector2(315, 450), false, 1)
		drag(Vector2(170, 460), 0)
		touch(Vector2(170, 460), false, 0)
		check(not game.board.generated and game.board.flags_used == 0, "Pinch never reveals or flags")
		# Excess fingers and OS cancellation clear without a stuck gesture.
		touch(Vector2(150, 450), true, 0)
		touch(Vector2(260, 450), true, 1)
		touch(Vector2(220, 480), true, 2)
		touch(Vector2(220, 480), false, 2, true)
		check(game.touches.is_empty() and game.pointer == -99, "Canceled multi-touch clears all fingers")
		touch(Vector2(150, 450), false, 0)
		touch(Vector2(260, 450), false, 1)
		# Desktop wheel, and one-finger drag cannot mutate board.
		wheel(MOUSE_BUTTON_WHEEL_DOWN)
		check(rig.distance > 8.8, "Mouse wheel zoom out")
		rig.zoom_by(0.00001, Vector2(215, 430))
		var before: Vector3 = rig.target
		touch(Vector2(200, 430), true, 0)
		drag(Vector2(260, 490), 0)
		touch(Vector2(260, 490), false, 0)
		if dimensions.x > 6:
			check(rig.target.distance_to(before) > 0.1, "Large board pans with one finger")
		check(not game.board.generated and game.board.flags_used == 0, "Pan never reveals or flags")
		for i in 30:
			rig.pan(Vector2(100, 300), Vector2(900, 1200))
		check(absf(rig.target.x) < dimensions.x * 0.5 and absf(rig.target.z) < dimensions.y * 0.5 + 2.0, "Pan stays within board and rear tree margin")
		# Every board corner must be reachable at the closest permitted zoom.
		for corner in [0, dimensions.x - 1, (dimensions.y - 1) * dimensions.x, dimensions.x * dimensions.y - 1]:
			var world: Vector3 = game.cell_position(corner)
			rig.target = Vector3(signf(world.x) * 100, 0, signf(world.z) * 100)
			rig.pan(Vector2(215, 430), Vector2(215, 430))
			check(rig.play_rect.has_point(game.camera.unproject_position(world + Vector3(0, 0.08, 0))), "Corner reachable at closest zoom")
		# The back row can now be brought down to a normal reading distance.
		rig.target = Vector3(0, 0, -100)
		rig.pan(Vector2(215, 430), Vector2(215, 430))
		var back_center := Vector3(0, 0.08, -(dimensions.y - 1) * 0.5)
		var back_screen: Vector2 = game.camera.unproject_position(back_center)
		check(back_screen.y >= rig.play_rect.position.y + rig.play_rect.size.y * 0.44, "Top row reaches middle of play area")
		check(is_equal_approx(rig.distance, 8.8), "Extra upward pan does not bypass zoom limit")
		if dimensions.x == 10:
			await capture("camera-top-row-close")
		# Clicking a visible cell after moving still hits its own rule index.
		var picked := -1
		for i in game.board.cells.size():
			var screen: Vector2 = game.camera.unproject_position(game.cell_position(i) + Vector3(0, 0.08, 0))
			if rig.play_rect.has_point(screen) and not game.hud.blocks_board(screen):
				check(game.cell_at_screen(screen) == i, "Ray picking follows camera")
				picked = i
		check(picked >= 0, "Reachable cells after edge pan")
		if dimensions.x == 10:
			await capture("camera-large-close")
		rig.zoom_by(10000, Vector2(120, 380))
		check(is_equal_approx(rig.distance, rig.max_distance), "Far stop is clamped")
		check(rig.target.is_equal_approx(rig.home), "Full overview recenters")
		for i in game.board.cells.size():
			var screen: Vector2 = game.camera.unproject_position(game.cell_position(i))
			check(rig.play_rect.has_point(screen), "Every cell visible in overview")
		# Overview button works through touch, not a direct signal.
		rig.zoom_by(0.5, Vector2(215, 430))
		touch(game.hud.overview_button.get_global_rect().get_center(), true, 0)
		touch(game.hud.overview_button.get_global_rect().get_center(), false, 0)
		await process_frame
		check(is_equal_approx(rig.distance, rig.max_distance), "Touch overview button")
		if dimensions.x == 10:
			await capture("camera-large-overview")
		# Regression: real drag gestures must bring the tree's foot to half the
		# actual screen at minimum, initial AND maximum zoom (formerly locked).
		for zoom in [rig.min_distance, rig.start_distance, rig.max_distance]:
			rig.overview()
			rig.zoom_by(zoom / rig.distance, Vector2(215, 430))
			for gesture in 4:
				touch(Vector2(215, 400), true, 0)
				drag(Vector2(215, 600), 0)
				touch(Vector2(215, 600), false, 0)
			var tree_screen: Vector2 = game.camera.unproject_position(game.tree_actor.position)
			check(tree_screen.y >= root.get_visible_rect().size.y * 0.5 - 1, "Tree reaches screen midpoint via actual drags at every zoom")
			check(tree_screen.y < root.get_visible_rect().size.y * 0.5 + 12, "Upper pan still has a stable stop")
			check(is_equal_approx(rig.distance, zoom), "Dragging does not bypass zoom limits")
			check(not game.board.generated and game.board.flags_used == 0, "Rear pan does not reveal or flag")
			if dimensions.x == 10 and is_equal_approx(zoom, rig.start_distance):
				await capture("camera-tree-at-half-screen")
		# Resize-aware fitting with the same fixed near stop.
		rig.set_play_rect(Rect2(30, 270, 370, 350))
		rig.overview()
		for x in [-dimensions.x * 0.5, dimensions.x * 0.5]:
			for z in [-dimensions.y * 0.5, dimensions.y * 0.5]:
				check(rig.play_rect.has_point(game.camera.unproject_position(Vector3(x, 0.08, z))), "Fit adapts to safe play area")
		print("CAMERA board ", dimensions, " distance range ", rig.min_distance, "..", rig.max_distance)
		game.queue_free()
		await process_frame
	print("CAMERA: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

func touch(at: Vector2, pressed: bool, index: int, canceled: bool = false) -> void:
	var e := InputEventScreenTouch.new()
	e.position = at
	e.pressed = pressed
	e.index = index
	e.canceled = canceled
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func drag(at: Vector2, index: int) -> void:
	var e := InputEventScreenDrag.new()
	e.position = at
	e.index = index
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func wheel(button: MouseButton) -> void:
	var e := InputEventMouseButton.new()
	e.position = Vector2(215, 430)
	e.global_position = e.position
	e.button_index = button
	e.pressed = true
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func capture(name_value: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/qa/" + name_value + ".png")
