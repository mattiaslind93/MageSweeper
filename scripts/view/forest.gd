class_name MeadowForest
extends Node3D
## Authored Blender layout + shared instances; all decoration stays non-interactive.
var rng := RandomNumberGenerator.new()
var scene_environment: Environment
var scene_camera: Camera3D

func build(columns: int, rows: int, tree: MeadowTree, camera: Camera3D) -> void:
	name = "AutumnForest"
	scene_camera = camera
	rng.seed = 1729
	_lighting()
	_ground(columns, rows)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/autumn/layout.json"))
	var groups: Dictionary = {}
	for entry: Dictionary in data.placements:
		if entry.name.begins_with("Pebble_") and int(entry.name.trim_prefix("Pebble_")) % 3 != 0:
			continue
		var asset: String = entry.asset
		var values: Array = entry.transform
		var pose := Transform3D(Basis(_vector(values[0]), _vector(values[1]), _vector(values[2])), _vector(values[3]))
		if absf(pose.origin.x) > 3.0 and not entry.name.begins_with("RootSurfaceLeaf_"):
			pose.origin.x += signf(pose.origin.x) * (columns - 6) * 0.5
		pose.origin.z += signf(pose.origin.z) * (rows - 8) * 0.5
		if asset == "hero_tree_refined" or entry.name.begins_with("ShelfFungus"):
			if tree.model_scene or not tree.use_autumn_environment:
				continue
			var object := AutumnAssets.model(asset)
			object.name = entry.name
			pose.origin -= tree.position
			object.transform = pose
			tree.visual.add_child(object)
		elif asset.begins_with("authored_"):
			var root := AutumnAssets.model(asset)
			root.name = entry.name
			root.transform = pose
			root.material_override = _bark()
			add_child(root)
		else:
			# Spatial buckets keep culling useful while reducing repeated-object draws.
			var key := "%s:%d:%d" % [asset, floori(pose.origin.x / 10.0), floori(pose.origin.z / 10.0)]
			if not groups.has(key):
				groups[key] = {"asset": asset, "poses": [], "colors": []}
			groups[key].poses.append(pose)
			groups[key].colors.append(_leaf_tint() if asset == "leaf" else Color.WHITE)
	for key: String in groups:
		var group: Dictionary = groups[key]
		var poses: Array[Transform3D] = []
		var colors: Array[Color] = []
		poses.assign(group.poses)
		colors.assign(group.colors)
		var batch := AutumnAssets.batch(group.asset, poses, colors)
		batch.name = key.replace(":", "_")
		if group.asset in ["leaf", "herbs"]:
			batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	_atmosphere(rows)
	_forest_depth(rows)
	_grade()

func _process(_delta: float) -> void:
	if scene_environment and scene_camera:
		# Fog remains behind the board when zooming out on a larger meadow.
		scene_environment.fog_depth_begin = scene_camera.position.y / sin(deg_to_rad(60.0)) + 5.0
		scene_environment.fog_depth_end = scene_environment.fog_depth_begin + 29.0

func _vector(value: Array) -> Vector3:
	return Vector3(value[0], value[1], value[2])

func _leaf_tint() -> Color:
	return [Color("efb47f"), Color("ffdc9f"), Color("dd895f"), Color.WHITE][rng.randi_range(0, 3)]

func _lighting() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	scene_environment = environment
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("777669")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("b5bcc2")
	environment.ambient_light_energy = 0.30
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color("b6b4a7")
	environment.fog_light_energy = 0.65
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_depth_begin = 15.0
	environment.fog_depth_end = 44.0
	environment.fog_density = 0.72
	environment.fog_depth_curve = 0.8
	environment.fog_sun_scatter = 0.2
	environment.ssao_enabled = true
	environment.ssao_radius = 0.6
	environment.ssao_intensity = 1.6
	environment.ssao_light_affect = 0.65
	environment.glow_enabled = true
	environment.glow_intensity = 0.22
	environment.glow_hdr_threshold = 1.3
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.name = "HoneySun"
	sun.rotation_degrees = Vector3(-48, -38, 0)
	sun.light_color = Color("ffe0aa")
	sun.light_energy = 0.72
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55
	sun.shadow_bias = 0.035
	sun.shadow_normal_bias = 0.6
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.name = "SoftSkyFill"
	fill.rotation_degrees = Vector3(-68, 145, 0)
	fill.light_color = Color("a9becb")
	fill.light_energy = 0.12
	add_child(fill)

