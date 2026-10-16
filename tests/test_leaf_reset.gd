extends SceneTree
var failures := 0
var checks := 0
var game: Node3D

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for dimensions in [Vector2i(6, 8), Vector2i(10, 14)]:
		game = load("res://scenes/main.tscn").instantiate()
		game.columns = dimensions.x
		game.rows = dimensions.y
		root.add_child(game)
		await process_frame
		await RenderingServer.frame_post_draw
		# This test drives actions directly. Native wheel/trackpad gestures from
		# a person using the Mac must not move the camera during its assertions.
		# Real input is exercised separately by test_camera and test_playthrough.
		game.set_process_input(false)
		game.start_game()
		game.sound.muted = true
		game.new_round(42)
		var identities := snapshot_ids()
		for cycle in 2:
			game.board.reveal(dimensions.x + 1)
			game._sync()
			var opened: Array[int] = []
			var closed: Array[int] = []
			var root_index := -1
			for i in game.board.cells.size():
				if game.board.cells[i].open:
					opened.append(i)
				else:
					closed.append(i)
				if game.board.cells[i].hazard:
					root_index = i
			check(not opened.is_empty() and not closed.is_empty(), "Fixture has open and covered tiles")
			game.camera_rig.zoom_by(0.8, Vector2(215, 430))
			game.camera_rig.pan(Vector2(200, 420), Vector2(225, 450))
			var camera_before: Transform3D = game.camera.transform
			var prior_round: int = game.round_number
			game.act_on_cell(root_index)
			var timeout := Time.get_ticks_msec() + 8000
			while not game.tiles[opened[0]].cover_animating and Time.get_ticks_msec() < timeout:
				await process_frame
			check(game.tiles[opened[0]].cover_animating, "Real root sequence starts persistent leaf rain")
			var witch_before: Vector3 = game.witch.position
			check(game.busy and game.hud.locked and game.round_number == prior_round, "Next round waits until leaves have landed")
			for i in opened:
				var tile: MeadowTile = game.tiles[i]
				check(tile.leaves.visible and tile.cover_animating, "Opened tile reuses visible airborne leaf nodes")
				check(tile.leaf_nodes[0].position.y > tile.leaf_rest_transforms[0].origin.y + 2, "Same mesh starts above its own tile")
			for i in closed:
				var tile: MeadowTile = game.tiles[i]
				check(not tile.cover_animating, "Unopened cover never lifts or teleports")
				check_rest(tile)
			check(snapshot_ids() == identities, "No replacement leaves created at rain start")
			if dimensions.x == 6 and cycle == 0:
				await create_timer(0.95).timeout
				await capture("leaf-reset-falling")
			while game.busy and Time.get_ticks_msec() < timeout:
				await process_frame
			check(not game.busy and game.round_number == prior_round + 1, "One round begins after the landing barrier")
			check(not game.board.generated and game.board.revealed_count == 0, "Fresh hidden rules")
			check(game.camera.transform.is_equal_approx(camera_before), "Camera stays fixed while cover lands (%s, cycle %d, before %s, after %s)" % [dimensions, cycle, camera_before, game.camera.transform])
			check(game.witch.position.is_equal_approx(witch_before), "Witch stays put after landing")
			check(snapshot_ids() == identities, "Exactly the same leaves remain after reset")
			for tile in game.tiles:
				check_rest(tile)
				check(tile.leaves.visible and not tile.cover_animating, "Persistent cover is settled and visible")
				check(tile.number.text.is_empty() and not tile.ingredient.visible and not tile.wisp.visible, "No clues or ingredients draw over closed leaves")
			if dimensions.x == 6 and cycle == 0:
				await capture("leaf-reset-landed")
			await create_timer(0.2).timeout
			check(snapshot_ids() == identities, "Leaves are not freed after animation completion")
		# Explicit restart during rainfall safely cancels the old round continuation.
		game.new_round(123)
		game.board.reveal(dimensions.x + 1)
		game._sync()
		var hit := -1
		for i in game.board.cells.size():
			if game.board.cells[i].hazard:
				hit = i
				break
		game.act_on_cell(hit)
		var deadline := Time.get_ticks_msec() + 8000
		while not any_landing() and Time.get_ticks_msec() < deadline:
			await process_frame
		check(any_landing(), "Interruption happens during real rainfall")
		game.new_round(321)
		var explicit_round: int = game.round_number
		await create_timer(1.9).timeout
		check(game.round_number == explicit_round and not game.busy, "Canceled old rainfall cannot reset a newer round")
		for tile in game.tiles:
			check_rest(tile)
		game.queue_free()
		await create_timer(0.2).timeout
	print("LEAF RESET: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

func any_landing() -> bool:
	for tile in game.tiles:
		if tile.cover_animating:
			return true
	return false

func check_rest(tile: MeadowTile) -> void:
	for i in tile.leaf_nodes.size():
		check(tile.leaf_nodes[i].transform.is_equal_approx(tile.leaf_rest_transforms[i]), "Leaf lands at its original local position, rotation and scale")

func snapshot_ids() -> Array:
	var ids: Array = []
	for tile in game.tiles:
		for leaf in tile.leaf_nodes:
			ids.append(leaf.get_instance_id())
	return ids

func capture(name_value: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/qa/" + name_value + ".png")
