class_name MeadowHUD
extends Control

signal overview_requested
signal start_requested
signal restart_requested
signal mode_changed(enabled: bool)
signal sound_changed(muted: bool)
signal pause_changed(paused: bool)
signal audio_level_changed(channel: String, value: float)

const STORY_FONT = preload("res://assets/fonts/IMFellEnglish-Regular.ttf")
var safe_top := 30.0
var safe_bottom := 28.0
var overview_button: Button
var mode_button: Button
var restart_button: Button
var sound_button: Button
var start_button: Button
var pause_button: Button
var resume_button: Button
var pause_panel: Control
var bottle: TextureRect
var rune_art: TextureRect
var volume_sliders: Dictionary = {}
var status := "Tryck på en lövhög för att börja.":
	set(value):
		if status != value:
			toast_time = 3.8
		status = value
var progress := "0 / 40 rutor"
var wisps := 8
var score := 0
var drops := 0
var bottles := 0
var queued_actions := 0
var won := false
var intro := true
var locked := false
var pause_open := false
var pulse := 0.0
var toast_time := 4.0
var font: Font = STORY_FONT
var cream := Color("fff0cf")
var dim := Color("d0d7c3")
var mint := Color("b9ffe5")
var bag_rect := Rect2()
var magic_trails: Array[Dictionary] = []
var score_labels: Array[Dictionary] = []
var rune_texture: Texture2D
var wisp_texture: Texture2D
var map_texture: Texture2D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	rune_texture = StorybookAssets.texture("rune")
	wisp_texture = StorybookAssets.texture("wisp")
	map_texture = StorybookAssets.texture("map")
	bottle = TextureRect.new()
	bottle.texture = StorybookAssets.texture("bottle")
	bottle.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bottle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://assets/shaders/forest_bottle.gdshader")
	bottle.material = glass
	add_child(bottle)
	overview_button = make_button("", func(): overview_requested.emit())
	overview_button.tooltip_text = "Visa hela gläntan"
	mode_button = make_button("", func(): mode_changed.emit(mode_button.button_pressed))
	mode_button.toggle_mode = true
	mode_button.tooltip_text = "Markera rötter med wisps"
	rune_art = TextureRect.new()
	rune_art.texture = rune_texture
	var rune_ink := ShaderMaterial.new()
	rune_ink.shader = preload("res://assets/shaders/painted_ui.gdshader")
	rune_ink.set_shader_parameter("art", rune_texture)
	rune_art.material = rune_ink
	rune_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rune_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mode_button.add_child(rune_art)
	pause_button = make_button("", func(): set_paused(true))
	pause_button.tooltip_text = "Paus och ljud"
	start_button = make_button("In i gläntan", func(): start_requested.emit(), true)
	pause_panel = Control.new()
	pause_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(pause_panel)
	resume_button = make_button("Tillbaka till gläntan", func(): set_paused(false), true, pause_panel)
	restart_button = make_button("Börja om", func(): restart_requested.emit(), true, pause_panel)
	sound_button = make_button("Allt ljud på", func():
		sound_changed.emit(sound_button.button_pressed)
		sound_button.text = "Allt ljud av" if sound_button.button_pressed else "Allt ljud på", false, pause_panel)
	sound_button.toggle_mode = true
	for channel in ["music", "ambience", "effects"]:
		var slider := HSlider.new()
		slider.min_value = 0
		slider.max_value = 1
		slider.step = 0.01
		slider.value = {"music": 0.50, "ambience": 0.65, "effects": 0.80}[channel]
		slider.focus_mode = Control.FOCUS_NONE
		slider.custom_minimum_size.y = 48
		var rail := StyleBoxFlat.new()
		rail.bg_color = Color("71816a80")
		rail.set_corner_radius_all(2)
		rail.content_margin_top = 2
		rail.content_margin_bottom = 2
		slider.add_theme_stylebox_override("slider", rail)
		var fill := rail.duplicate() as StyleBoxFlat
		fill.bg_color = mint
		slider.add_theme_stylebox_override("grabber_area", fill)
		slider.add_theme_stylebox_override("grabber_area_highlight", fill)
		slider.value_changed.connect(func(value: float): audio_level_changed.emit(channel, value))
		pause_panel.add_child(slider)
		volume_sliders[channel] = slider
	pause_panel.hide()
	resized.connect(_layout)
	_layout()

func make_button(caption: String, action: Callable, framed: bool = false, parent: Node = null) -> Button:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_override("font", font)
	button.add_theme_font_size_override("font_size", 21)
	button.add_theme_color_override("font_color", cream)
	button.add_theme_color_override("font_hover_color", mint)
	button.add_theme_color_override("font_pressed_color", mint)
	button.add_theme_constant_override("outline_size", 3)
	button.add_theme_color_override("font_outline_color", Color("1c302b"))
	for state in ["normal", "hover", "pressed", "disabled"]:
		if framed:
			var style := StyleBoxFlat.new()
			style.bg_color = Color("273d34e0") if state != "pressed" else Color("405c4fe0")
			style.border_color = Color("c1b99180")
			style.border_width_top = 1
			style.border_width_bottom = 1
			style.set_corner_radius_all(3)
			button.add_theme_stylebox_override(state, style)
		else:
			button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.pressed.connect(action)
	if parent == null:
		parent = self
	parent.add_child(button)
	return button

