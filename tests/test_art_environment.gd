extends SceneTree
## Visual integration and rendered-leaf regression. Run with a real renderer.
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)

func run() -> void:
	var game: Node3D = load("res://scenes/legacy_3d.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.start_game()
	game.new_round(42)
	await create_timer(0.8).timeout
	check(game.has_node("AutumnForest/ContinuousForestSoil"), "Continuous forest floor loaded")
	check(game.tree_actor.visual.has_node("HeroTree"), "Authored tree is attached to the shake actor")
	for tile: MeadowTile in game.tiles:
		check(tile.leaf_nodes.size() == 15, "Fifteen separate leaves per heap")
		check(tile.leaf_batch.multimesh.instance_count == 15, "Every persistent leaf is rendered")
		check(tile.leaf_batch.multimesh.mesh == game.tiles[0].leaf_batch.multimesh.mesh, "Leaves share geometry across tiles")
	await capture("autumn-01-covered")
	await game.act_on_cell(21)
	game.place_wisp(0)
	await create_timer(0.3).timeout
	await capture("autumn-02-clearing")
	var tile: MeadowTile = game.tiles[21]
	tile.fall_cover_into_place()
	await create_timer(0.65).timeout
	for i in tile.leaf_nodes.size():
		var rendered := tile.leaf_batch.multimesh.get_instance_transform(i)
		check(rendered.origin.y > tile.leaf_rest_transforms[i].origin.y, "Rendered leaves fall individually")
	await capture("autumn-03-falling")
	if tile.cover_animating:
		await tile.cover_finished
	for i in tile.leaf_nodes.size():
		check(tile.leaf_batch.multimesh.get_instance_transform(i).is_equal_approx(tile.leaf_rest_transforms[i]), "Rendered leaf rests at exact saved transform")
	game._sync()
	game.camera_rig.overview()
	await capture("autumn-04-overview")
	var performance := {"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "primitives": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), "video_memory_bytes": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED), "fps": Engine.get_frames_per_second(), "renderer": RenderingServer.get_current_rendering_method()}
	var output := FileAccess.open("res://build/qa/autumn-render-stats.json", FileAccess.WRITE)
	output.store_string(JSON.stringify(performance, "  "))
	print("AUTUMN ART: %d checks; %d failures; %s" % [checks, failures, performance])
	game.free()
	await create_timer(0.2).timeout
	quit(1 if failures else 0)

func capture(caption: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://build/qa")
	root.get_texture().get_image().save_png("res://build/qa/" + caption + ".png")
