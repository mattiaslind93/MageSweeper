class_name MeadowEffects
extends Node3D
var illustrated := false
var sprite_pitch := 60.0
## Transient reveal/bonus effects and root pulse. Reset rain uses the actual
## persistent leaf nodes in MeadowTile, not particles from this layer.
func staff_impact(at: Vector3) -> void:
	var ring := MeshInstance3D.new()
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE
	ring.mesh = quad
	var material := ShaderMaterial.new()
	material.shader = preload("res://assets/shaders/impact_ring.gdshader")
	material.set_shader_parameter("opacity", 0.3)
	ring.material_override = material
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.position = at + Vector3(0, 0.035, 0)
	ring.scale = Vector3.ONE * 0.2
	add_child(ring)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(ring, "scale", Vector3.ONE * 1.45, 0.38).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_method(func(value: float): material.set_shader_parameter("opacity", value), 0.3, 0.0, 0.38)
	tween.chain().tween_callback(ring.queue_free)

func swoosh(at: Vector3, count: int = 9, magic: bool = false) -> void:
	for i in count:
		var color: Color = Color("c4b2ef") if magic else [Color("d2a25a"), Color("b57543"), Color("8e6544")][i % 3]
		var particle: Node3D
		if illustrated:
			particle = StorybookAssets.sprite("wisp" if magic else "leaf", 0.12 if magic else randf_range(0.18, 0.32), false, sprite_pitch)
			particle.position = at + Vector3(0, 0.2, 0)
			add_child(particle)
		elif magic:
			particle = MeadowShapes.orb(self, 0.045, color, at + Vector3(0, 0.2, 0), true)
		else:
			particle = AutumnAssets.model("leaf")
			particle.position = at + Vector3(0, 0.2, 0)
			particle.scale = Vector3.ONE * randf_range(0.18, 0.32)
			particle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(particle)
		var angle := randf() * TAU
		var end := at + Vector3(cos(angle) * randf_range(0.7, 1.4), randf_range(0.4, 1.1), sin(angle) * 0.8)
		var tween := create_tween().set_parallel(true)
		tween.tween_property(particle, "position", end, 0.44).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(particle, "scale", Vector3.ONE * 0.01, 0.5)
		tween.tween_property(particle, "rotation:y", angle + 4, 0.5)
		tween.chain().tween_callback(particle.queue_free)

func root_pulse(from: Vector3, to: Vector3) -> void:
	for i in 12:
		var point := from.lerp(to, float(i) / 11.0)
		point.x += sin(i * 1.5) * 0.14
		point.y = 0.16 + pow(float(i) / 11.0, 4) * 1.2
		var root: Node3D
		if illustrated:
			var spark := StorybookAssets.sprite("wisp", 0.28, false, sprite_pitch)
			spark.modulate = Color("ffe2ad")
			spark.position = point
			add_child(spark)
			root = spark
		else:
			root = MeadowShapes.orb(self, 0.16, Color("dcaf6a"), point, true)
		root.scale = Vector3(0.01, 0.01, 0.01)
		var tween := create_tween()
		tween.tween_interval(i * 0.035)
		tween.tween_property(root, "scale", Vector3(1.5, 0.5, 1), 0.1)
		tween.tween_property(root, "scale", Vector3.ONE * 0.01, 0.45)
		tween.tween_callback(root.queue_free)
