extends Node3D
## Controller owns asynchronous actions. The pure board owns truth.
## Input is committed on release; drag cancels, long press marks once.
const TileScene = preload("res://scenes/tile.tscn")
const WitchScene = preload("res://scenes/witch.tscn")
const TreeScene = preload("res://scenes/tree.tscn")

@export var columns := 6
@export var rows := 8
@export var hazards := 8
@export var long_press_seconds := 0.45
@export_group("Art direction")
## Painted sprites at real depths, using the same board, camera and input.
@export var illustrated_world := true
@export_group("Camera framing")
## Horizontal 36 mm sensor reference; focal length is an artistic framing control.
@export_range(25.0, 50.0, 0.5) var camera_focal_length_mm := 35.0
@export_range(35.0, 75.0, 0.5) var camera_pitch_degrees := 60.0
@export_range(7.0, 16.0, 0.1) var camera_distance := 9.9
@export_range(7.0, 12.0, 0.1) var camera_min_distance := 8.8
@export var camera_target := Vector3(0, 0, -0.3)
var board: MeadowBoard
var potion := PotionScore.new()
var tiles: Array[MeadowTile] = []
var camera: Camera3D
var camera_rig := MeadowCamera.new()
var touches: Dictionary = {}
var multi_gesture := false
var last_position := Vector2.ZERO
var witch: MeadowWitch
var tree_actor: MeadowTree
var effects: MeadowEffects
var sound: MeadowSound
var hud: MeadowHUD
signal action_executed(index: int, kind: String)
var action_queue: Array[Dictionary] = []
var active_index := -1
var recovering := false
var busy := false
var started := false
var mark_mode := false
var round_number := 0
var pointer := -99
var press_position := Vector2.ZERO
var press_time := 0.0
var press_index := -1
var moved := false
var held := false
var bag_drag := false
var cursor_light: Node3D

func _ready() -> void:
	_build_world()
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = MeadowHUD.new()
	layer.add_child(hud)
	hud.overview_requested.connect(camera_rig.overview)
	hud.resized.connect(_update_camera_bounds)
	_update_camera_bounds()
	hud.start_requested.connect(start_game)
	hud.restart_requested.connect(func():
		hud.set_paused(false)
		new_round())
	hud.pause_changed.connect(func(value: bool):
		_reset_pointer()
		get_tree().paused = value)
	hud.audio_level_changed.connect(sound.set_level)
	hud.mode_changed.connect(func(enabled: bool): mark_mode = enabled)
	hud.sound_changed.connect(func(muted: bool): sound.muted = muted)
	new_round()

func _build_world() -> void:
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.fov = rad_to_deg(2.0 * atan(36.0 / (2.0 * camera_focal_length_mm)))
	var pitch := deg_to_rad(camera_pitch_degrees)
	camera.position = camera_target + Vector3(0, sin(pitch), cos(pitch)) * camera_distance
	add_child(camera)
	camera.look_at(camera_target)
	camera.current = true
	camera_rig.setup(camera, columns, rows, camera_target, camera_pitch_degrees, camera_min_distance, camera_distance)
	for i in columns * rows:
		var tile: MeadowTile = TileScene.instantiate()
		tile.illustrated = illustrated_world
		tile.sprite_pitch = camera_pitch_degrees
		tile.position = cell_position(i)
		add_child(tile)
		tiles.append(tile)
	tree_actor = TreeScene.instantiate()
	tree_actor.position = Vector3(1.2, 0, -rows * 0.5 - 1.2)
	tree_actor.scale = Vector3.ONE
	camera_rig.back_pan_z = tree_actor.position.z
	add_child(tree_actor)
	var forest: MeadowForest = StorybookForest.new() if illustrated_world else MeadowForest.new()
	add_child(forest)
	forest.build(columns, rows, tree_actor, camera)
	witch = WitchScene.instantiate()
	witch.illustrated = illustrated_world
	witch.sprite_pitch = camera_pitch_degrees
	add_child(witch)
	effects = MeadowEffects.new()
	effects.illustrated = illustrated_world
	effects.sprite_pitch = camera_pitch_degrees
	add_child(effects)
	sound = MeadowSound.new()
	add_child(sound)
	cursor_light = Node3D.new()
	add_child(cursor_light)
	if illustrated_world:
		cursor_light.add_child(StorybookAssets.sprite("wisp", 0.30, false, camera_pitch_degrees))
	else:
		MeadowShapes.orb(cursor_light, 0.14, Color("b7fff1"), Vector3.ZERO, true)
	cursor_light.hide()

