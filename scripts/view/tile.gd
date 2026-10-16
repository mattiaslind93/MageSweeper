class_name MeadowTile
extends Node3D

signal cover_finished

@export var covered_model: PackedScene
@export var ingredient_model: PackedScene
@export var wisp_model: PackedScene
var illustrated := false
var sprite_pitch := 60.0
var leaf_nodes: Array[Node3D] = []
var leaf_rest_transforms: Array[Transform3D] = []
var cover_animating := false
var cover_tween: Tween
var leaves: Node3D
var wisp: Node3D
var ingredient: Node3D
var number: Label3D
var number_glow: MeshInstance3D
var berry_glow: MeshInstance3D
var queue_marker: MeshInstance3D
var leaf_batch: MultiMeshInstance3D
var phase := 0.0
var is_open := false
var is_flagged := false
var has_ingredient := false
var palette := [Color("c58a42"), Color("a85c35"), Color("d6aa58"), Color("735443")]

func _ready() -> void:
	leaves = Node3D.new()
	leaves.name = "LeafVisual"
	add_child(leaves)
	if covered_model:
		leaves.add_child(covered_model.instantiate())
		for child in leaves.get_children():
			if child is Node3D:
				leaf_nodes.append(child)
				leaf_rest_transforms.append(child.transform)
	else:
		_build_autumn_pile()
	number = Label3D.new()
	number.position = Vector3(-0.10, 0.17, 0.06)
	number.font_size = 80
	var bold_number := FontVariation.new()
	bold_number.base_font = ThemeDB.fallback_font
	bold_number.variation_embolden = 0.8
	number.font = bold_number
	number.pixel_size = 0.0057
	number.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	number.no_depth_test = false
	number.outline_size = 7
	number.outline_modulate = Color("35483bf5")
	add_child(number)
	number_glow = _glow(self, 0.78, Color(0.56, 0.85, 0.64, 0.26))
	number_glow.position = Vector3(-0.10, 0.15, 0.04)
	number_glow.hide()
	queue_marker = MeshInstance3D.new()
	queue_marker.name = "QueuedFootstep"
	var ring := PlaneMesh.new()
	ring.size = Vector2(0.95, 0.95)
	queue_marker.mesh = ring
	var ring_ink := ShaderMaterial.new()
	ring_ink.shader = preload("res://assets/shaders/queued_step.gdshader")
	queue_marker.material_override = ring_ink
	queue_marker.position.y = 0.025
	queue_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(queue_marker)
	queue_marker.hide()
	wisp = Node3D.new()
	wisp.name = "WispVisual"
	add_child(wisp)
	if wisp_model:
		wisp.add_child(wisp_model.instantiate())
	elif illustrated:
		wisp.add_child(StorybookAssets.sprite("wisp", 0.34, false, sprite_pitch))
	else:
		MeadowShapes.orb(wisp, 0.12, Color("b7fff1"), Vector3.ZERO, true)
		var tail := MeadowShapes.cone(wisp, 0.075, 0, 0.26, Color("7ed8c8"), Vector3(0.035, 0.17, 0))
		tail.rotation.z = -0.25
		var halo := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(0.85, 0.85)
		halo.mesh = quad
		var glow := ShaderMaterial.new()
		glow.shader = preload("res://assets/shaders/soft_glow.gdshader")
		halo.material_override = glow
		halo.rotation_degrees.x = -60
		halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wisp.add_child(halo)
	ingredient = Node3D.new()
	ingredient.name = "IngredientVisual"
	ingredient.position = Vector3(0.25, 0.035, -0.15)
	add_child(ingredient)
	if ingredient_model:
		ingredient.add_child(ingredient_model.instantiate())
	elif illustrated:
		ingredient.add_child(StorybookAssets.sprite("berries", 0.62, true, sprite_pitch))
	else:
		var berries := AutumnAssets.model("berries")
		berries.scale = Vector3.ONE * 0.30
		ingredient.add_child(berries)
	berry_glow = _glow(ingredient, 1.12, Color(0.70, 0.40, 1.0, 0.62))
	berry_glow.position = Vector3(0, 0.10, -0.08)
	phase = randf() * TAU
	wisp.hide()
	ingredient.hide()

func _glow(parent: Node3D, width: float, tint: Color) -> MeshInstance3D:
	var glow := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * width
	glow.mesh = quad
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://assets/shaders/soft_glow.gdshader")
	ink.set_shader_parameter("tint", tint)
	glow.material_override = ink
	glow.rotation_degrees.x = -sprite_pitch
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(glow)
	return glow

func set_queued(value: bool) -> void:
	queue_marker.visible = value

func _process(delta: float) -> void:
	phase += delta * 2.3
	if cover_animating:
		_update_leaf_batch()
	if wisp.visible:
		wisp.position.y = 0.52 + sin(phase) * 0.06
	if ingredient.visible:
		berry_glow.scale = Vector3.ONE * (1.0 + sin(phase * 0.65) * 0.10)