func _ground(columns: int, rows: int) -> void:
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(maxf(90, columns + 50), maxf(110, rows + 60))
	var floor_material := ShaderMaterial.new()
	floor_material.shader = preload("res://assets/shaders/forest_floor.gdshader")
	floor_material.set_shader_parameter("soil", preload("res://assets/textures/autumn/soil.png"))
	floor_material.set_shader_parameter("board_half", Vector2(columns, rows) * 0.5)
	var floor_node := MeshInstance3D.new()
	floor_node.name = "ContinuousForestSoil"
	floor_node.mesh = floor_mesh
	floor_node.material_override = floor_material
	floor_node.position.y = -0.018
	add_child(floor_node)

func _bark() -> StandardMaterial3D:
	var bark := StandardMaterial3D.new()
	bark.albedo_texture = preload("res://assets/textures/autumn/bark.png")
	bark.albedo_color = Color("838680")
	bark.uv1_triplanar = true
	bark.uv1_world_triplanar = true
	bark.uv1_scale = Vector3.ONE * 0.5
	bark.roughness = 1.0
	return bark

func _atmosphere(rows: int) -> void:
	# Soft translucent geometry works in the existing mobile Compatibility renderer.
	for i in 5:
		var beam := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(0.6 + i * 0.3, 16)
		beam.mesh = quad
		var material := ShaderMaterial.new()
		material.shader = preload("res://assets/shaders/sunshaft.gdshader")
		material.set_shader_parameter("strength", 0.038 if i % 2 == 0 else 0.022)
		material.set_shader_parameter("phase", float(i))
		beam.material_override = material
		beam.position = Vector3(-5.0 + i * 1.55, 4.5, -rows * 0.5 - 1.7 - i * 0.45)
		beam.rotation_degrees = Vector3(-12, 0, -28)
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(beam)
	var dust := GPUParticles3D.new()
	dust.name = "SunlitDust"
	dust.amount = 44
	dust.lifetime = 14
	dust.preprocess = 14
	dust.visibility_aabb = AABB(Vector3(-9, -1, -16), Vector3(18, 12, 30))
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(6, 2.5, rows * 0.6)
	process.direction = Vector3(0.4, 0.7, 0.1)
	process.spread = 35
	process.initial_velocity_min = 0.025
	process.initial_velocity_max = 0.09
	process.gravity = Vector3.ZERO
	process.scale_min = 0.012
	process.scale_max = 0.028
	process.color = Color("d6be84")
	dust.process_material = process
	var mote := SphereMesh.new()
	mote.radius = 0.5
	mote.height = 1
	mote.radial_segments = 4
	mote.rings = 2
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	mote.material = material
	dust.draw_pass_1 = mote
	dust.position.y = 2.5
	add_child(dust)

func _forest_depth(rows: int) -> void:
	var poses: Array[Transform3D] = []
	var colors: Array[Color] = []
	for i in 24:
		var position := Vector3(rng.randf_range(-20, 20), -2, -rows * 0.5 - rng.randf_range(9, 29))
		var basis := Basis.from_euler(Vector3(rng.randf_range(-0.1, 0.1), rng.randf() * TAU, rng.randf_range(-0.14, 0.14)))
		basis = basis.scaled(Vector3(rng.randf_range(8, 14), rng.randf_range(24, 36), 8))
		poses.append(Transform3D(basis, position))
		colors.append(Color("a8a9a1"))
	var forest := AutumnAssets.batch("background_tree", poses, colors)
	forest.name = "DistantForest"
	forest.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(forest)
	var branches: Array[Transform3D] = []
	for i in 10:
		var side := -1.0 if i % 2 == 0 else 1.0
		var position := Vector3(side * rng.randf_range(4.8, 9.5), rng.randf_range(4, 7), -rows * 0.5 - rng.randf_range(5, 11))
		var basis := Basis.from_euler(Vector3(-0.35, rng.randf() * TAU, 0.2)).scaled(Vector3.ONE * rng.randf_range(3, 5))
		branches.append(Transform3D(basis, position))
	var canopy := AutumnAssets.batch("branch", branches)
	canopy.name = "AutumnCanopy"
	add_child(canopy)

func _grade() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	var screen := ColorRect.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = preload("res://assets/shaders/forest_grade.gdshader")
	screen.material = material
	layer.add_child(screen)