func start_game() -> void:
	started = true
	hud.intro = false

func new_round(seed_value: int = -1, reset_view: bool = true) -> void:
	_reset_pointer()
	if reset_view:
		camera_rig.reset_view()
	round_number += 1
	action_queue.clear()
	active_index = -1
	recovering = false
	witch.cancel_actions()
	board = MeadowBoard.new(columns, rows, hazards, seed_value)
	potion = PotionScore.new()
	busy = false
	mark_mode = false
	if reset_view:
		witch.position = Vector3(-columns * 0.5 - 0.05, 0, rows * 0.5 - 0.05)
	hud.set_mode(false)
	hud.won = false
	hud.magic_trails.clear()
	hud.score_labels.clear()
	hud.pulse = 0.0
	hud.toast_time = 3.8
	hud.status = "Första trycket är säkert."
	_sync()

func cell_position(index: int) -> Vector3:
	@warning_ignore("integer_division")
	var row: int = index / columns
	return Vector3(index % columns - (columns - 1) * 0.5, 0.0, row - (rows - 1) * 0.5)

func cell_at_screen(at: Vector2) -> int:
	var ray_from := camera.project_ray_origin(at)
	var ray_direction := camera.project_ray_normal(at)
	var point: Variant = Plane(Vector3.UP, 0.08).intersects_ray(ray_from, ray_direction)
	if point == null:
		return -1
	var column := floori(point.x + float(columns) / 2)
	var row := floori(point.z + float(rows) / 2)
	return board.index_at(column, row)

func _process(_delta: float) -> void:
	if pointer != -99 and not moved and not held and not bag_drag and press_index >= 0 and not recovering:
		if Time.get_ticks_msec() / 1000.0 - press_time >= long_press_seconds:
			held = true
			place_wisp(press_index)

func _update_camera_bounds() -> void:
	camera_rig.set_play_rect(hud.play_rect())

func _input(event: InputEvent) -> void:
	if not started or hud.pause_open:
		return
	if event is InputEventScreenTouch:
		if event.canceled:
			_reset_pointer()
		elif event.pressed:
			if hud.blocks_board(event.position) and not hud.bag_rect.has_point(event.position):
				return
			touches[event.index] = event.position
			if touches.size() == 1:
				_pointer_down(event.position, event.index)
			else:
				multi_gesture = true
				_clear_press()
		elif touches.has(event.index):
			touches.erase(event.index)
			if multi_gesture:
				if touches.is_empty():
					_reset_pointer()
			elif event.index == pointer:
				_pointer_up(event.position)
	elif event is InputEventScreenDrag and touches.has(event.index):
		if multi_gesture and touches.size() == 2:
			var ids := touches.keys()
			var old_a: Vector2 = touches[ids[0]]
			var old_b: Vector2 = touches[ids[1]]
			touches[event.index] = event.position
			var new_a: Vector2 = touches[ids[0]]
			var new_b: Vector2 = touches[ids[1]]
			var midpoint := (new_a + new_b) * 0.5
			camera_rig.pan((old_a + old_b) * 0.5, midpoint)
			if old_a.distance_to(old_b) > 8 and new_a.distance_to(new_b) > 8:
				camera_rig.zoom_by(old_a.distance_to(old_b) / new_a.distance_to(new_b), midpoint)
		else:
			touches[event.index] = event.position
			if not multi_gesture and event.index == pointer:
				_pointer_move(event.position)
	elif event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and event.pressed:
			if not hud.blocks_board(event.position):
				_reset_pointer()
				camera_rig.zoom_by(0.90 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.11, event.position)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed and not hud.blocks_board(event.position):
			place_wisp(cell_at_screen(event.position))
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_pointer_down(event.position, -1)
			elif pointer == -1:
				_pointer_up(event.position)
	elif event is InputEventMouseMotion and pointer == -1:
		_pointer_move(event.position)
	elif event is InputEventMagnifyGesture and not hud.blocks_board(event.position):
		_reset_pointer()
		if event.factor > 0:
			camera_rig.zoom_by(1.0 / event.factor, event.position)
	elif event is InputEventPanGesture and not hud.blocks_board(event.position):
		_reset_pointer()
		camera_rig.pan(event.position, event.position - event.delta * 12.0)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_reset_pointer()

