class_name StorybookForest
extends MeadowForest
## The Blender scene remains the spatial layout. Visible objects are painted
## cards; no model geometry is instantiated in this presentation.
var pitch := 60.0

func build(columns: int, rows: int, tree: MeadowTree, camera: Camera3D) -> void:
	name = "StorybookForest"
	scene_camera = camera
	pitch = -camera.rotation_degrees.x
	rng.seed = 1729
	_lighting()
	scene_environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	scene_environment.background_color = Color("77766c")
	_ground(columns, rows)
	var soil := get_node("ContinuousForestSoil") as MeshInstance3D
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://assets/shaders/storybook_floor.gdshader")
	paint.set_shader_parameter("soil", preload("res://assets/sprites/storybook/earth-even-v2.png"))
	paint.set_shader_parameter("board_half", Vector2(columns, rows) * 0.5)
	soil.material_override = paint
	_canopy_light(soil)
	_grounded_tree(tree)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/autumn/layout.json"))
	var floor_leaves: Array[Transform3D] = []
	var leaf_colors: Array[Color] = []
	for entry: Dictionary in data.placements:
		var asset: String = entry.asset
		var values: Array = entry.transform
		var pose := Transform3D(Basis(_vector(values[0]), _vector(values[1]), _vector(values[2])), _vector(values[3]))
		if absf(pose.origin.x) > 3.0:
			pose.origin.x += signf(pose.origin.x) * (columns - 6) * 0.5
		pose.origin.z += signf(pose.origin.z) * (rows - 8) * 0.5
		var at := Vector3(pose.origin.x, 0.025, pose.origin.z)
		var authored_scale := pose.basis.get_scale()
		if asset.begins_with("rock_"):
			if entry.name.begins_with("Pebble_"):
				continue
			var width := clampf(authored_scale.x * 1.10, 0.7, 5.0)
			var rock := _card("rock", width, at, entry.name)
			rock.flip_h = int(entry.name.hash()) % 2 == 0
			StorybookAssets.shadow(self, width * 0.85, width * 0.40, at)
		elif asset in ["bush", "herbs"]:
			# The plant's origin stays outside the logical playfield.
			if absf(at.x) < columns * 0.5 + 0.35 and absf(at.z) < rows * 0.5 + 0.45:
				continue
			var width := rng.randf_range(0.65, 1.5) if asset == "bush" else rng.randf_range(0.3, 0.55)
			var plant := _card("bush", width, at, entry.name)
			plant.flip_h = rng.randf() > 0.5
			plant.modulate = Color("d6c6ac") if asset == "herbs" else Color.WHITE
		elif asset == "leaf" and not entry.name.begins_with("RootSurfaceLeaf_"):
			var basis := Basis.from_euler(Vector3(0, rng.randf() * TAU, 0)).scaled(Vector3.ONE * rng.randf_range(0.16, 0.30))
			floor_leaves.append(Transform3D(basis, at))
			leaf_colors.append(_leaf_tint())
	var litter := StorybookAssets.leaves(floor_leaves, leaf_colors)
	litter.name = "PaintedForestLitter"
	add_child(litter)
	_depth_layers(columns, rows)
	_grade()

func _grounded_tree(tree: MeadowTree) -> void:
	if tree.model_scene or not tree.use_autumn_environment:
		return
	# A single camera-facing card lifts every painted root except its bottom
	# tip off the soil. Split at the trunk/roots junction and place the entire
	# root section on the world ground, with the trunk anchored to its far edge.
	var roots := StorybookAssets.sprite("oak_roots", 9.8, true, 90.0)
	roots.name = "GroundedRoots"
	roots.position.y = 0.024
	roots.scale.y = 1.0 / sin(deg_to_rad(pitch))
	var root_depth := roots.texture.get_height() * roots.pixel_size * roots.scale.y
	tree.add_child(roots)
	# Shake around the actual trunk contact point; the roots stay on the soil.
	tree.visual.position = Vector3(0, roots.position.y, -root_depth)
	var trunk := StorybookAssets.sprite("oak_trunk", 9.8, true, pitch)
	trunk.name = "HeroTree"
	tree.visual.add_child(trunk)
	StorybookAssets.shadow(self, 8.2, root_depth * 0.9, tree.position + Vector3(0, 0, -root_depth * 0.5))
	StorybookAssets.shadow(self, 3.0, 1.3, Vector3(tree.visual.global_position.x, 0, tree.visual.global_position.z))

func _card(asset: String, width: float, at: Vector3, title: String) -> Sprite3D:
	var card := StorybookAssets.sprite(asset, width, true, pitch)
	card.name = title
	card.position = at
	add_child(card)
	return card

func _depth_layers(columns: int, rows: int) -> void:
	# All layers have actual world positions. A pan naturally moves near cards
	# farther on screen than distant cards; no screen-space parallax multiplier.
	for layer in 3:
		var mist := StorybookAssets.material("oak").duplicate() as ShaderMaterial
		mist.set_shader_parameter("haze_amount", 0.35 + layer * 0.20)
		for i in 9:
			var x := (i - 4) * (3.5 + layer * 1.0) + rng.randf_range(-0.7, 0.7)
			var z := -rows * 0.5 - 7.0 - layer * 6.0 - rng.randf_range(0.0, 2.0)
			var trunk := _card("oak", rng.randf_range(4.5, 7.0), Vector3(x, -0.1, z), "DepthTree_%d_%d" % [layer, i])
			trunk.material_override = mist
			trunk.scale.y = 1.6 + layer * 0.25
			trunk.flip_h = i % 2 == 0
			trunk.modulate = [Color("777b78"), Color("8f9187"), Color("a2a397")][layer]
	for side in [-1, 1]:
		var foreground := _card("bush", 4.0, Vector3(side * (columns * 0.5 + 1.5), 0.6, rows * 0.5 + 3.0), "Foreground_%d" % side)
		foreground.modulate = Color("373c3b")
		foreground.flip_h = side == -1

func _canopy_light(soil: MeshInstance3D) -> void:
	var dapple := MeshInstance3D.new()
	dapple.name = "MovingCanopyLight"
	dapple.mesh = soil.mesh
	dapple.position.y = -0.014
	dapple.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://assets/shaders/canopy_dapple.gdshader")
	ink.render_priority = -100
	dapple.material_override = ink
	add_child(dapple)

func _grade() -> void:
	var layer := CanvasLayer.new()
	layer.name = "SunlightAndVignette"
	layer.layer = 0
	add_child(layer)
	var screen := ColorRect.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://assets/shaders/storybook_grade.gdshader")
	screen.material = ink
	layer.add_child(screen)
