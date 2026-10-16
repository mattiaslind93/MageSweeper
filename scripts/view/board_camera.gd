class_name MeadowCamera
extends RefCounted
## Distance zoom preserves the selected lens/pitch. Limits use the actual board
## and unobstructed HUD rectangle, so viewport shape and board size both matter.
var camera: Camera3D
var columns: int
var rows: int
var back_pan_z := 0.0
var home: Vector3
var target: Vector3
var direction: Vector3
var min_distance := 8.8
var max_distance := 9.9
var distance := 9.9
var start_distance := 9.9
var play_rect := Rect2()

func setup(value: Camera3D, width: int, height: int, center: Vector3, pitch: float, minimum: float, initial: float) -> void:
	camera = value
	columns = width
	rows = height
	back_pan_z = -rows * 0.5
	home = center
	target = home
	direction = Vector3(0, sin(deg_to_rad(pitch)), cos(deg_to_rad(pitch)))
	min_distance = minimum
	start_distance = initial
	distance = maxf(minimum, initial)
	_apply()

func set_play_rect(rect: Rect2) -> void:
	var was_overview := is_equal_approx(distance, max_distance)
	play_rect = rect
	var saved_target := target
	var saved_distance := distance
	target = home
	var low := min_distance
	var high := maxf(start_distance, min_distance)
	while not _fits_at(high) and high < 1000:
		high *= 1.4
	for iteration in 28:
		var middle := (low + high) * 0.5
		if _fits_at(middle):
			high = middle
		else:
			low = middle
	# Keep the established small-board framing as the default overview.
	max_distance = maxf(start_distance, high * 1.015)
	distance = max_distance if was_overview else clampf(saved_distance, min_distance, max_distance)
	target = saved_target
	_clamp_target()
	_apply()

func _fits_at(value: float) -> bool:
	distance = value
	_apply()
	var half_width := (columns + 1) * 0.5
	var half_depth := (rows + 1) * 0.5
	for x in [-half_width, half_width]:
		for z in [-half_depth, half_depth]:
			var corner := Vector3(x, 0.08, z)
			if camera.is_position_behind(corner) or not play_rect.has_point(camera.unproject_position(corner)):
				return false
	return true

func reset_view() -> void:
	target = home
	distance = clampf(start_distance, min_distance, max_distance)
	_clamp_target()
	_apply()

func overview() -> void:
	target = home
	distance = max_distance
	_apply()

func ground_at(at: Vector2) -> Variant:
	return Plane(Vector3.UP, 0.08).intersects_ray(camera.project_ray_origin(at), camera.project_ray_normal(at))

func pan(from: Vector2, to: Vector2) -> void:
	var a: Variant = ground_at(from)
	var b: Variant = ground_at(to)
	if a == null or b == null:
		return
	target += a - b
	_clamp_target()
	_apply()

func zoom_by(ratio: float, anchor: Vector2) -> void:
	if ratio <= 0 or not is_finite(ratio):
		return
	var before: Variant = ground_at(anchor)
	distance = clampf(distance * ratio, min_distance, max_distance)
	_apply()
	var after: Variant = ground_at(anchor)
	if before != null and after != null:
		target += before - after
	# Recenter once when zooming all the way out, but never lock later drags.
	if distance >= max_distance - 0.001:
		target = home
		_apply()
		return
	_clamp_target()
	_apply()

func _clamp_target() -> void:
	if play_rect.size == Vector2.ZERO:
		return
	# The narrow foreground footprint determines sideways reach. Ground offsets
	# stay constant under horizontal camera translation, so no iterative clamp.
	_apply()
	var left: Variant = ground_at(Vector2(play_rect.position.x, play_rect.end.y))
	var right: Variant = ground_at(play_rect.end)
	var back: Variant = ground_at(Vector2(play_rect.get_center().x, play_rect.position.y))
	var front: Variant = ground_at(Vector2(play_rect.get_center().x, play_rect.end.y))
	if left == null or right == null or back == null or front == null:
		target = home
		return
	var half_width := columns * 0.5 + 0.35
	var half_depth := rows * 0.5 + 0.35
	var min_x: float = -half_width - (left.x - target.x)
	var max_x: float = half_width - (right.x - target.x)
	var min_z: float = -half_depth - (back.z - target.z)
	var max_z: float = half_depth - (front.z - target.z)
	# Let the rear landmark (the tree's foot) reach the middle of the WHOLE
	# screen at every zoom. This brings the top row farther into the foreground.
	var reading_point: Variant = ground_at(camera.get_viewport().get_visible_rect().get_center())
	if reading_point != null:
		min_z = minf(min_z, back_pan_z - (reading_point.z - target.z))
	target.x = clampf(target.x, min_x, max_x) if min_x <= max_x else home.x
	target.z = clampf(target.z, min_z, max_z) if min_z <= max_z else home.z
	target.y = home.y

func _apply() -> void:
	camera.position = target + direction * distance
	camera.look_at(target)