func _pointer_down(at: Vector2, id: int) -> void:
	if pointer != -99:
		return
	bag_drag = hud.bag_rect.has_point(at) and not board.won and not recovering
	if hud.blocks_board(at) and not bag_drag:
		return
	pointer = id
	press_position = at
	last_position = at
	press_time = Time.get_ticks_msec() / 1000.0
	press_index = cell_at_screen(at) if not bag_drag and not recovering else -1
	moved = false
	held = false

func _pointer_move(at: Vector2) -> void:
	if at.distance_to(press_position) > 14:
		moved = true
	if bag_drag:
		var index := cell_at_screen(at)
		cursor_light.visible = index >= 0 and not hud.blocks_board(at)
		if cursor_light.visible:
			cursor_light.position = cell_position(index) + Vector3(0, 0.55, 0)
	elif moved and not held:
		camera_rig.pan(last_position, at)
	last_position = at

func _pointer_up(at: Vector2) -> void:
	var index := cell_at_screen(at)
	var was_bag := bag_drag
	var valid := not held and not moved and index == press_index and not hud.blocks_board(at)
	_reset_pointer()
	if was_bag:
		if not hud.blocks_board(at):
			place_wisp(index)
	elif valid:
		if mark_mode and not board.won:
			place_wisp(index)
		else:
			act_on_cell(index)

func _reset_pointer() -> void:
	touches.clear()
	multi_gesture = false
	_clear_press()

func _clear_press() -> void:
	pointer = -99
	press_index = -1
	bag_drag = false
	held = false
	moved = false
	if is_instance_valid(cursor_light):
		cursor_light.hide()

func place_wisp(index: int) -> void:
	if recovering or not started or hud.pause_open:
		return
	if board.toggle_flag(index):
		sound.play_sound("wisp")
		_haptic(18)
		hud.status = "Wispen vaktar. Håll igen för att ta tillbaka."
		_sync()
	elif index >= 0 and board.flags_used == hazards:
		hud.status = "Alla wisps är ute. Ta tillbaka en först."

func act_on_cell(index: int) -> void:
	if not started or recovering or hud.pause_open or index < 0 or index >= board.cells.size():
		return
	if board.cells[index].flag or active_index == index:
		return
	for pending in action_queue:
		if pending.index == index:
			return
	var cell := board.cells[index]
	var kind := "reveal"
	if cell.open:
		kind = "collect" if cell.ingredient and not cell.collected else "chord"
	var command := {"index": index, "kind": kind}
	if not _can_execute(command):
		return
	action_queue.append(command)
	_update_queue()
	if busy:
		return
	busy = true
	var action_round := round_number
	while not action_queue.is_empty() and action_round == round_number:
		var next: Dictionary = action_queue.pop_front()
		active_index = next.index
		_update_queue()
		if _can_execute(next):
			await _perform_action(next, action_round)
		if action_round != round_number:
			return
	active_index = -1
	busy = false
	_sync()

func _can_execute(command: Dictionary) -> bool:
	var index: int = command.index
	if index < 0 or index >= board.cells.size() or board.lost or board.cells[index].flag:
		return false
	var cell := board.cells[index]
	match command.kind:
		"reveal":
			return not cell.open and not board.won
		"collect":
			return cell.open and cell.ingredient and not cell.collected
		"chord":
			if board.won or not cell.open or cell.adjacent == 0:
				return false
			var count := 0
			var hidden := false
			for n in board.neighbours(index):
				count += 1 if board.cells[n].flag else 0
				hidden = hidden or (not board.cells[n].open and not board.cells[n].flag)
			return count == cell.adjacent and hidden
	return false