func _layout() -> void:
	if not is_instance_valid(mode_button):
		return
	var screen := DisplayServer.screen_get_size()
	var safe := DisplayServer.get_display_safe_area()
	if (OS.has_feature("ios") or OS.has_feature("android")) and screen.y > 0:
		var factor := size.y / float(screen.y)
		safe_top = maxf(22, safe.position.y * factor + 8)
		safe_bottom = maxf(22, (screen.y - safe.end.y) * factor + 8)
	var bottom := size.y - safe_bottom
	mode_button.position = Vector2(size.x - 116, bottom - 108)
	mode_button.size = Vector2(98, 110)
	rune_art.position = Vector2(17, 0)
	rune_art.size = Vector2(64, 79)
	overview_button.position = Vector2(16, bottom - 66)
	overview_button.size = Vector2(70, 68)
	pause_button.position = Vector2(size.x - 61, safe_top - 16)
	pause_button.size = Vector2(48, 48)
	bag_rect = Rect2(18, safe_top, 87, 57)
	bottle.position = Vector2(size.x - 75, safe_top + 38)
	bottle.size = Vector2(43, 79)
	start_button.position = Vector2(64, size.y * 0.70)
	start_button.size = Vector2(size.x - 128, 54)
	pause_panel.position = Vector2.ZERO
	pause_panel.size = size
	resume_button.position = Vector2(54, size.y * 0.64)
	resume_button.size = Vector2(size.x - 108, 54)
	restart_button.position = Vector2(54, size.y * 0.64 + 69)
	restart_button.size = Vector2(size.x - 108, 50)
	sound_button.position = Vector2(54, size.y * 0.54)
	sound_button.size = Vector2(size.x - 108, 48)
	var i := 0
	for channel in volume_sliders:
		volume_sliders[channel].position = Vector2(58, size.y * 0.28 + i * 70)
		volume_sliders[channel].size = Vector2(size.x - 116, 48)
		i += 1
	queue_redraw()

func _process(delta: float) -> void:
	if not pause_open:
		pulse = maxf(0, pulse - delta)
		toast_time = maxf(0, toast_time - delta)
		for trail in magic_trails:
			trail.time += delta
		for popup in score_labels:
			popup.time += delta
		magic_trails = magic_trails.filter(func(trail: Dictionary): return trail.time < 0.65)
		score_labels = score_labels.filter(func(popup: Dictionary): return popup.time < 1.1)
	overview_button.visible = not intro and not pause_open
	start_button.visible = intro
	mode_button.visible = not intro and not pause_open
	pause_button.visible = not intro and not pause_open
	bottle.visible = not intro and not pause_open
	pause_panel.visible = pause_open
	mode_button.disabled = locked or won
	rune_art.modulate = Color.WHITE if not locked else Color(0.6, 0.6, 0.6)
	rune_art.pivot_offset = rune_art.size * 0.5
	rune_art.scale = Vector2.ONE * (0.96 if mode_button.is_hovered() and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) else 1.0)
	restart_button.text = "Ny glänta" if won else "Börja om"
	bottle.material.set_shader_parameter("fill_level", drops / 5.0)
	bottle.material.set_shader_parameter("pulse", pulse)
	queue_redraw()

