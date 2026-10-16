class_name MeadowWitch
extends Node3D
## Replace model_scene with a GLB scene; optional AnimationPlayer clips:
## idle, walk, slam, celebrate. Actor root + staff movement remain stable.
@export var model_scene: PackedScene
@export var walk_speed := 11.0
var illustrated := false
var sprite_pitch := 60.0
var portrait: Sprite3D
var visual: Node3D
var staff: Node3D
var animation: AnimationPlayer
signal action_finished
var action_tween: Tween
var celebration_tween: Tween

func cancel_actions() -> void:
	if action_tween and action_tween.is_valid():
		action_tween.kill()
	if celebration_tween and celebration_tween.is_valid():
		celebration_tween.kill()
	visual.position.y = 0
	staff.position.y = 0.015 if illustrated else 0.0
	clip("idle")
	# A killed Tween never emits finished. Release the old round's waiter so
	# it can see its round token changed and leave without touching the new board.
	action_finished.emit()

func _ready() -> void:
	visual = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	if model_scene:
		var imported := model_scene.instantiate()
		visual.add_child(imported)
		animation = imported.find_child("AnimationPlayer", true, false) as AnimationPlayer
	elif illustrated:
		portrait = StorybookAssets.sprite("witch", 1.35, true, sprite_pitch)
		visual.add_child(portrait)
		StorybookAssets.shadow(self, 0.85, 0.45)
	else:
		MeadowShapes.cone(visual, 0.22, 0.1, 0.48, Color("75638c"), Vector3(0, 0.30, 0))
		MeadowShapes.orb(visual, 0.14, Color("e1ba94"), Vector3(0, 0.64, 0))
		MeadowShapes.cone(visual, 0.32, 0.32, 0.055, Color("433f61"), Vector3(0, 0.75, 0))
		var hat := MeadowShapes.cone(visual, 0.20, 0, 0.45, Color("514869"), Vector3(0.035, 0.97, 0))
		hat.rotation.z = -0.16
		MeadowShapes.orb(visual, 0.045, Color("d5b066"), Vector3(0, 0.31, 0.19))
	staff = Node3D.new()
	staff.name = "StaffAnchor"
	visual.add_child(staff)
	staff.position = Vector3(0.31, 0, 0.04)
	if illustrated and not model_scene:
		staff.position = Vector3(0.49, 0.015, 0.06)
		staff.add_child(StorybookAssets.sprite("staff", 0.49, true, sprite_pitch))
	else:
		MeadowShapes.cone(staff, 0.024, 0.018, 0.87, Color("ba925d"), Vector3(0, 0.49, 0))
		MeadowShapes.orb(staff, 0.07, Color("c4edce"), Vector3(0, 0.98, 0), true)

func clip(name_value: String) -> bool:
	if animation and animation.has_animation(name_value):
		animation.play(name_value)
		return true
	return false

func walk_to(target: Vector3) -> void:
	if celebration_tween and celebration_tween.is_valid():
		celebration_tween.kill()
	clip("walk")
	if portrait and absf(target.x - position.x) > 0.05:
		portrait.flip_h = target.x < position.x
		staff.position.x = -0.49 if portrait.flip_h else 0.49
	var duration := clampf(position.distance_to(target) / walk_speed, 0.12, 0.65)
	var tween := create_tween().set_parallel(true)
	action_tween = tween
	tween.tween_property(self, "position", target, duration).set_trans(Tween.TRANS_SINE)
	tween.tween_method(func(t: float): visual.position.y = abs(sin(t * PI * 3)) * 0.10, 0.0, 1.0, duration)
	tween.finished.connect(func(): action_finished.emit(), CONNECT_ONE_SHOT)
	await action_finished
	visual.position.y = 0
	clip("idle")

func slam() -> void:
	clip("slam")
	var tween := create_tween()
	action_tween = tween
	tween.tween_property(staff, "position:y", 0.35, 0.13).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(staff, "position:y", 0.0, 0.09).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tween.finished.connect(func(): action_finished.emit(), CONNECT_ONE_SHOT)
	await action_finished
	clip("idle")

func celebrate() -> void:
	if celebration_tween and celebration_tween.is_valid():
		celebration_tween.kill()
	clip("celebrate")
	var tween := create_tween()
	celebration_tween = tween
	tween.tween_property(visual, "position:y", 0.3, 0.18)
	tween.tween_property(visual, "position:y", 0.0, 0.2)
