class_name MeadowTree
extends Node3D
@export var model_scene: PackedScene
@export var use_autumn_environment := true
var visual: Node3D
var eyes: Node3D

func _ready() -> void:
	visual = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	if model_scene:
		visual.add_child(model_scene.instantiate())
	elif not use_autumn_environment:
		MeadowShapes.cone(visual, 0.33, 0.21, 1.75, Color("6d5547"), Vector3(0, 0.8, 0))
		for i in 5:
			var angle := i * TAU / 5
			var root := MeadowShapes.cone(visual, 0.10, 0.04, 0.9, Color("6d5547"), Vector3(sin(angle) * 0.32, 0.03, cos(angle) * 0.32))
			root.rotation = Vector3(cos(angle) * 1.2, 0, sin(angle) * 1.2)
		for i in 7:
			var angle := i * TAU / 7
			MeadowShapes.orb(visual, 0.69, [Color("a66f44"), Color("c29654"), Color("926745")][i % 3], Vector3(sin(angle) * 0.68, 1.95 + (i % 3) * 0.25, cos(angle) * 0.4))
	eyes = Node3D.new()
	visual.add_child(eyes)
	for x in ([] if use_autumn_environment else [-0.11, 0.11]):
		MeadowShapes.orb(eyes, 0.065, Color("ffd397"), Vector3(x, 1.11, 0.235), true)
	eyes.scale.y = 0.13

func shake() -> void:
	eyes.scale.y = 1
	var tween := create_tween()
	for i in 10:
		tween.tween_property(visual, "rotation:z", (0.012 if i % 2 == 0 else -0.012) * (1.0 - i * 0.06), 0.07)
	tween.tween_property(visual, "rotation:z", 0.0, 0.15)
	await tween.finished
	eyes.scale.y = 0.13
