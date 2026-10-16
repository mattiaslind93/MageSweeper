extends SceneTree
## Optional short visual proof, not part of the regression suite.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game: Node3D = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process_input(false)
	game.start_game()
	game.sound.muted = true
	game.new_round(42)
	game.board.reveal(21)
	game._sync()
	DirAccess.make_dir_recursive_absolute("res://build/qa/tree-parallax")
	for frame in 80:
		var progress := float(frame) / 79.0
		var phase := (1.0 - cos(progress * TAU)) * 0.5
		game.camera_rig.target = game.camera_rig.home + Vector3(sin(progress * TAU) * 0.35, 0, -phase * 3.5)
		game.camera_rig.distance = lerpf(9.9, 8.8, phase)
		game.camera_rig.pan(Vector2(215, 430), Vector2(215, 430))
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/qa/tree-parallax/%03d.png" % frame)
	game.free()
	quit()