func _update_queue() -> void:
	for i in tiles.size():
		var selected := i == active_index
		for command in action_queue:
			selected = selected or command.index == i
		tiles[i].set_queued(selected and not board.cells[i].flag)
	if is_instance_valid(hud):
		hud.queued_actions = action_queue.size()

func _perform_action(command: Dictionary, action_round: int) -> void:
	var index: int = command.index
	var collectable: bool = command.kind == "collect"
	hud.locked = false
	await witch.walk_to(cell_position(index) + Vector3(-0.25, 0, 0.26))
	if action_round != round_number or not _can_execute(command):
		return
	await witch.slam()
	if action_round != round_number or not _can_execute(command):
		return
	sound.play_sound("slam")
	effects.staff_impact(cell_position(index))
	_haptic(25)
	if collectable:
		if board.collect(index):
			action_executed.emit(index, "collect")
			var full := potion.add_ingredient()
			effects.swoosh(cell_position(index), 16, true)
			sound.play_sound("bottle" if full else "berry")
			hud.pulse = 0.6
			hud.send_magic(camera.unproject_position(cell_position(index) + Vector3(0, 0.3, 0)), "+600" if full else "+100")
			hud.status = "En färdig brygd! +500" if full else "Pling! Bärmagi +100"
			if full:
				witch.celebrate()
		_sync()
	else:
		var result := board.reveal(index)
		action_executed.emit(index, command.kind)
		if result.hit >= 0:
			recovering = true
			action_queue.clear()
			active_index = -1
			_update_queue()
		var order := 0
		for opened in result.opened:
			tiles[opened].sync(board.cells[opened])
			tiles[opened].reveal_pop()
			effects.swoosh(cell_position(opened), 5)
			if order % 4 == 0:
				sound.play_sound("leaf")
				await get_tree().create_timer(0.025, false).timeout
				if action_round != round_number:
					return
			order += 1
		_sync()
		if result.hit >= 0:
			await _fail(result.hit)
			return
		if result.won:
			hud.won = true
			hud.status = "Gläntan är fri!"
			sound.play_sound("win")
			witch.celebrate()
		else:
			hud.status = "Hittat bär? Tryck igen för att mosa." if result.opened.size() > 0 else "Inga fler rutor att öppna här."

func _fail(index: int) -> void:
	var failed_round := round_number
	hud.status = "Oj! Roten väcker trädet…"
	sound.play_sound("root")
	_haptic(90)
	effects.root_pulse(cell_position(index), tree_actor.position)
	await get_tree().create_timer(0.48, false).timeout
	if round_number != failed_round:
		return
	tree_actor.shake()
	await get_tree().create_timer(0.22, false).timeout
	if round_number != failed_round:
		return
	hud.status = "Löven lägger sig. Vi försöker igen!"
	var landings: Array[MeadowTile] = []
	for tile in tiles:
		if tile.is_open:
			tile.fall_cover_into_place(randf_range(0.0, 0.16))
			landings.append(tile)
	# All tweens start together; await any that are still in flight. Kept-cover
	# tiles never move and no leaf nodes are created or freed during this reset.
	for tile in landings:
		if tile.cover_animating:
			await tile.cover_finished
		if round_number != failed_round:
			return
	if round_number != failed_round:
		return
	# The new hidden rules reuse the landed meshes. Keep the camera and witch
	# steady so nothing appears to swap or teleport after the final leaf lands.
	new_round(-1, false)
	hud.status = "Ny glänta. Första trycket är säkert."

func _sync() -> void:
	for i in tiles.size():
		tiles[i].sync(board.cells[i])
	hud.wisps = hazards - board.flags_used
	hud.progress = "%d / %d rutor" % [board.revealed_count, columns * rows - hazards]
	hud.score = potion.score
	hud.drops = potion.drops
	hud.bottles = potion.bottles
	hud.locked = recovering
	_update_queue()

func _haptic(milliseconds: int) -> void:
	if OS.has_feature("ios") or OS.has_feature("android"):
		Input.vibrate_handheld(milliseconds)
