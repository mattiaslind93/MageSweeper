class_name MeadowSound
extends Node
## Music and forest ambience run independently of round resets and use short
## crossfades at the end of each supplied recording, without an audible gap.
const MUSIC = preload("res://assets/audio/magical-squirrels-journey.mp3")
const AMBIENCE = preload("res://assets/audio/little-windy-forest.mp3")
var sounds: Dictionary = {}
var levels := {"music": 0.50, "ambience": 0.65, "effects": 0.80}
var stems: Dictionary = {}
var muted := false:
	set(value):
		muted = value
		_update_volumes()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for key in ["slam", "leaf", "berry", "bottle", "wisp", "root", "win"]:
		sounds[key] = _synthesize(key)
	_start_stem("music", MUSIC, -12.0)
	_start_stem("ambience", AMBIENCE, -15.0)

func _start_stem(channel: String, source: AudioStream, base_db: float) -> void:
	var players: Array[AudioStreamPlayer] = []
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.name = channel.to_pascal_case() + str(i)
		player.stream = source
		add_child(player)
		players.append(player)
	stems[channel] = {"players": players, "active": 0, "fade": -1.0, "base_db": base_db, "length": source.get_length()}
	_update_volumes()
	players[0].play()

func _exit_tree() -> void:
	for stem: Dictionary in stems.values():
		for player: AudioStreamPlayer in stem.players:
			player.stop()
			player.stream = null
	stems.clear()

func set_level(channel: String, value: float) -> void:
	if levels.has(channel):
		levels[channel] = clampf(value, 0.0, 1.0)
		_update_volumes()

func _process(delta: float) -> void:
	for channel: String in stems:
		var stem: Dictionary = stems[channel]
		var current: AudioStreamPlayer = stem.players[stem.active]
		if stem.fade < 0.0 and current.get_playback_position() >= stem.length - 3.0:
			stem.fade = 0.0
			stem.players[1 - stem.active].play()
		if stem.fade >= 0.0:
			stem.fade = minf(1.0, stem.fade + delta / 3.0)
			if stem.fade >= 1.0:
				current.stop()
				stem.active = 1 - stem.active
				stem.fade = -1.0
	_update_volumes()

func _update_volumes() -> void:
	for channel: String in stems:
		var stem: Dictionary = stems[channel]
		for i in 2:
			var gain: float = 1.0 if i == stem.active else 0.0
			if stem.fade >= 0.0:
				gain = cos(stem.fade * PI * 0.5) if i == stem.active else sin(stem.fade * PI * 0.5)
			stem.players[i].volume_db = stem.base_db + linear_to_db(maxf(0.00001, gain * levels[channel] * (0.0 if muted else 1.0)))
	for child in get_children():
		if child.has_meta("effect_db"):
			child.volume_db = child.get_meta("effect_db") + linear_to_db(maxf(0.00001, levels.effects * (0.0 if muted else 1.0)))

func play_sound(key: String) -> void:
	if muted or levels.effects <= 0.0 or not sounds.has(key):
		return
	var player := AudioStreamPlayer.new()
	player.stream = sounds[key]
	player.set_meta("effect_db", -15.0 if key == "leaf" else -8.0)
	player.volume_db = player.get_meta("effect_db") + linear_to_db(levels.effects)
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func _synthesize(key: String) -> AudioStreamWAV:
	var length := 0.18
	var frequency := 620.0
	if key == "berry":
		frequency = 1046.5
		length = 0.45
	elif key == "wisp":
		frequency = 880
	elif key == "bottle" or key == "win":
		frequency = 523.25
		length = 0.75
	elif key == "root":
		frequency = 65
		length = 0.65
	elif key == "slam":
		frequency = 120
	elif key == "leaf":
		frequency = 2500
	var bytes := PackedByteArray()
	var rate := 22050
	for i in int(rate * length):
		var time := float(i) / rate
		var envelope := minf(time * 180, 1.0) * exp(-time * 7 / length)
		var sample := sin(TAU * frequency * time) * 0.65
		if key == "leaf" or key == "slam":
			sample = sample * 0.3 + randf_range(-0.5, 0.5)
		elif key == "bottle" or key == "win":
			sample = (sample + sin(TAU * frequency * 1.25 * time) * 0.35 + sin(TAU * frequency * 1.5 * time) * 0.3) * 0.6
		var value := int(clampf(sample * envelope, -1, 1) * 32767)
		bytes.append(value & 255)
		bytes.append((value >> 8) & 255)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = bytes
	return stream