func _build_autumn_pile() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(position)
	var colors: Array[Color] = []
	for i in 15:
		var angle := i * 2.39996 + rng.randf_range(-0.3, 0.3)
		var radius := 0.27 * sqrt((i + 0.5) / 15.0)
		var leaf := Node3D.new()
		leaf.name = "Leaf_%02d" % i
		leaves.add_child(leaf)
		leaf.position = Vector3(cos(angle) * radius, 0.035 + 0.23 * (1.0 - radius / 0.31), sin(angle) * radius)
		leaf.rotation = Vector3(rng.randf_range(-0.3, 0.3), angle, rng.randf_range(-0.25, 0.25))
		leaf.scale = Vector3.ONE * rng.randf_range(0.37, 0.48)
		leaf_nodes.append(leaf)
		leaf_rest_transforms.append(leaf.transform)
		colors.append([Color("ffdca3"), Color("efb282"), Color("e89772"), Color.WHITE][rng.randi_range(0, 3)])
	leaf_batch = StorybookAssets.leaves(leaf_rest_transforms, colors) if illustrated else AutumnAssets.batch("leaf", leaf_rest_transforms, colors)
	leaf_batch.name = "SharedLeafGeometry"
	# Leaves can be several meters above the heap while it is resetting.
	leaf_batch.custom_aabb = AABB(Vector3(-1, -0.1, -1), Vector3(2, 6, 2))
	leaves.add_child(leaf_batch)
	if illustrated:
		StorybookAssets.shadow(leaves, 0.85, 0.70)

func _update_leaf_batch() -> void:
	if not is_instance_valid(leaf_batch):
		return
	for i in leaf_nodes.size():
		leaf_batch.multimesh.set_instance_transform(i, leaf_nodes[i].transform)

func sync(cell: Dictionary) -> void:
	# Explicit restart can cancel a landing; normal failure waits for completion.
	if cover_animating:
		cancel_leaf_fall()
	number.show()
	is_open = cell.open
	is_flagged = cell.flag
	has_ingredient = cell.open and cell.ingredient and not cell.collected
	leaves.visible = not cell.open
	wisp.visible = cell.flag
	ingredient.visible = has_ingredient
	number.text = str(cell.adjacent) if cell.open and cell.adjacent > 0 else ""
	var colors := [Color("fff5d6"), Color("d0f2ff"), Color("d0ffd7"), Color("ffd5b5"), Color("ead5ff"), Color("ffedbc"), Color("c1fff0"), Color("fff2d7"), Color("ffe3d0")]
	number.modulate = colors[cell.adjacent]
	number_glow.visible = not number.text.is_empty()

func reveal_pop() -> void:
	var tween := create_tween()
	number.scale = Vector3.ONE * 0.75
	tween.tween_property(number, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Signal actual landing completion so reset never relies on a guessed timer.
## Existing cover on unopened tiles is left resting on the ground.
func fall_cover_into_place(stagger: float = 0.0) -> Tween:
	cancel_leaf_fall()
	cover_animating = true
	leaves.show()
	cover_tween = create_tween().set_parallel(true)
	var first_landing := INF
	for i in leaf_nodes.size():
		var leaf := leaf_nodes[i]
		var rest := leaf_rest_transforms[i]
		var origin := rest.origin + Vector3(randf_range(-0.5, 0.5), randf_range(3.2, 4.8), randf_range(-0.45, 0.45))
		var phase_offset := randf() * TAU
		var delay := stagger + randf_range(0.0, 0.22)
		var duration := randf_range(1.10, 1.55)
		first_landing = minf(first_landing, delay + duration)
		_leaf_in_flight(0.0, leaf, rest, origin, phase_offset)
		cover_tween.tween_method(_leaf_in_flight.bind(leaf, rest, origin, phase_offset), 0.0, 1.0, duration).set_delay(delay)
	if leaf_nodes.is_empty():
		cover_tween.tween_interval(0.01)
		first_landing = 0.01
	cover_tween.tween_callback(_hide_covered_contents).set_delay(maxf(0.0, first_landing - 0.12))
	cover_tween.chain().tween_callback(_finish_cover)
	return cover_tween

func _leaf_in_flight(progress: float, leaf: Node3D, rest: Transform3D, origin: Vector3, phase_offset: float) -> void:
	if progress >= 1.0:
		leaf.transform = rest
		return
	# Flutter decays to zero at the exact authored landing transform. No temporary
	# mesh, physics jitter, replacement cover or accumulated rotation on reset.
	var envelope := sin(progress * PI)
	var settle := 1.0 - pow(1.0 - progress, 1.3)
	var at := origin.lerp(rest.origin, settle)
	at.x += sin(progress * TAU * 1.7 + phase_offset) * envelope * 0.22
	at.z += cos(progress * TAU * 1.3 + phase_offset) * envelope * 0.13
	var tilt := Vector3(sin(progress * TAU * 2.0 + phase_offset) * 0.75, sin(progress * TAU + phase_offset) * 1.4, cos(progress * TAU * 1.7 + phase_offset) * 0.45) * (1.0 - progress)
	leaf.transform = Transform3D(Basis.from_euler(tilt) * rest.basis, at)

func _hide_covered_contents() -> void:
	number.hide()
	number_glow.hide()
	queue_marker.hide()
	ingredient.hide()
	wisp.hide()

func _finish_cover() -> void:
	_restore_leaf_transforms()
	_hide_covered_contents()
	cover_animating = false
	cover_finished.emit()

func cancel_leaf_fall() -> void:
	var was_animating := cover_animating
	if is_instance_valid(cover_tween) and cover_tween.is_valid():
		cover_tween.kill()
	cover_animating = false
	_restore_leaf_transforms()
	if was_animating:
		cover_finished.emit()

func _restore_leaf_transforms() -> void:
	for i in leaf_nodes.size():
		leaf_nodes[i].transform = leaf_rest_transforms[i]
	_update_leaf_batch()
