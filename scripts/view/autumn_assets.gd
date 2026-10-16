class_name AutumnAssets
extends RefCounted
## One shared mesh/material per asset. Scene instances are only used at load time.
static var meshes: Dictionary = {}

static func mesh(asset: String) -> Mesh:
	if meshes.has(asset):
		return meshes[asset]
	var scene := load("res://assets/models/autumn/%s.glb" % asset) as PackedScene
	var instance := scene.instantiate()
	var found := _find_mesh(instance)
	assert(found != null, "Autumn asset has no mesh: " + asset)
	var result := found.mesh.duplicate() as Mesh
	for surface in result.get_surface_count():
		var source := result.surface_get_material(surface) as StandardMaterial3D
		if source:
			var material := source.duplicate() as StandardMaterial3D
			material.vertex_color_use_as_albedo = true
			material.roughness = 0.94
			material.metallic = 0.0
			material.roughness_texture = null
			material.metallic_texture = null
			material.normal_enabled = false
			material.ao_enabled = false
			material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			if asset == "hero_tree_refined":
				material.albedo_color = Color("b5bac0")
			if asset in ["leaf", "bush", "branch"]:
				material.albedo_color = Color("d6b5a1")
			if asset in ["leaf", "bush", "herbs", "branch"]:
				material.cull_mode = BaseMaterial3D.CULL_DISABLED
				material.normal_enabled = false
			if asset in ["leaf", "bush", "branch", "rock_a", "rock_b", "rock_c", "hero_tree_refined"]:
				var painted := ShaderMaterial.new()
				painted.shader = preload("res://assets/shaders/autumn_surface.gdshader")
				painted.set_shader_parameter("base_color", material.albedo_texture)
				painted.set_shader_parameter("tint", material.albedo_color)
				painted.set_shader_parameter("saturation", 0.72 if asset in ["leaf", "bush", "branch"] else 0.64)
				result.surface_set_material(surface, painted)
			else:
				result.surface_set_material(surface, material)
	meshes[asset] = result
	instance.free()
	return result

static func _find_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node
	for child in node.get_children():
		var found := _find_mesh(child)
		if found:
			return found
	return null

static func model(asset: String) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh(asset)
	return instance

static func batch(asset: String, transforms: Array[Transform3D], colors: Array[Color] = []) -> MultiMeshInstance3D:
	var instance := MultiMeshInstance3D.new()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh(asset)
	multi.instance_count = transforms.size()
	for i in transforms.size():
		multi.set_instance_transform(i, transforms[i])
		multi.set_instance_color(i, colors[i] if i < colors.size() else Color.WHITE)
	instance.multimesh = multi
	return instance