func label(text_value: String, at: Vector2, font_size: int, color: Color) -> void:
	draw_string_outline(font, at, text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, Color(0.065, 0.11, 0.09, color.a * 0.88))
	draw_string(font, at, text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

func centered(text_value: String, y: float, font_size: int, color: Color) -> void:
	var width := font.get_string_size(text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	label(text_value, Vector2((size.x - width) * 0.5, y), font_size, color)

func _draw() -> void:
	if not rune_texture:
		return
	var top := safe_top
	var bottom := size.y - safe_bottom
	if not intro and not pause_open:
		centered("Höstgläntan", top + 22, 25, cream)
		centered(str(score), top + 48, 20, cream)
		draw_texture_rect(wisp_texture, Rect2(23, top + 5, 23, 31), false)
		label(str(wisps), Vector2(53, top + 32), 28, mint)
		label(progress.replace(" rutor", ""), Vector2(23, top + 65), 16, dim)
		# Pause symbol has a full 48 point target, but modest visible strokes.
		var at := pause_button.position + Vector2(19, 16)
		draw_line(at, at + Vector2(0, 15), cream, 3, true)
		draw_line(at + Vector2(8, 0), at + Vector2(8, 15), cream, 3, true)
		label("%d/5" % drops, Vector2(size.x - 109, top + 100), 18, cream)
		label("%d brygder" % bottles, Vector2(size.x - 106, top + 137), 14, dim)
		var stone_rect := Rect2(mode_button.position + Vector2(17, 0), Vector2(64, 79))
		if mode_button.is_pressed():
			draw_circle(stone_rect.get_center(), 39, Color(0.45, 0.95, 0.72, 0.12))
			draw_arc(stone_rect.get_center(), 43, 0, TAU, 64, Color(0.70, 1, 0.86, 0.70), 1.2, true)
		label("Markera", mode_button.position + Vector2(18, 99), 20, mint if mode_button.button_pressed else cream)
		draw_texture_rect(map_texture, Rect2(overview_button.position + Vector2(12, 0), Vector2(45, 40)), false)
		label("Överblick", overview_button.position + Vector2(3, 58), 16, dim)
		if queued_actions > 0:
			centered("%d steg väntar" % queued_actions, bottom - 26, 18, mint)
		elif mark_mode_visible():
			centered("Sätt ut en wisp", bottom - 26, 17, mint)
		if won:
			centered("Gläntan är fri!", bottom - 126, 24, cream)
		elif toast_time > 0.0:
			var ink := cream
			ink.a = minf(1.0, toast_time)
			centered(status, bottom - 126, 15, ink)
		for trail in magic_trails:
			var t: float = clampf(trail.time / 0.65, 0, 1)
			var target := bottle.position + bottle.size * Vector2(0.5, 0.7)
			var spot: Vector2 = trail.origin.lerp(target, t) + Vector2(sin(t * PI) * trail.bend, -sin(t * PI) * 70)
			draw_circle(spot, 3.0 * (1.0 - t * 0.5), Color("f5d7ff"))
		for popup in score_labels:
			var ink := Color("f7e1ff")
			ink.a = minf(1.0, (1.1 - popup.time) * 2.5)
			label(popup.text, popup.origin + Vector2(-15, -20 - popup.time * 32), 24, ink)
	if intro:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.075, 0.055, 0.65))
		centered("MAGESWEEPER", size.y * 0.30, 34, cream)
		centered("En liten hösthemlighet", size.y * 0.345, 20, mint)
		draw_line(Vector2(size.x * 0.34, size.y * 0.38), Vector2(size.x * 0.66, size.y * 0.38), Color("bcbfa375"), 1)
		centered("Röj löven. Följ siffrorna.", size.y * 0.445, 21, cream)
		centered("De visar hur många rötter som gömmer sig intill.", size.y * 0.48, 16, dim)
		centered("Låt wisps vaka över rötterna.", size.y * 0.535, 21, mint)
		centered("Håll på en ruta, eller använd runstenen.", size.y * 0.57, 16, dim)
		centered("Samla bär och brygg lite magi.", size.y * 0.625, 21, cream)
		centered("Du kan trycka på flera rutor i följd.", size.y * 0.66, 16, dim)
		centered("Dra för att panorera · Nyp för att zooma", size.y * 0.80, 15, dim)
	if pause_open:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.045, 0.085, 0.07, 0.92))
		centered("En stund i gläntan", size.y * 0.18, 31, cream)
		centered("Äventyret väntar på dig.", size.y * 0.22, 17, dim)
		var i := 0
		for channel in volume_sliders:
			var slider: HSlider = volume_sliders[channel]
			label({"music": "Musik", "ambience": "Skogen", "effects": "Speljud"}[channel], Vector2(58, slider.position.y - 4), 20, cream)
			label("%d %%" % roundi(slider.value * 100), Vector2(size.x - 112, slider.position.y - 4), 17, dim)
			i += 1
		centered("Dra: panorera · Nyp: zooma · Håll: wisp", size.y * 0.86, 15, dim)

func mark_mode_visible() -> bool:
	return mode_button.button_pressed and not locked and not won

func blocks_board(at: Vector2) -> bool:
	if intro or pause_open or at.y < safe_top + 76:
		return true
	return overview_button.get_global_rect().has_point(at) or mode_button.get_global_rect().has_point(at) or pause_button.get_global_rect().has_point(at) or bottle.get_global_rect().grow(6).has_point(at)

func play_rect() -> Rect2:
	return Rect2(22, safe_top + 146, size.x - 44, size.y - safe_top - safe_bottom - 291)

func set_mode(value: bool) -> void:
	mode_button.set_pressed_no_signal(value)

func set_paused(value: bool) -> void:
	if intro or pause_open == value:
		return
	pause_open = value
	pause_panel.visible = value
	pause_changed.emit(value)

func send_magic(origin: Vector2, caption: String = "+100") -> void:
	score_labels.append({"origin": origin, "text": caption, "time": 0.0})
	for i in 6:
		magic_trails.append({"origin": origin + Vector2(randf_range(-12, 12), randf_range(-10, 10)), "time": -i * 0.035, "bend": randf_range(-30, 30)})
