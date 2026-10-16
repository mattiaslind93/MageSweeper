extends SceneTree
## Rendered integration checks for sprites, depth, picking and persistent rain.
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func run() -> void:
	var game: Node3D = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.start_game()
	game.sound.muted = true
	game.new_round(42)
	await create_timer(0.5).timeout
	check(game.illustrated_world and game.has_node("StorybookForest"), "Illustrated world is the playable default")
	check(game.witch.portrait is Sprite3D, "Squirrel is a real world-space sprite")
	check(game.witch.staff.get_child(0) is Sprite3D, "Staff animation moves its own painted sprite")
	check(game.tree_actor.visual.get_node("HeroTree") is Sprite3D, "Tree shakes as a painted sprite")
	var roots := game.tree_actor.get_node("GroundedRoots") as Sprite3D
	var root_height := roots.texture.get_height() * roots.pixel_size
	var root_width := roots.texture.get_width() * roots.pixel_size
	for x in [-root_width * 0.5, root_width * 0.5]:
		for y in [0.0, root_height]:
			var corner := roots.to_global(Vector3(x, y, 0))
			check(absf(corner.y - 0.024) < 0.001, "Every root corner rests on the soil, not in a tilted billboard")
	var junction := roots.to_global(Vector3(0, root_height, 0))
	check(junction.is_equal_approx(game.tree_actor.visual.global_position), "Trunk is anchored exactly to the ground-root seam")
	var root_pose := roots.global_transform
	game.tree_actor.shake()
	await create_timer(0.15).timeout
	check(roots.global_transform.is_equal_approx(root_pose), "Shaking the trunk never lifts the roots")
	await create_timer(0.8).timeout
	check(AutumnAssets.meshes.is_empty(), "Sprite world never instantiates legacy model geometry")
	for asset in ["oak", "rock", "bush", "leaf", "witch", "staff", "berries", "wisp"]:
		var pixels := StorybookAssets.texture(asset).get_image()
		check(pixels.get_format() == Image.FORMAT_RGBA8 and pixels.get_pixel(0, 0).a < 0.01, "Sprite source background becomes actual alpha before mipmaps")
		check(pixels.has_mipmaps(), "Small sprites have filtered mip levels")
	var forest := game.get_node("StorybookForest")
	check(forest.get_node("Foreground_-1").global_position.z > 4.0, "Foreground cards have real front depth")
	check(forest.get_node("DepthTree_2_4").global_position.z < -20.0, "Distant cards have real rear depth")
	for tile: MeadowTile in game.tiles:
		check(tile.leaf_batch.multimesh.mesh is PlaneMesh, "Playable leaves use flat painted sprites")
		check(tile.leaf_batch.multimesh.instance_count == 15, "All fifteen leaves remain individually animated")
		check(tile.wisp.get_child(0) is Sprite3D and tile.ingredient.get_child(0) is Sprite3D, "Wisps and berries are sprites")
	await capture("storybook-01-covered")
	# A single camera translation produces different projected displacement at
	# different distances. This distinguishes actual parallax from a flat overlay.
	var near := Vector3(0, 0, 3.0)
	var far := Vector3(0, 0, -12.0)
	var near_before: Vector2 = game.camera.unproject_position(near)
	var far_before: Vector2 = game.camera.unproject_position(far)
	game.camera.position.x += 0.6
	var near_delta: Vector2 = game.camera.unproject_position(near) - near_before
	var far_delta: Vector2 = game.camera.unproject_position(far) - far_before
	check(absf(near_delta.x) > absf(far_delta.x) * 1.2, "Foreground parallax is stronger than distant parallax")
	# Cast the root corners back onto the soil after lateral/vertical camera
	# moves. Their projected contact points must stay at the same world X/Z.
	for offset in [Vector3(0.6, 0, 0), Vector3(0, 0, -2), Vector3(0, 2, 1)]:
		game.camera.position += offset
		for x in [-root_width * 0.5, root_width * 0.5]:
			for y in [0.0, root_height]:
				var contact := roots.to_global(Vector3(x, y, 0))
				var screen: Vector2 = game.camera.unproject_position(contact)
				var projected: Vector3 = Plane(Vector3.UP, 0.024).intersects_ray(game.camera.project_ray_origin(screen), game.camera.project_ray_normal(screen))
				check(projected.distance_to(contact) < 0.001, "Roots cannot slide away from their soil contact under parallax")
	game.camera_rig.reset_view()
	for index in game.tiles.size():
		var at: Vector2 = game.camera.unproject_position(game.cell_position(index) + Vector3(0, 0.08, 0))
		check(game.cell_at_screen(at) == index, "Sprite presentation preserves ray-to-cell picking")
	await game.act_on_cell(21)
	game.place_wisp(0)
	await capture("storybook-02-clearing")
	var tile: MeadowTile = game.tiles[21]
	var original_ids: Array = tile.leaf_nodes.map(func(leaf: Node3D): return leaf.get_instance_id())
	tile.fall_cover_into_place()
	await create_timer(0.6).timeout
	for i in tile.leaf_nodes.size():
		check(tile.leaf_batch.multimesh.get_instance_transform(i).origin.y > tile.leaf_rest_transforms[i].origin.y, "Painted leaves visibly travel above the board")
	await capture("storybook-03-falling")
	if tile.cover_animating:
		await tile.cover_finished
	check(original_ids == tile.leaf_nodes.map(func(leaf: Node3D): return leaf.get_instance_id()), "Rain reuses the same leaf objects")
	for i in tile.leaf_nodes.size():
		check(tile.leaf_batch.multimesh.get_instance_transform(i).is_equal_approx(tile.leaf_rest_transforms[i]), "Rendered sprite lands at its exact saved pose")
	game._sync()
	game.camera_rig.overview()
	await capture("storybook-04-overview")
	game.camera_rig.zoom_by(0.01, Vector2(215, 430))
	game.camera_rig.pan(Vector2(215, 350), Vector2(215, 720))
	await capture("storybook-05-rear-pan")
	var stats := {"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "primitives": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), "video_memory_bytes": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED), "renderer": RenderingServer.get_current_rendering_method()}
	var output := FileAccess.open("res://build/qa/storybook-render-stats.json", FileAccess.WRITE)
	output.store_string(JSON.stringify(stats, "  "))
	print("STORYBOOK: %d checks; %d failures" % [checks, failures])
	game.free()
	await create_timer(0.2).timeout
	quit(1 if failures else 0)

func capture(caption: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://build/qa")
	root.get_texture().get_image().save_png("res://build/qa/" + caption + ".png")
